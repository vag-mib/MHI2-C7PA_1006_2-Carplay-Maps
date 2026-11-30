/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * Copyright (C) 2026 ekuka86. See LICENSE and NOTICE.md.
 *
 * CarPlay route guidance -> factory cluster/HUD on Audi MHI2 K3663 (C7 4G).
 *
 * K3663 has no CombiBAPServiceNavi. The factory navigation feeds the cluster and HUD
 * through the navigation app's ClusterService (found with javap on the unit's HMI classes):
 *   arrow    : ClusterService.updateRGIString(short[]) -> system model 52 -> DDP20.setManeuver(5, ...)
 *   distance + street : DSIResponseContainer.setDistanceToNextManeuver + ClusterService.updateTurnToStreet
 *              + ClusterService.refreshDistanceToNextManeuver (models 48/46/53/55 + KOMO; repaints the nav screen)
 *   gate     : ClusterService.updateRgActive(true) (rgActive && rgiDataValid -> RGI valid)
 * The RGI short[] encoding is not in the HMI (it comes from the native navigation); encode()
 * builds it from the CarPlay maneuver (layout decoded from a factory-navigation capture).
 * Optional override per maneuver type, filled from your own capture (RgiLogger below):
 *   /mnt/app/root/hooks/rgi-table.txt   lines: "<CarPlay maneuver type> <short> <short> ..."
 * ponytail: the override is keyed by maneuver type only (roundabout exit / junction angles ignored).
 * Same public API as upstream's K2161 BAPBridge, so RouteGuidance is unchanged.
 */
package com.luka.carplay.routeguidance;

import com.luka.carplay.framework.Log;
import de.audi.tghu.navi.app.Navigation;
import de.audi.tghu.navi.app.cluster.ClusterService;
import de.audi.tghu.navi.app.command.DSIResponseContainer;
import org.dsi.ifc.komonavinfo.DSIKOMONavInfo;
import org.dsi.ifc.navigation.DistanceToNextManeuver;
import java.io.BufferedReader;
import java.io.FileReader;
import java.util.Hashtable;
import java.util.StringTokenizer;

public class BAPBridge {

    private static final String TAG = "BAPBridge";
    private static final String TABLE = "/mnt/app/root/hooks/rgi-table.txt";
    /* Survives MMI power-off (the Java log is in RAM). /mnt/ota is the writable qnx6
     * partition the stock HMI already uses for its own logs (-DErrorDumpDir). */
    private static final String PERSIST_DIR = "/mnt/ota/k3663-rgi";
    private static final long PERSIST_MAX = 2L * 1024 * 1024;   /* ponytail: stop at 2 MB, no rotation */
    private static final int DSI_UNIT_METERS = 1;      /* ClusterService.convertFormattedUnitToDSIUnit */
    private static final int DSI_UNIT_KILOMETERS = 2;

    private ClusterService cs;
    private final Hashtable rgiByType = new Hashtable();   /* Integer -> short[] */
    private boolean initialized, owning;
    private String lastRgi = "";
    private long lastAssert;
    private Thread logger;
    private volatile boolean running;

    public boolean init(Object naviService) {
        if (initialized) return true;
        if (!(naviService instanceof ClusterService)) {
            Log.e(TAG, "Init failed: not ClusterService (" + (naviService == null ? "null" : naviService.getClass().getName()) + ")");
            return false;
        }
        cs = (ClusterService) naviService;
        loadTable();
        initialized = true;
        startRgiLogger();
        Log.i(TAG, "Initialized (K3663 KOMO/DDP2), rgi table entries=" + rgiByType.size());
        return true;
    }

    public boolean onStart() { return initialized; }

    public void onStop() { release(); }

    public void onShutdown() { release(); }

    public synchronized void dispose() {
        release();
        running = false;
        initialized = false;
    }

