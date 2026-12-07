package local.c7paoverlay;

/** Generated: empty methods of org.dsi.ifc.carvehiclestates.DSICarVehicleStatesListener, see VehicleListener.java for the ones used. */
public class VehicleListener implements org.dsi.ifc.carvehiclestates.DSICarVehicleStatesListener {
    public void asyncException(int a, String b, int c) { VehLog.lastError = "vehicle " + a + " " + b; }
    public void updateDynamicVehicleInfoHighFrequent(org.dsi.ifc.carvehiclestates.DynamicVehicleInfoHighFrequent d, int v) { try { VehLog.speedNow(d == null ? null : d.vehicleSpeed, v); } catch (Throwable t) { VehLog.lastError = "speed " + t; } }

    public void updateOilLevelViewOption(org.dsi.ifc.global.CarViewOption a0, int a1) { }
    public void updateOilLevelData(org.dsi.ifc.carvehiclestates.OilLevelData a0, int a1) { }
    public void updateVINViewOption(org.dsi.ifc.global.CarViewOption a0, int a1) { }
    public void updateVINData(java.lang.String a0, int a1) { }
    public void updateKeyViewOption(org.dsi.ifc.global.CarViewOption a0, int a1) { }
    public void updateKeyData(org.dsi.ifc.carvehiclestates.KeyData a0, int a1) { }
    public void updateDrvSchoolSystem(boolean a0, int a1) { }
    public void updateVehicleInfoViewOptions(org.dsi.ifc.carvehiclestates.VehicleInfoViewOptions a0, int a1) { }
    public void updateDynamicVehicleInfoHighFrequentViewOptions(org.dsi.ifc.carvehiclestates.DynamicVehicleInfoHighFrequentViewOptions a0, int a1) { }
    public void updateDynamicVehicleInfoMidFrequentViewOptions(org.dsi.ifc.carvehiclestates.DynamicVehicleInfoMidFrequentViewOptions a0, int a1) { }
    public void updateDynamicVehicleInfoMidFrequent(org.dsi.ifc.carvehiclestates.DynamicVehicleInfoMidFrequent a0, int a1) { }
    public void updateSemiStaticVehicleDataViewOptions(org.dsi.ifc.carvehiclestates.SemiStaticDataViewOptions a0, int a1) { }
    public void updateSemiStaticVehicleData(org.dsi.ifc.carvehiclestates.SemiStaticVehicleData a0, int a1) { }
    public void updateDynamicVehicleInfoSCR(org.dsi.ifc.carvehiclestates.DynamicVehicleInfoSCR a0, int a1) { }
}
