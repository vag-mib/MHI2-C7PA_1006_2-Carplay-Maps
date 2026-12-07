/* SPDX-License-Identifier: GPL-3.0-only
 * Read-only native current-limit inputs; no configuration or warning commands.
 * DSI field meanings are checked against the exact CN1006 compile API.
 */
package local.c7paoverlay;

import org.dsi.ifc.trafficregulation.TrafficSignInformation;
import org.dsi.ifc.trafficregulation.SpeedLimitInfo;
import org.dsi.ifc.cardriverassistance.TSDSignFct;
import org.dsi.ifc.cardriverassistance.TSDSignInfo;

public final class SpeedLimit {
    private static int nav = -1, sign = -1, updates, navEvents, signEvents;
    private static int tsdOn = -1;
    private static long navTime, signTime;
    private static String reason = "waiting_for_native_data";
    private static String navRaw = "none", signRaw = "none";
    private SpeedLimit() { }
    static boolean plausible(int n) { return n >= 5 && n <= 300 && n != 255; }

    static void traffic(TrafficSignInformation info, int validity) {
        synchronized (SpeedLimit.class) {
            navEvents++; navTime = System.currentTimeMillis(); nav = -1;
            reason = "traffic_invalid";
            SpeedLimitInfo raw = info == null ? null : info.highestPrioritySpeedLimit;
            navRaw = "v" + validity + "/limit" + (raw == null ? -1 : raw.speedLimit)
                + "/type" + (raw == null ? -1 : raw.speedLimitType) + "/unit" + (raw == null ? -1 : raw.speedUnit);
            if (VehLog.valid(validity) && info != null) {
                SpeedLimitInfo s = info.highestPrioritySpeedLimit;
                int selectedSign = 0, additional = 0;
                if (info.highestPrioritySign == 1) { selectedSign = info.trafficSignOne; additional = info.additionalSignOne; }
                if (info.highestPrioritySign == 2) { selectedSign = info.trafficSignTwo; additional = info.additionalSignTwo; }
                if (info.highestPrioritySign == 3) { selectedSign = info.trafficSignThree; additional = info.additionalSignThree; }
                boolean ended = selectedSign >= 60 && selectedSign <= 114
                    || selectedSign == 119 || selectedSign == 120
                    || selectedSign == 121 || selectedSign == 123 || selectedSign == 124;
                boolean conditional = additional != 0 && additional != 256 && additional != 257;
                if (ended) { sign = -1; reason = "native_end_of_limit"; }
                else if (conditional) { reason = "conditional_traffic_sign_hidden"; }
                else if (s != null && s.speedLimitType == 1 && s.speedUnit == 0 && plausible(s.speedLimit)) {
                    nav = s.speedLimit; reason = "valid_native_current_limit";
                } else { reason = "traffic_no_conventional_metric_limit"; }
            }
            updates++;
        }
        publish();
    }

    static boolean isLimit(int code) {
        return code == 1 || code == 3 || code == 49 || code == 50 || code == 65 || code == 66
            || code == 81 || code == 82 || code == 97 || code == 98 || code == 113 || code == 114
            || code == 129 || code == 130;
    }
    static boolean isEnd(int code) {
        return code == 2 || code == 4 || code == 13 || code == 14 || code == 51 || code == 52
            || code == 57 || code == 58 || code == 67 || code == 68 || code == 73 || code == 74
            || code == 83 || code == 84 || code == 89 || code == 90 || code == 99 || code == 100
            || code == 105 || code == 106 || code == 115 || code == 116 || code == 121 || code == 122
            || code == 131 || code == 132 || code == 137 || code == 138;
    }
    static void tsd(TSDSignFct s, int validity) {
        synchronized (SpeedLimit.class) {
            signEvents++; signTime = System.currentTimeMillis(); sign = -1;
            reason = "tsd_invalid_or_not_effective";
            signRaw = "v" + validity + "/sign" + (s == null ? -1 : s.sign) + "/value" + (s == null ? -1 : s.signDynamicValue)
                + "/add" + (s == null ? -1 : s.addSign) + "/effective" + (s != null && s.signInfo != null && s.signInfo.signEffective)
                + "/mph" + (s != null && s.signInfo != null && s.signInfo.mph) + "/enabled" + tsdOn;
            if (VehLog.valid(validity) && s != null && s.signInfo != null) {
                TSDSignInfo i = s.signInfo;
                boolean effective = tsdOn != 0 && i.signEffective && (i.sourceIsCamera || i.sourceIsDatabase || i.sourceIsFusion);
                if (effective && isEnd(s.sign)) {
                    nav = -1; reason = "native_end_of_limit";
                } else if (effective && !i.mph && (s.addSign == 0 || s.addSign == 1)
                        && isLimit(s.sign) && plausible(s.signDynamicValue)) {
                    sign = s.signDynamicValue; reason = "valid_effective_primary_sign";
                } else if (effective && s.addSign > 1) { reason = "conditional_primary_sign_hidden"; }
            }
            updates++;
        }
        publish();
    }
    static void tsdEnabled(boolean enabled, int validity) {
        synchronized (SpeedLimit.class) { tsdOn = VehLog.valid(validity) && enabled ? 1 : 0; }
        if (tsdOn == 1) return;
        fail(true, "tsd_disabled_or_unavailable");
    }
    static void fail(boolean camera, String text) {
        synchronized (SpeedLimit.class) {
            if (camera) sign = -1; else nav = -1;
            reason = text; updates++;
        }
        publish();
    }
    static synchronized int value() { return sign >= 0 ? sign : nav; }
    static synchronized int source() { return sign >= 0 ? 2 : nav >= 0 ? 1 : 0; }
    static synchronized String frame(int sequence) { return value() + " " + source() + " " + sequence + "\n"; }
    static synchronized String status(long now) {
        return "limitKmh=" + value() + " limitSource=" + source() + " limitState=" + (value() >= 0 ? "valid" : "no_current_limit") + " limitLastEvent=" + reason
            + " nativeEvents=" + navEvents + " tsdEvents=" + signEvents
            + " nativeAgeMs=" + (navTime == 0 ? -1 : now-navTime)
            + " tsdAgeMs=" + (signTime == 0 ? -1 : now-signTime) + " limitUpdates=" + updates + " navRaw=" + navRaw + " tsdRaw=" + signRaw;
    }
    private static void publish() {
        try { VehLog.publishLimit(); } catch (Throwable t) { VehLog.lastError = "limit output: " + t; }
    }
}