    public void update(RouteGuidance.State s) {
        if (!initialized || s == null || s.dirtyMask == 0) return;
        try {
            if (factoryGuiding()) {           /* never fight the factory navigation */
                if (owning) Log.i(TAG, "factory guidance active: yielding");
                owning = false;
                return;
            }
            int idx = firstManeuver(s);
            if (idx < 0 || s.routeState <= 0) { release(); return; }

            if (!owning) {
                owning = true;
                lastRgi = "";
                cs.updateRgActive(true);      /* before the first distance refresh: it only shows distance when rgActive */
                Log.i(TAG, "took cluster/HUD guidance");
            }
            int d = s.distManeuverM;          /* live distance to maneuverOrder[0]; mDistance[] is segment length, not this */
            String street = s.mAfterRoad != null ? s.mAfterRoad[idx] : null;
            if ((street == null || street.length() == 0) && s.mName != null) street = s.mName[idx];

            int type = s.mType[idx];
            short[] rgi = (short[]) rgiByType.get(new Integer(type));
            if (rgi == null) rgi = encode(s, idx);
            String key = join(rgi);
            long now = System.currentTimeMillis();
            boolean changed = !key.equals(lastRgi);
            if (changed) {
                cs.updateRGIString(rgi);      /* sets model 52 + marks CombiRGIWidget dirty; null clears */
                if ((mode & 1) != 0) frameChanged();
                /* mode bit 4: pulse RG off -> on (re-enabled just below via updateRgActive(true)). The off
                 * path (updateRGState(1) -> handleNaviPopup + updateFrame(0,5,0)) is the only thing proven
                 * to make the cluster take our arrow: it happened at every route end/start (2026-10-22). */
                if ((mode & 4) != 0) { cs.updateRgActive(false); persist("PULSE"); }
                lastRgi = key;
                Log.i(TAG, "maneuver type=" + type + " dist=" + d + " rgi=[" + key + "]");
                int[] ja = (s.mJunctionAngles != null) ? s.mJunctionAngles[idx] : null;
                StringBuffer jb = new StringBuffer();
                if (ja != null) for (int i = 0; i < ja.length; i++) jb.append(i == 0 ? "" : ",").append(ja[i]);
                persist("CARPLAY type=" + type + " dist=" + d + " rgi=[" + key + "]"
                    + " turn=" + s.mTurnAngle[idx] + " exit=" + s.mExitAngle[idx]
                    + " jt=" + s.mJunctionType[idx] + " ds=" + s.mDrivingSide[idx]
                    + " ja=[" + jb + "] street=" + street);
            }
            if ((mode & 2) != 0) arrowView();             /* cheap no-op once the view is RGI */
            if ((mode & 8) != 0) hideCarPlayGuidanceFlag();
            if (changed || now - lastAssert > 10000) {
                cs.updateRgActive(true);
                cs.updateCombiServiceHUDInfo(true);
                lastAssert = now;
            }
            /* Distance + street the factory way, AFTER the arrow. CombiRGIWidget never asks for a repaint;
             * the cluster copies it into the DDP2 bank only when the nav screen repaints, which the factory
             * triggers ~1 Hz through refreshDistanceToNextManeuver (distance model 48 + street models
             * 46/53/55 + group flush). We used to write distance/street to KOMO only, so the bank (HUD +
             * cluster) kept a stale arrow for minutes (capture 2026-10-22: ddp2 changed only at route end)
             * and the cluster's street line stayed empty. Same calls as DistanceToNextManeuverEntry. */
            DistanceToNextManeuver dm = new DistanceToNextManeuver();
            dm.showDistance = d >= 0;
            dm.distance = d < 0 ? 0 : d;                      /* metres; factory formats units/rounding */
            dm.showBargraph = street != null && street.length() > 0;   /* true = show turn-to street (model 55) */
            dm.bargraph = -1;                                 /* bargraph hidden */
            if (dm.showBargraph) cs.updateTurnToStreet(street, false);
            DSIResponseContainer.getInstance().setDistanceToNextManeuver(dm);
            cs.refreshDistanceToNextManeuver();
        } catch (Throwable t) {
            Log.e(TAG, "update failed", t);
        }
    }

