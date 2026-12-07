/* SPDX-License-Identifier: GPL-3.0-only
 * CN1006 adaptation of Toprr VehLog's read-only speed/fuel path.
 * Only two DSI services, no commands to the car, no street/steering patches.
 */
package local.c7paoverlay;

import java.io.File;
import java.io.FileOutputStream;
import java.lang.reflect.Method;
import org.dsi.ifc.base.DSIBase;
import org.osgi.framework.BundleContext;
import org.osgi.framework.ServiceReference;

public final class VehLog implements Runnable {
    static final String VERSION = "C7PA-Overlay-0.2.0-test / V1.1";
    private static final String TEST_ROOT = System.getProperty("c7pa.overlay.testroot", "");
    static final String PERSIST = TEST_ROOT + "/mnt/persist/c7pa-overlay-v010";
    static final String SPEED_FILE = TEST_ROOT + "/tmp/c7pa_overlay_speed";
    static final String FUEL_FILE = TEST_ROOT + "/tmp/c7pa_overlay_fuel";
    static final String LIMIT_FILE = TEST_ROOT + "/tmp/c7pa_overlay_limit";
    static final String OFF = TEST_ROOT + "/tmp/c7pa-overlay-off";
    private static boolean started;
    private static final Object LOCK = new Object();
    private static int seq;
    static volatile int speedKmh = -1, rangeKm = -1, consTenths = -1, consShortTenths = -1;
    static volatile int speedUpdates, rangeUpdates, consUpdates, shortUpdates;
    static volatile String lastError;
    private static BundleContext context;
    private static DSIBase kombiService, vehicleService;
    private static KombiListener kombiListener;
    private static VehicleListener vehicleListener;
    private static DSIBase trafficService, driverService;
    private static TrafficListener trafficListener;
    private static DriverListener driverListener;
    private VehLog() { }

    public static void kick() {
        try {
            synchronized (LOCK) { if (started) return; started = true; }
            if (new File(OFF).exists()) return;
            Thread t = new Thread(new VehLog(), "C7PA-Overlay");
            t.setDaemon(true); t.setPriority(Thread.MIN_PRIORITY); t.start();
        } catch (Throwable ignored) { }
    }

    public void run() {
        long start = System.currentTimeMillis();
        long lastLog = 0;
        boolean confirmed = false;
        int tries = 0;
        int signTries = 0;
        try {
            Thread.sleep(20000L);
            line("start " + VERSION + "; read-only DSI; fuel is ESTIMATED");
            Fuel.configure(); Fuel.load();
            while (!new File(OFF).exists()) {
                long now = System.currentTimeMillis();
                if (tries < 60 && (kombiService == null || vehicleService == null)) {
                    tries++;
                    if (context == null) context = bundleContext();
                    if (context != null) {
                        if (kombiService == null) {
                            kombiListener = new KombiListener();
                            kombiService = subscribe(context, "org.dsi.ifc.carkombi.DSICarKombi",
                                new int[] {8, 14, 11}, kombiListener);
                        }
                        if (vehicleService == null) {
                            vehicleListener = new VehicleListener();
                            vehicleService = subscribe(context, "org.dsi.ifc.carvehiclestates.DSICarVehicleStates",
                                new int[] {14}, vehicleListener);
                        }
                    }
                }
                if (!confirmed && now - start >= 90000L) {
                    // A clean HMI start, even when this car has no valid DSI data.
                    if (!new File(PERSIST + "/pending").delete()) line("pending already absent or not removable");
                    write(PERSIST + "/loaded", VERSION + "\n");
                    confirmed = true;
                }
                if (signTries < 90 && (trafficService == null || driverService == null)) {
                    signTries++;
                    if (context == null) context = bundleContext();
                    if (context != null) {
                        if (trafficService == null) {
                            trafficListener = new TrafficListener();
                            trafficService = subscribe(context, "org.dsi.ifc.trafficregulation.DSITrafficRegulation", new int[] {3}, trafficListener);
                        }
                        if (driverService == null) {
                            driverListener = new DriverListener();
                            driverService = subscribe(context, "org.dsi.ifc.cardriverassistance.DSICarDriverAssistance", new int[] {36,38}, driverListener);
                        }
                    }
                }
                Fuel.car(rangeKm, consTenths);
                Fuel.step(now, speedKmh, consShortTenths, consTenths);
                Fuel.save(now, false);
                publish();
                if (now - lastLog >= 60000L) {
                    lastLog = now;
                    line("speed=" + speedKmh + " rangeKm=" + rangeKm + " consTenths=" + consTenths
                        + " shortTenths=" + consShortTenths + " estimatedL=" + fuelLitres()
                        + " updates=" + speedUpdates + "/" + rangeUpdates + "/" + consUpdates + "/" + shortUpdates);
                    line(SpeedLimit.status(now));
                    if (lastError != null) { line(lastError); lastError = null; }
                }
                Thread.sleep(2000L);
            }
        } catch (Throwable t) { line("stopped: " + t); }
        finally {
            speedKmh = rangeKm = consTenths = consShortTenths = -1;
            SpeedLimit.fail(true,"writer_stopped"); SpeedLimit.fail(false,"writer_stopped");
            try { publish(); } catch (Throwable ignored) { }
            try { Fuel.save(System.currentTimeMillis(), true); } catch (Throwable ignored) { }
            try { if (kombiService != null) kombiService.clearNotification(kombiListener); } catch (Throwable ignored) { }
            try { if (vehicleService != null) vehicleService.clearNotification(vehicleListener); } catch (Throwable ignored) { }
            try { if (trafficService != null) trafficService.clearNotification(trafficListener); } catch (Throwable ignored) { }
            try { if (driverService != null) driverService.clearNotification(driverListener); } catch (Throwable ignored) { }
        }
    }

