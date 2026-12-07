package local.c7paoverlay;

/** Generated: empty methods of org.dsi.ifc.trafficregulation.DSITrafficRegulationListener, see TrafficListener.java for the ones used. */
public class TrafficListener implements org.dsi.ifc.trafficregulation.DSITrafficRegulationListener {
    public void asyncException(int a,String b,int c) { try { SpeedLimit.fail(false,"traffic_async_exception"); } catch(Throwable ignored) { } }
    public void updateCurrentTrafficSign(org.dsi.ifc.trafficregulation.TrafficSignInformation s,int valid) { try { SpeedLimit.traffic(s,valid); } catch(Throwable t) { SpeedLimit.fail(false,"traffic_callback_error"); } }

    public void updateCountrySpeedInformation(org.dsi.ifc.trafficregulation.RoadClassSpeedInfo[] a0, int a1) { }
    public void updateTrafficSignOnRoute(org.dsi.ifc.trafficregulation.TrafficSignInformationOnRoute[] a0, int a1) { }
    public void requestRoadClassSpeedInfoForCountryResult(org.dsi.ifc.trafficregulation.RoadClassSpeedInfo[] a0, int a1) { }
    public void updateTrailerStatus(int a0, int a1) { }
}