    /* RGI array = BAP ManeuverDescriptor bytes as shorts (decoded from a factory capture):
     * [main, direction 0..255, z-level (-1 = n/a), side-street directions as
     * signed bytes]. Main/direction/side streets come from upstream's K2161 BAP mapping. */
    static short[] encode(RouteGuidance.State s, int idx) {
        int[] m = ManeuverMapper.map(s.mType[idx], s.mTurnAngle[idx], s.mJunctionType[idx], s.mDrivingSide[idx]);
        if (m[0] == ManeuverMapper.NO_INFO || m[0] == ManeuverMapper.NO_SYMBOL) return null;
        int main = m[0];
        if (main == ManeuverMapper.PREPARE_TURN && (m[1] == ManeuverMapper.DIR_STRAIGHT || m[1] == ManeuverMapper.DIR_LEFT))
            main = ManeuverMapper.CHANGE_LANE;                      /* same rule as upstream createDescriptor */
        int z = (s.mZLevel != null && (s.mZLevel[idx] == 1 || s.mZLevel[idx] == 2)) ? s.mZLevel[idx] : -1;
        /* Factory capture 2026-10-22: a roundabout glyph uses byte 2 = -128 (entry marker at the
         * 6 o'clock position), e.g. [21 64 -128 112 0 -112]. For plain turns byte 2 is the z-level
         * (-1 = n/a), which is why turns were right and roundabouts drew malformed. */
        if (main == ManeuverMapper.ROUNDABOUT_TRS_RIGHT || main == ManeuverMapper.ROUNDABOUT_TRS_LEFT)
            z = -128;
        byte[] side = SideStreets.calcSideStreetsBytes(s.mType[idx], s.mJunctionType[idx], s.mDrivingSide[idx],
                                                       s.mJunctionAngles[idx], s.mExitAngle[idx]);
        int n = side == null ? 0 : side.length;
        short[] r = new short[3 + n];
        r[0] = (short) main; r[1] = (short) (m[1] & 0xff); r[2] = (short) z;
        for (int i = 0; i < n; i++) r[3 + i] = side[i];             /* signed, as captured (192 -> -64) */
        return r;
    }

    /* Parked test without CarPlay data: write "<distance m> <rgi shorts...>" to TEST_FILE;
     * the HUD shows it once, the file is deleted. "0" alone clears. Ignored while factory nav guides. */
    private static final String TEST_FILE = "/fs/tmpfs/rgi-test";

    private void pollTestFile() {
        java.io.File f = new java.io.File(TEST_FILE);
        if (!f.exists() || factoryGuiding()) return;
        BufferedReader r = null;
        try {
            r = new BufferedReader(new FileReader(f));
            StringTokenizer t = new StringTokenizer(r.readLine());
            int dist = Integer.parseInt(t.nextToken());
            short[] v = new short[t.countTokens()];
            for (int i = 0; i < v.length; i++) v[i] = Short.parseShort(t.nextToken());
            if (v.length == 0) {
                cs.updateRGIString(null); cs.updateRgActive(false);
            } else {
                cs.updateRgActive(true); cs.updateCombiServiceHUDInfo(true);
                DSIKOMONavInfo ni = navInfo();
                if (ni != null) ni.setDistanceToNextManeuver(dist < 1000 ? roundM(dist) * 10L : (dist + 50) / 100,
                                                             dist < 1000 ? DSI_UNIT_METERS : DSI_UNIT_KILOMETERS, true);
                cs.updateRGIString(v);
            }
            persist("TEST dist=" + dist + " rgi=[" + join(v) + "]");
        } catch (Throwable e) {
            Log.w(TAG, "test file: " + e);
        } finally {
            if (r != null) try { r.close(); } catch (Throwable ignored) {}
            f.delete();
        }
    }

    /* Debug switch (RAM only, gone after a restart): echo N > /fs/tmpfs/rgi-mode. Default 8 = the fix.
     * 0 = arrow + factory distance refresh only; 1 = also signal "frame 5 content changed". */
    private static final String MODE_FILE = "/fs/tmpfs/rgi-mode";
    private volatile int mode;
    private de.audi.tghu.combi.ddp2.CombiFrameStatusHandler fsh;
    private boolean fshTried;