    private static BundleContext bundleContext() {
        try {
            Class mc = Class.forName("de.audi.app.car.MenuCtrl");
            Object fw = mc.getMethod("getFramework", new Class[0]).invoke(null, new Object[0]);
            if (fw == null) return null;
            Class access = Class.forName("de.audi.atip.base.IFrameworkAccess");
            Method m = access.getMethod("getBundleCxt", new Class[0]);
            return (BundleContext)m.invoke(fw, new Object[0]);
        } catch (Throwable t) { lastError = "waiting for car framework: " + t; return null; }
    }

    private static DSIBase subscribe(BundleContext bc, String name, int[] attrs, Object listener) {
        try {
            ServiceReference ref = bc.getServiceReference(name);
            if (ref == null) return null;
            Object s = bc.getService(ref);
            if (!(s instanceof DSIBase)) return null;
            ((DSIBase)s).setNotification(attrs, (org.dsi.ifc.base.DSIListener)listener);
            line("subscribed " + name);
            return (DSIBase)s;
        } catch (Throwable t) { lastError = "subscribe " + name + ": " + t; return null; }
    }

    static void speedNow(org.dsi.ifc.global.CarBCSpeed s, int valid) {
        int v = -1;
        if (valid(valid) && s != null && s.speedValueState == 1 && s.speedUnit == 0
            && s.speedValue >= 0f && s.speedValue <= 400f) v = Math.round(s.speedValue);
        speedKmh = v; speedUpdates++;
        try { publishSpeed(); } catch (Throwable t) { lastError = "speed output: " + t; }
    }

    static void rangeNow(org.dsi.ifc.global.CarBCCurrentRange r, int valid) {
        rangeKm = valid(valid) && r != null && r.state == 1 && r.currentRangeUnit == 0
            && r.currentRangeValue >= 0 && r.currentRangeValue <= 3000 ? r.currentRangeValue : -1;
        rangeUpdates++;
    }
    static int tenths(org.dsi.ifc.global.CarBCConsumption c, int valid) {
        if (valid(valid) && c != null && c.state == 1 && c.consumptionUnit == 0
            && c.consumptionValue >= 1f && c.consumptionValue <= 50f) return Math.round(c.consumptionValue * 10f);
        return -1;
    }
    static int fuelLitres() { return rangeKm >= 0 && consTenths >= 0 ? Fuel.litres() : -1; }
    static boolean valid(int flag) { return (flag & ~0x80) == 1; }
    private static synchronized void publishSpeed() throws Exception {
        write(SPEED_FILE, speedKmh + " " + (++seq) + "\n");
    }
    static synchronized void publish() throws Exception {
        publishSpeed();
        write(FUEL_FILE, consTenths + " " + fuelLitres() + " " + (++seq) + "\n");
        publishLimit();
    }
    static synchronized void publishLimit() throws Exception { write(LIMIT_FILE, SpeedLimit.frame(++seq)); }
    static void write(String path, String text) throws Exception {
        FileOutputStream f = new FileOutputStream(path);
        try { f.write(text.getBytes("ISO-8859-1")); } finally { f.close(); }
    }
    static synchronized void line(String s) {
        try {
            File f = new File(PERSIST + "/data.log");
            if (f.length() > 524288L) return;
            FileOutputStream out = new FileOutputStream(f.getPath(), true);
            try { out.write((System.currentTimeMillis() + " " + s + "\n").getBytes("ISO-8859-1")); }
            finally { out.close(); }
        } catch (Throwable ignored) { }
    }
}
