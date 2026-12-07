package local.c7paoverlay;
import java.io.File;
import org.dsi.ifc.trafficregulation.*;
import org.dsi.ifc.cardriverassistance.*;
import org.dsi.ifc.global.*;
public class SpeedLimitTest {
    static int passed;
    static void ok(String name,boolean value){if(!value)throw new RuntimeException(name);passed++;}
    static TrafficSignInformation nav(int limit,int type,int unit){
        TrafficSignInformation s=new TrafficSignInformation();s.highestPrioritySpeedLimit=new SpeedLimitInfo(limit,type,unit);return s;
    }
    static TSDSignFct sign(int code,int value){
        TSDSignInfo info=new TSDSignInfo();info.sourceIsCamera=true;info.signEffective=true;
        return new TSDSignFct(code,value,0,"",info);
    }
    public static void main(String[] args)throws Exception{
        new File(VehLog.PERSIST).mkdirs();new File(VehLog.OFF).getParentFile().mkdirs();new File(VehLog.OFF).createNewFile();
        ok("starts empty",SpeedLimit.value()==-1&&SpeedLimit.source()==0);
        TrafficListener tl=new TrafficListener();DriverListener dl=new DriverListener();
        tl.updateCurrentTrafficSign(nav(50,1,0),1);ok("native navigation 50",SpeedLimit.value()==50&&SpeedLimit.source()==1);
        tl.updateCurrentTrafficSign(nav(70,1,0),129);ok("initial notification flag accepted",SpeedLimit.value()==70);
        tl.updateCurrentTrafficSign(nav(80,1,0),2);ok("invalid event clears navigation",SpeedLimit.value()==-1);
        tl.updateCurrentTrafficSign(nav(50,2,0),1);ok("recommended speed is not a limit",SpeedLimit.value()==-1);
        tl.updateCurrentTrafficSign(nav(50,1,1),1);ok("imperial limit not relabelled kmh",SpeedLimit.value()==-1);
        tl.updateCurrentTrafficSign(nav(0,1,0),1);ok("zero hidden",SpeedLimit.value()==-1);
        tl.updateCurrentTrafficSign(nav(255,1,0),1);ok("unknown sentinel hidden",SpeedLimit.value()==-1);
        tl.updateCurrentTrafficSign(nav(301,1,0),1);ok("out of range hidden",SpeedLimit.value()==-1);
        tl.updateCurrentTrafficSign(null,1);ok("missing info hidden",SpeedLimit.value()==-1);
        TrafficSignInformation conditional=nav(30,1,0);conditional.highestPrioritySign=1;conditional.additionalSignOne=258;
        tl.updateCurrentTrafficSign(conditional,1);ok("wet-condition sign not shown as unconditional",SpeedLimit.value()==-1);
        tl.updateCurrentTrafficSign(nav(50,1,0),1);
        dl.updateTSDSign1(sign(81,60),1);ok("effective CN primary sign wins",SpeedLimit.value()==60&&SpeedLimit.source()==2);
        dl.updateTSDSign1(sign(1,80),129);ok("EU primary sign and initial flag",SpeedLimit.value()==80&&SpeedLimit.source()==2);
        TSDSignFct s=sign(81,90);s.signInfo.signEffective=false;dl.updateTSDSign1(s,1);ok("inactive sign falls back to native nav",SpeedLimit.value()==50&&SpeedLimit.source()==1);
        s=sign(81,90);s.signInfo.mph=true;dl.updateTSDSign1(s,1);ok("mph camera value rejected",SpeedLimit.value()==50);
        s=sign(81,40);s.addSign=2;dl.updateTSDSign1(s,1);ok("conditional camera sign rejected",SpeedLimit.value()==50);
        dl.updateTSDSign1(sign(81,60),1);dl.updateTSDSystemOnOff(false,1);ok("camera off uses available nav",SpeedLimit.value()==50);
        dl.updateTSDSign1(sign(81,60),1);ok("camera-off stale notification ignored",SpeedLimit.value()==50);
        dl.updateTSDSystemOnOff(true,1);dl.updateTSDSign1(sign(81,60),1);ok("camera re-enabled",SpeedLimit.value()==60);
        dl.updateTSDSign1(sign(83,60),1);ok("end sign clears old nav and camera",SpeedLimit.value()==-1);
        tl.updateCurrentTrafficSign(nav(70,1,0),1);ok("fresh native event after end",SpeedLimit.value()==70);
        s=sign(81,60);s.signInfo.sourceIsCamera=false;dl.updateTSDSign1(s,1);ok("missing sign source rejected",SpeedLimit.value()==70);
        s=sign(81,60);s.signInfo.sourceIsFusion=true;dl.updateTSDSign1(s,1);ok("effective fused sign",SpeedLimit.value()==60);
        dl.asyncException(1,"lost",0);ok("sign source failure falls back",SpeedLimit.value()==70&&SpeedLimit.source()==1);
        tl.asyncException(1,"lost",0);ok("both sources unavailable hides circle",SpeedLimit.value()==-1);
        TrafficSignInformation ended=nav(50,1,0);ended.highestPrioritySign=1;ended.trafficSignOne=70;
        tl.updateCurrentTrafficSign(ended,1);ok("native speed-limit end enum not treated as 70",SpeedLimit.value()==-1);
        tl.updateCurrentTrafficSign(nav(120,1,0),1);String a=SpeedLimit.frame(1),b=SpeedLimit.frame(2);
        ok("retained attribute has changing writer counter",a.equals("120 1 1\n")&&b.equals("120 1 2\n"));
        VehLog.speedNow(new CarBCSpeed(1,40,0),129);ok("initial speed supported",VehLog.speedKmh==40);
        ok("initial consumption supported",VehLog.tenths(new CarBCConsumption(1,8.7f,0),129)==87);
        VehLog.rangeNow(new CarBCCurrentRange(1,300,0),129);ok("initial range supported",VehLog.rangeKm==300);
        ok("other validity bits rejected",!VehLog.valid(0x8001)&&!VehLog.valid(130));
        System.out.println("SPEED_LIMIT_DATA_PASSED="+passed);
    }
}