    private void pollMode() {
        int m = 8;                                     /* default: the model-1141 fix */
        BufferedReader r = null;
        try { r = new BufferedReader(new FileReader(MODE_FILE)); m = Integer.parseInt(r.readLine().trim()); }
        catch (Throwable ignored) {}
        finally { if (r != null) try { r.close(); } catch (Throwable ignored) {} }
        if (m != mode) {
            if ((m & 2) == 0 && savedViewMode >= 0) restoreView();
            if ((m & 8) == 0 && savedTmRg >= 0) restoreCarPlayGuidanceFlag();
            mode = m; persist("MODE " + m);
        }
    }

    /* ClusterService.combiService (CombiAppConnector) -> frameStatusHandler; reflection ran fine on the car in 070ff40. */
    private de.audi.tghu.combi.ddp2.CombiFrameStatusHandler frameHandler() {
        if (fsh != null || fshTried) return fsh;
        fshTried = true;
        try {
            java.lang.reflect.Field f = ClusterService.class.getDeclaredField("combiService");
            f.setAccessible(true);
            Object conn = f.get(cs);
            java.lang.reflect.Field h = de.audi.tghu.combi.ddp2.fw.CombiAppConnector.class.getDeclaredField("frameStatusHandler");
            h.setAccessible(true);
            fsh = (de.audi.tghu.combi.ddp2.CombiFrameStatusHandler) h.get(conn);
        } catch (Throwable t) {
            Log.w(TAG, "frameHandler: " + t);
        }
        return fsh;
    }

    /* The cluster takes new frame content only after a FrameUpdate for a frame it has requested.
     * updateFrame(app, frame, status) sends FrameUpdate when status == the cluster's current request,
     * otherwise a FrameRequest that CHANGES the frame state -- 070ff40 passed a hard-coded 0, which
     * is what produced "Please wait...". So pass the status the cluster itself asked for. */
    private void frameChanged() {
        de.audi.tghu.combi.ddp2.CombiFrameStatusHandler h = frameHandler();
        if (h == null) return;
        int st = h.getFrameStatusRequest(5);
        if (st >= 0) h.updateFrame(0, 5, st);
        persist("FRAME5 update status=" + st);
    }

    /* Drive 2026-10-22 12:15 (car-20261022-1220): the cluster nav view was MAP (vm=2, user's menu choice),
     * so the cluster kept frame 7 active and requested the arrow frame 5 only for ~0.5 s every 10 s ->
     * our arrow was almost never painted into the DDP2 bank. View mode RGI (1) only needs a valid arrow.
     * setFavoredViewMode is what the cluster menu calls when "arrows" is picked; the user's choice is
     * put back on release. */
    private int savedViewMode = -1;

    private void arrowView() {
        de.audi.tghu.navi.app.cluster.ClusterViewMode vm = cs.getClusterViewMode();
        if (vm == null || vm.getCurrentViewMode() == 1) return;
        if (savedViewMode < 0) savedViewMode = vm.getCurrentViewMode();
        cs.getClusterInputListener().setFavoredViewMode(1, false);
        persist("VIEWMODE " + savedViewMode + " -> " + vm.getCurrentViewMode());
    }

    private void restoreView() {
        if (savedViewMode < 0) return;
        try { cs.getClusterInputListener().setFavoredViewMode(savedViewMode, true); }
        catch (Throwable t) { Log.w(TAG, "restoreView: " + t); }
        persist("VIEWMODE restored " + savedViewMode);
        savedViewMode = -1;
    }

