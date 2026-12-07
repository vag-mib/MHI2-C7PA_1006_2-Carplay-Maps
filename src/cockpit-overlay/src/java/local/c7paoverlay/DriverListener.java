package local.c7paoverlay;

/** Generated: empty methods of org.dsi.ifc.cardriverassistance.DSICarDriverAssistanceListener, see DriverListener.java for the ones used. */
public class DriverListener implements org.dsi.ifc.cardriverassistance.DSICarDriverAssistanceListener {
    public void asyncException(int a,String b,int c) { try { SpeedLimit.fail(true,"tsd_async_exception"); } catch(Throwable ignored) { } }
    public void updateTSDSign1(org.dsi.ifc.cardriverassistance.TSDSignFct s,int valid) { try { SpeedLimit.tsd(s,valid); } catch(Throwable t) { SpeedLimit.fail(true,"tsd_callback_error"); } }
    public void updateTSDSystemOnOff(boolean on,int valid) { try { SpeedLimit.tsdEnabled(on,valid); } catch(Throwable t) { SpeedLimit.fail(true,"tsd_status_error"); } }

    public void updateACCViewOptions(org.dsi.ifc.cardriverassistance.ACCViewOptions a0, int a1) { }
    public void updateACCGongState(boolean a0, int a1) { }
    public void updateACCGongVolume(int a0, int a1) { }
    public void updateACCDrivingProgram(int a0, int a1) { }
    public void updateACCTimeGap(int a0, int a1) { }
    public void updateACCDefaultMode(int a0, int a1) { }
    public void updateACCCurveAssist(boolean a0, int a1) { }
    public void updateACCSpeedLimitAdoption(boolean a0, int a1) { }
    public void updateACCTrafficJamAssist(boolean a0, int a1) { }
    public void updateACCSpeedLimitOffset(int a0, int a1) { }
    public void updateACCDistanceWarning(org.dsi.ifc.cardriverassistance.ACCDistanceWarning a0, int a1) { }
    public void updatePACCSensibility(boolean a0, int a1) { }
    public void updatePACCMaxSpeed(org.dsi.ifc.global.CarBCSpeed a0, int a1) { }
    public void updatePACCMeanVelocity(org.dsi.ifc.global.CarBCSpeed a0, int a1) { }
    public void updatePACCMeanConsumption(org.dsi.ifc.global.CarBCConsumption a0, int a1) { }
    public void updatePACCCoastingPercentage(int a0, int a1) { }
    public void updatePACCDrivingProgram(int a0, int a1) { }
    public void updatePACCSystemState(int a0, int a1) { }
    public void acknowledgeACCSetFactoryDefault(boolean a0) { }
    public void updateAWVDistanceWarning(boolean a0, int a1) { }
    public void updateAWVViewOptions(org.dsi.ifc.cardriverassistance.AWVViewOptions a0, int a1) { }
    public void updateAWVSystem(int a0, int a1) { }
    public void updateAWVWarning(boolean a0, int a1) { }
    public void updateAWVGong(boolean a0, int a1) { }
    public void updateAWVGongVolume(int a0, int a1) { }
    public void updateAWVBrakeJerk(boolean a0, int a1) { }
    public void updateAWVEmergencyBrake(org.dsi.ifc.cardriverassistance.AWVEmergencyBrake a0, int a1) { }
    public void updateAWVWarningTimegap(int a0, int a1) { }
    public void acknowledgeAWVSetFactoryDefault(boolean a0) { }
    public void updateSWAViewOptions(org.dsi.ifc.cardriverassistance.SWAViewOptions a0, int a1) { }
    public void updateSWABrightness(int a0, int a1) { }
    public void updateSWAWarningTime(int a0, int a1) { }
    public void updateSWAFrequency(int a0, int a1) { }
    public void updateSWASystem(int a0, int a1) { }
    public void updateSWAGongState(boolean a0, int a1) { }
    public void updateSWAGongVolume(int a0, int a1) { }
    public void updateSWARCTASensorData(org.dsi.ifc.cardriverassistance.SWARCTASensorData a0, int a1) { }
    public void updateSWARCTA(boolean a0, int a1) { }
    public void updateSWAExitAssist(boolean a0, int a1) { }
    public void updateNVViewOptions(org.dsi.ifc.cardriverassistance.NVViewOptions a0, int a1) { }
    public void updateNVActivation(boolean a0, int a1) { }
    public void updateNVContrast(int a0, int a1) { }
    public void updateNVBrightness(int a0, int a1) { }
    public void updateNVObjectDetection(org.dsi.ifc.cardriverassistance.NVObjectDetection a0, int a1) { }
    public void updateNVColorPA(int a0, int a1) { }
    public void updateNVDesignPA(int a0, int a1) { }
    public void updateNVDisplay(int a0, int a1) { }
    public void updateNVZoomPanning(int a0, int a1) { }
    public void updateNVSound(int a0, int a1) { }
    public void updateNVSymbol(boolean a0, int a1) { }
    public void acknowledgeNVSetFactoryDefault(boolean a0) { }
    public void updateNVSystem(boolean a0, int a1) { }
    public void updateNVWarningTimegap(int a0, int a1) { }
    public void updateLDWHCAViewOptions(org.dsi.ifc.cardriverassistance.LDWHCAViewOptions a0, int a1) { }
    public void updateLDWWarningTime(int a0, int a1) { }
    public void updateLDWSteeringWheelVibration(int a0, int a1) { }
    public void updateHCAInterventionStyle(int a0, int a1) { }
    public void updateHCAToleranceLevel(int a0, int a1) { }
    public void acknowledgeLdwhcaSetFactoryDefault(boolean a0) { }
    public void updateLDWHCASystemOnOff(boolean a0, int a1) { }
    public void updateLDWHCAWarningSound(boolean a0, int a1, int a2) { }
    public void updateTSDViewOptions(org.dsi.ifc.cardriverassistance.TSDViewOptions a0, int a1) { }
    public void updateTSDTrailerDetection(boolean a0, int a1) { }
    public void updateTSDSign2(org.dsi.ifc.cardriverassistance.TSDSignFct a0, int a1) { }
    public void updateTSDSign3(org.dsi.ifc.cardriverassistance.TSDSignFct a0, int a1) { }
    public void updateTSDSign4(org.dsi.ifc.cardriverassistance.TSDSignFct a0, int a1) { }
    public void updateTSDSign5(org.dsi.ifc.cardriverassistance.TSDSignFct a0, int a1) { }
    public void updateTSDRoadSignFilter(org.dsi.ifc.cardriverassistance.TSDRoadSignFilter a0, int a1) { }
    public void acknowledgeTsdSetFactoryDefault(boolean a0) { }
    public void updateTSDSpeedWarningThreshold(boolean a0, org.dsi.ifc.global.CarBCSpeed a1, int a2) { }
    public void updateTSDTrailerSpeedLimit(org.dsi.ifc.global.CarBCSpeed a0, int a1) { }
    public void updateTSDSystemMessages(org.dsi.ifc.cardriverassistance.TSDSystemMessages a0, int a1) { }
    public void updateTSDSpeedWarningAcoustics(boolean a0, int a1) { }
    public void updateMKEViewOptions(org.dsi.ifc.cardriverassistance.MKEViewOptions a0, int a1) { }
    public void updateMKESystemOnOff(boolean a0, int a1) { }
    public void acknowledgeMKESetFactoryDefault(boolean a0) { }
    public void updatePAViewOptions(org.dsi.ifc.cardriverassistance.PAViewOptions a0, int a1) { }
    public void updatePASystemOnOff(boolean a0, int a1) { }
    public void acknowledgePASetFactoryDefault(boolean a0) { }
    public void updatePAConfigInformation(boolean a0, int a1) { }
    public void updatePAConfigWarning(boolean a0, int a1) { }
    public void updatePAWarningTimegap(int a0, int a1) { }
    public void updateCurveAssistSystemOnOff(boolean a0, int a1) { }
    public void acknowledgeCurveAssistSetFactoryDefault(boolean a0) { }
    public void updateFTAViewOptions(org.dsi.ifc.cardriverassistance.FTAViewOptions a0, int a1) { }
    public void updateFTASystemOnOff(boolean a0, int a1) { }
    public void updateFTASensorData(org.dsi.ifc.cardriverassistance.FTASensorData a0, int a1) { }
}
