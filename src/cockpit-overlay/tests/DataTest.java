package local.c7paoverlay;
import java.io.*;
import org.dsi.ifc.global.*;
import org.dsi.ifc.carvehiclestates.*;

public class DataTest {
    static int passed;
    static void ok(String name, boolean value) { if (!value) throw new RuntimeException(name); passed++; }
    static String read(String p) throws Exception {
        FileInputStream in=new FileInputStream(p); byte[] b=new byte[256];int n=in.read(b);in.close();return new String(b,0,n,"ISO-8859-1");
    }
    public static void main(String[] args) throws Exception {
        new File(VehLog.PERSIST).mkdirs();new File(VehLog.OFF).getParentFile().mkdirs();new File(VehLog.OFF).createNewFile();
        CarViewOption a=new CarViewOption(), b=new CarViewOption(7,9);
        ok("stock defaults",a.getState()==0 && a.getReason()==0);
        ok("stock constructor",b.getState()==7 && b.getReason()==9);
        ok("stock string",b.toString().equals("ViewOption(state:7,reason:9)"));
        DynamicVehicleInfoHighFrequent d=new DynamicVehicleInfoHighFrequent();
        d.vehicleSpeed=new CarBCSpeed(1,52.4f,0);
        VehicleListener v=new VehicleListener();v.updateDynamicVehicleInfoHighFrequent(d,1);
        ok("speed kmh",VehLog.speedKmh==52);
        ok("speed heartbeat",read(VehLog.SPEED_FILE).startsWith("52 "));
        v.updateDynamicVehicleInfoHighFrequent(d,0);ok("invalid notification clears speed",VehLog.speedKmh==-1 && read(VehLog.SPEED_FILE).startsWith("-1 "));
        d.vehicleSpeed.speedUnit=1;v.updateDynamicVehicleInfoHighFrequent(d,1);ok("mph hidden",VehLog.speedKmh==-1);
        d.vehicleSpeed.speedUnit=0;d.vehicleSpeed.speedValue=Float.NaN;v.updateDynamicVehicleInfoHighFrequent(d,1);ok("NaN hidden",VehLog.speedKmh==-1);
        d.vehicleSpeed.speedValue=0;v.updateDynamicVehicleInfoHighFrequent(d,1);ok("zero is valid",VehLog.speedKmh==0);
        KombiListener kl=new KombiListener();
        kl.updateBCCurrentRange1(new CarBCCurrentRange(1,380,0),1);
        kl.updateBCLongTermAverageConsumption1(new CarBCConsumption(1,8.7f,0),1);
        ok("range and consumption",VehLog.rangeKm==380 && VehLog.consTenths==87);
        Fuel.configure();Fuel.car(VehLog.rangeKm,VehLog.consTenths);ok("initial estimate 33L",VehLog.fuelLitres()==33);
        Fuel.step(1000L,100,80,87);Fuel.step(4600L,100,80,87);
        ok("fuel counted down without assumed correction",Math.abs(Fuel.ml-(33060-8))<0.01);
        double previous=Fuel.shown;Fuel.car(390,87);ok("small range bump does not increase shown",Fuel.shown==previous);
        Fuel.car(600,87);ok("refuel recognised",Fuel.shown>previous+5000);
        Fuel.save(100000L,true);ok("state persisted",new File(Fuel.STATE).isFile());
        double state=Fuel.shown;Fuel.shown=Fuel.ml=-1;Fuel.load();ok("state reloaded",Math.abs(Fuel.shown-state)<1);
        VehLog.publish();String before=read(VehLog.FUEL_FILE);VehLog.publish();ok("counter changes at cruise",!before.equals(read(VehLog.FUEL_FILE)));
        kl.updateBCCurrentRange1(new CarBCCurrentRange(1,380,1),1);VehLog.publish();ok("invalid range hides cached estimate",VehLog.fuelLitres()==-1 && read(VehLog.FUEL_FILE).startsWith("87 -1 "));
        kl.updateBCLongTermAverageConsumption1(new CarBCConsumption(1,Float.NaN,0),1);ok("NaN consumption hidden",VehLog.consTenths==-1);
        kl.updateBCLongTermAverageConsumption1(new CarBCConsumption(1,8.7f,1),1);ok("other consumption unit hidden",VehLog.consTenths==-1);
        kl.updateBCCurrentRange1(new CarBCCurrentRange(1,380,0),0);ok("range validity checked",VehLog.rangeKm==-1);
        kl.updateBCShortTermAverageConsumption1(new CarBCConsumption(1,9.3f,0),1);ok("short term used only for estimate",VehLog.consShortTenths==93);
        System.out.println("DATA_TESTS_PASSED="+passed);
    }
}
