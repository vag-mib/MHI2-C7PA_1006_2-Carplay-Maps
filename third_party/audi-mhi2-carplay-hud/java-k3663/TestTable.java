// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 ekuka86. See LICENSE and NOTICE.md.
package com.luka.carplay.routeguidance;
// Host check for the rgi-table parser: java -cp out/cls:<lsd-compile.jar> com.luka.carplay.routeguidance.TestTable
import java.io.BufferedReader;
import java.io.StringReader;
import java.util.Hashtable;
public class TestTable {
    public static void main(String[] a) throws Exception {
        Hashtable h = new Hashtable();
        BAPBridge.parseTable(new BufferedReader(new StringReader("# c\n\n12 1 -2 300\n7\n 5 9\n")), h);
        short[] v = (short[]) h.get(new Integer(12));
        if (h.size() != 2 || v.length != 3 || v[1] != -2 || v[2] != 300 || ((short[]) h.get(new Integer(5)))[0] != 9 || h.get(new Integer(7)) != null)
            throw new AssertionError("parseTable broken: " + h);
        RouteGuidance.State st = new RouteGuidance.State();
        st.mType[0] = ManeuverMapper.MT_RIGHT_TURN; st.mJunctionAngles[0] = new int[0]; st.mJunctionType[0] = 0; st.mDrivingSide[0] = 0; st.mTurnAngle[0] = 0;
        short[] r = BAPBridge.encode(st, 0);
        st.mType[0] = ManeuverMapper.MT_LEFT_TURN;
        short[] l = BAPBridge.encode(st, 0);
        System.out.println("right=" + BAPBridge.join(r) + " left=" + BAPBridge.join(l));
        if (r == null || r[0] != 13 || r[1] != 192 || r[2] != -1 || l[0] != 13 || l[1] != 64 || l[2] != -1)
            throw new AssertionError("encode does not match the factory capture (13 192 -1 / 13 64 -1)");
        System.out.println("TestTable PASS");
    }
}