    /* THE BLOCKER (javap, 2026-10-22): HMI choice model 1141 = "terminal-mode route guidance", set to 1 by
     * navi TerminalModeUpdateListener.updateAppStates whenever the phone's maps app runs (CarPlay navigating).
     * CommandTypeScreenUpdateNavi.execute: a compass screen (frame 7) becomes the ACTIVE navi frame if
     * viewMode==4 OR model1141==1 -> Audi's rule "CarPlay navigates => cluster shows compass". That is why our
     * arrow frame 5 flashed for ~0.5 s and the compass (anf=7) won, whatever the view mode. Hold it at 0
     * while we own guidance (the phone may set it back on app-state updates, so re-assert each update);
     * restore the saved value on release. */
    private static final int TM_RG_MODEL = 1141;
    private int savedTmRg = -1;

    private static de.audi.atip.hmi.modelaccess.ChoiceModelApp tmRgModel() {
        try { return Navigation.getFramework().getHMIService().getChoiceModel(TM_RG_MODEL); }
        catch (Throwable t) { return null; }
    }

    private void hideCarPlayGuidanceFlag() {
        de.audi.atip.hmi.modelaccess.ChoiceModelApp m = tmRgModel();
        if (m == null || m.getValue() == 0) return;
        if (savedTmRg < 0) savedTmRg = m.getValue();
        m.setValue(0);
        persist("TMRG " + savedTmRg + " -> 0");
    }

    private void restoreCarPlayGuidanceFlag() {
        if (savedTmRg < 0) return;
        de.audi.atip.hmi.modelaccess.ChoiceModelApp m = tmRgModel();
        if (m != null) m.setValue(savedTmRg);
        persist("TMRG restored " + savedTmRg);
        savedTmRg = -1;
    }

    /* Which frames the cluster has requested (frame:status), for the capture log. */
    private String frameState() {
        de.audi.tghu.combi.ddp2.CombiFrameStatusHandler h = frameHandler();
        if (h == null) return "fsh=null";
        StringBuffer b = new StringBuffer("fr=");
        for (int i = 0; i <= 20; i++) { int st = h.getFrameStatusRequest(i); if (st >= 0) b.append(i).append(':').append(st).append(','); }
        b.append(" anf=").append(h.getActiveNaviFrameID()).append(" pop=").append(h.isNaviPopupStatus() ? 1 : 0)
         .append(h.isPopupShown() ? 1 : 0).append(" rgs=").append(de.audi.tghu.combi.ddp2.CombiApplicationStatusHandler.getRgState())
         .append(" vm=").append(cs.getClusterViewMode() == null ? -1 : cs.getClusterViewMode().getCurrentViewMode())
         .append(" mode=").append(mode);
        de.audi.atip.hmi.modelaccess.ChoiceModelApp tm = tmRgModel();
        b.append(" tm=").append(tm == null ? -1 : tm.getValue());
        return b.toString();
    }

    private synchronized void release() {
        if (!owning || cs == null) return;
        owning = false;
        try {
            cs.updateRGIString(null);
            if (!factoryGuiding()) {
                DSIResponseContainer.getInstance().setDistanceToNextManeuver(new DistanceToNextManeuver());   /* empty, as the factory inits it */
                cs.updateRgActive(false);
                restoreView();
                restoreCarPlayGuidanceFlag();
            }
        } catch (Throwable t) {
            Log.e(TAG, "release failed", t);
        }
        Log.i(TAG, "released cluster/HUD guidance");
    }

    private static boolean factoryGuiding() {
        DSIResponseContainer c = DSIResponseContainer.getInstance();
        return c != null && c.isRgActive();
    }

    private static DSIKOMONavInfo navInfo() {
        Navigation n = Navigation.getInstance();
        return (n == null || n.getDSIKOMOManager() == null) ? null : n.getDSIKOMOManager().getDSIKOMONavInfo();
    }

    /* ponytail: factory rounds near distances in steps; 10 m below 100 m, 50 m above, until the capture shows its steps */
    private static int roundM(int m) { return m < 100 ? (m + 5) / 10 * 10 : (m + 25) / 50 * 50; }

    private static int firstManeuver(RouteGuidance.State s) {
        if (s.maneuverOrder == null) return -1;
        for (int i = 0; i < s.maneuverOrder.length; i++) {
            int idx = s.maneuverOrder[i];
            if (idx >= 0 && idx < s.mType.length && ManeuverMapper.isValidType(s.mType[idx])
                    && s.mType[idx] != ManeuverMapper.MT_START_ROUTE) return idx;
        }
        return -1;
    }

    private void loadTable() {
        BufferedReader r = null;
        try {
            r = new BufferedReader(new FileReader(TABLE));
            parseTable(r, rgiByType);
        } catch (Throwable e) {
            Log.w(TAG, "no rgi table (" + e.getMessage() + "): distance/street only");
        } finally {
            if (r != null) try { r.close(); } catch (Throwable ignored) {}
        }
    }

    /* "<type> <short>..." per line; '#' comments and blank lines skipped. Package-visible for TestTable. */
    static void parseTable(BufferedReader r, Hashtable out) throws java.io.IOException {
        for (String line; (line = r.readLine()) != null; ) {
            StringTokenizer t = new StringTokenizer(line);
            if (!t.hasMoreTokens() || line.trim().startsWith("#")) continue;
            Integer type = Integer.valueOf(t.nextToken());
            short[] v = new short[t.countTokens()];
            for (int i = 0; i < v.length; i++) v[i] = Short.parseShort(t.nextToken());
            if (v.length > 0) out.put(type, v);
        }
    }

    static String join(short[] a) {
        if (a == null) return "null";
        StringBuffer b = new StringBuffer();
        for (int i = 0; i < a.length; i++) b.append(i == 0 ? "" : " ").append(a[i]);
        return b.toString();
    }

    /* One timestamped line to the persistent capture file (epoch ms + MMI local time). */
    private static synchronized void persist(String msg) {
        java.io.FileWriter w = null;
        try {
            java.io.File dir = new java.io.File(PERSIST_DIR);
            dir.mkdirs();
            java.io.File f = new java.io.File(dir, "rgi-capture.log");
            if (f.length() > PERSIST_MAX) return;
            w = new java.io.FileWriter(f.getPath(), true);
            w.write(System.currentTimeMillis() + " " + new java.util.Date() + " " + msg + "\n");
        } catch (Throwable t) {
            Log.w(TAG, "persist failed: " + t);
        } finally {
            if (w != null) try { w.close(); } catch (Throwable ignored) {}
        }
    }

    /* Logs every distinct factory RGI array with its distance, so the table can be built
     * from a factory-navigation drive or demo route: grep RGI_CAPTURE in the Java log. */
    private void startRgiLogger() {
        running = true;
        logger = new Thread(new Runnable() {
            public void run() {
                String last = "";
                while (running) {
                    try {
                        Thread.sleep(500);
                        pollTestFile();
                        pollMode();
                        /* Session 1: nothing logged with factory guidance active, so no gating:
                         * log every change of (rgActive, container rgi, DDP2 rgi element, distance). */
                        DSIResponseContainer c = DSIResponseContainer.getInstance();
                        de.audi.atip.hmi.combi.ddp2.CombiElementBankDDP2 bank =
                            de.audi.atip.hmi.combi.ddp2.CombiElementBankDDP2.getInstance();
                        short[] a = c == null ? null : c.getRGIString();
                        short[] k = (bank == null || bank.getRGIElement() == null) ? null : bank.getRGIElement().rgiStream;
                        DistanceToNextManeuver d = c == null ? null : c.getDistanceToNextManeuver();
                        String now = "rg=" + (c != null && c.isRgActive()) + " own=" + owning
                            + " dist=" + (d == null ? -1 : d.distance) + " rgi=[" + join(a) + "] ddp2=[" + join(k) + "] " + frameState();
                        if (!now.equals(last)) {
                            String line = "RGI_CAPTURE " + now;
                            Log.i(TAG, line);
                            persist(line);
                            last = now;
                        }
                    } catch (Throwable t) {
                        Log.w(TAG, "rgi logger: " + t);
                    }
                }
            }
        }, "k3663-rgi-capture");
        logger.setDaemon(true);
        logger.start();
    }
}
