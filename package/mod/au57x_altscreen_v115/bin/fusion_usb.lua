--[[
-- usblauncher replaces: mcd for mounting filesystems on USB devices;
-- enum-devices and enum-usb for starting USB drivers;
-- usbpub for publishing device, driver, and mount PPS objects
os.execute'slay mcd'
os.execute'slay enum-devices'
os.execute'slay enum-usb'
os.execute'slay usbpub'
--]]

--[[
Host_Stack = {
	cmd  = 'io-usb -cvvv  -domap4430-mg ioport=0x4a0ab000,irq=124,verbose';
	path = '/dev/otg/io-usb';
 }

Device_Stack = {
	cmd  = 'io-usb-dcd -vvv -d usbumass-omap4430-musbmhdrc ioport=0x4a0ab000,irq=124,verbose';
	path = '/dev/otg/io-usb-dcd';
}
--]]
--[[
MirrorLink = {
	version = 0x0101;
	vendor_id = 0xABAB;
	blacklist = {
		{ vid = 0x0781; did = 0x74e0 }; -- SanDisk Sansa Fuze+
		{ vid = 0x0951; did = 0x1624 }; -- Kingston DataTraveler G2
		{ vid = 0x05ac;              }; -- any Apple device
	};
	timeout = 2000;
	ignore  = false;
	stall_reset = false;
}
--]]

------------------------------------------------------------------------------

	USB_CLASS_DEVICE = 0x00
	USB_CLASS_AUDIO = 0x01
		USB_AUDIO_PROTOCOL_CONTROL = 0x01
		USB_AUDIO_PROTOCOL_STREAMING = 0x02
		USB_AUDIO_PROTOCOL_MIDI_STREAMING = 0x03
	USB_CLASS_COMMS = 0x02
		USB_COMMS_SUBCLASS_DIRECT_LINE = 0x01
		USB_COMMS_SUBCLASS_MODEM = 0x02
		USB_COMMS_SUBCLASS_TELEPHONE = 0x03
		USB_COMMS_SUBCLASS_MULTICHANNEL = 0x04
		USB_COMMS_SUBCLASS_CAPI_CONTROL = 0x05
		USB_COMMS_SUBCLASS_ETHERNET = 0x06
		USB_COMMS_SUBCLASS_ATM = 0x07
		USB_COMMS_SUBCLASS_WIRELESS_HANDSET = 0x08
		USB_COMMS_SUBCLASS_DEVICE_MGMT = 0x09
		USB_COMMS_SUBCLASS_MOBILE_DIRECT_LINE = 0x0a
		USB_COMMS_SUBCLASS_OBEX = 0x0b
		USB_COMMS_SUBCLASS_NCM  = 0x0d
		USB_COMMS_SUBCLASS_ETHERNET_EMULATION = 0x0c
			USB_COMMS_PROTOCOL_ETHERNET_EMULATION = 0x07
	USB_CLASS_HID = 0x03
		USB_HID_SUBCLASS_NONE = 0x00
			USB_HID_PROTOCOL_NONE = 0x00
			USB_HID_PROTOCOL_KEYBOARD = 0x01
			USB_HID_PROTOCOL_MOUSE = 0x02
		USB_HID_SUBCLASS_BOOTINTERFACE = 0x01
	USB_CLASS_PHYSICAL = 0x05
	USB_CLASS_IMAGING = 0x06
		USB_IMAGING_SUBCLASS_STILL = 0x01
			USB_IMAGING_STILL_PROTOCOL_PTP = 0x01
	USB_CLASS_PRINTER = 0x07
	USB_CLASS_MASS_STORAGE = 0x08
	USB_CLASS_HUB = 0x09
		USB_HUB_PROTOCOL_FULL = 0x00
		USB_HUB_PROTOCOL_HI_SINGLE_TT = 0x01
		USB_HUB_PROTOCOL_HI_MULTIPLE_TT = 0x02
	USB_CLASS_CDC_DATA = 0x0a
	USB_CLASS_SMART_CARD = 0x0b
	USB_CLASS_CONTENT_SECURITY = 0x0d
	USB_CLASS_VIDEO = 0x0e
	USB_CLASS_DIAGNOSTIC = 0xdc
	USB_CLASS_WIRELESS = 0xe0
		USB_WIRELESS_SUBCLASS_RADIO = 0x01
			USB_WIRELESS_PROTOCOL_BLUETOOTH_PI = 0x01
			USB_WIRELESS_PROTOCOL_UWB_RCI = 0x02
			USB_WIRELESS_PROTOCOL_RNDIS = 0x03
		USB_WIRELESS_SUBCLASS_ADAPTER = 0x02
			USB_WIRELESS_PROTOCOL_HOST_WIRE = 0x01
			USB_WIRELESS_PROTOCOL_DEVICE_WIRE = 0x02
			USB_WIRELESS_PROTOCOL_DEVICE_WIRE_ISOCHRONOUS = 0x03
	USB_CLASS_MISC = 0xef
	USB_CLASS_APPSPEC = 0xef
		USB_APPSPEC_SUBCLASS_FIRMWARE_UPDATE = 0x01
			USB_APPSPEC_PROTOCOL_FIRMWARE_UPDATE = 0x01
		USB_APPSPEC_SUBCLASS_IRDA_BRIDGE = 0x02
			USB_APPSPEC_PROTOCOL_IRDA_BRIDGE = 0x00
		USB_APPSPEC_SUBCLASS_TEST_MEASURE = 0x03
			USB_APPSPEC_PROTOCOL_TMC = 0x00
			USB_APPSPEC_PROTOCOL_USB488 = 0x01
	USB_CLASS_VENDOR_SPECIFIC = 0xff
	
	USB_PATH = "/dev/io-usb/io-usb"
	
	DRVRLIM_LM_DELAY = 5000

------------------------------------------------------------------------------

-- All devices included within ski_devices are never touched
--skip_devices = {
--}

-- foreach (skip_devices) {
--     Ignore;  -- don't even attach to these devices
--}

-- basic options for devb-umass
DISK_OPTS  = "cam quiet blk devdir=/dev/umass,cache=2m,vnode=384,auto=none,delwri=2:2,noatime disk name=umass cdrom name=umasscd";
UMASS_OPTS = "umass mpoll=2000:250:40,priority=21,path=$(USB_PATH)";

-- table of specific MSC devices that can't handle Microsoft descriptor queries
-- By specifying the vid/did, the rule is tried before any generic rules
known_msc = {
	device(0x0781, 0x5567);	-- SanDisk Cruzer Blade
        device(0x0951, 0x168e); -- Kingston Traveler USB-Stick 3.0
}

-- Intenso Ultra Line 
device(0x090c, 0x1000) { 
	class(USB_CLASS_MASS_STORAGE) { 
		driver"devb-umass cam quiet blk devdir=/dev/umass,cache=2m,vnode=384,auto=none,delwri=2:2,noatime disk name=umass,maxio=8 cdrom name=umasscd $(UMASS_OPTS),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),iface=$(iface),ign_remove"; 
	}; 
}; 

foreach (known_msc) {
    driver"devb-umass $(DISK_OPTS) $(UMASS_OPTS),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),iface=$(iface),ign_remove";
}

--Workaround for HTC One(M8) device, as it is not possible to handle in MTP generic rule
product (0x0bb4, 0x0f25, 0x0fb5) {  
                                                                                                                         
    class(USB_CLASS_IMAGING, USB_IMAGING_SUBCLASS_STILL, USB_IMAGING_STILL_PROTOCOL_PTP) {   
        driver"$(custom)";                                                                                
        --driver "io-fs-media -c files=200000 -dpfs,device=$(busno):$(devno):$(iface),usbpath=$(USB_PATH),exitonconnerr,timeouts=45000:10000:10000,ppspath=/ramdisk/pps/mtp$(logverbose)";
    };
};

-- GAL blacklist, those device will be skipped
--[[
AOA = { 
    blacklist = { 
        { vid = 0x05ac; };               -- Any Apple device
        { vid = 0x0781; did = 0x5530 };  -- SanDisk Cruzer  
    }; 
}
--]]

-- Huawei ME909Tu/Au-120
device(0x12d1, 0x1573) {
    configuration(2) {
        interface(0) {
            driver"/etc/scripts/huawei.sh attached normal_mode vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno) -opath=$(USB_PATH),busnum=$(busno),devnum=$(devno)";
            removal"/etc/scripts/huawei.sh removed normal_mode vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno) -opath=$(USB_PATH),busnum=$(busno),devnum=$(devno)";
        };
    };

    configuration(1) {
        interface(0) {
               driver"/etc/scripts/huawei.sh attached swdl_mode vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno) -opath=$(USB_PATH),busnum=$(busno),devnum=$(devno)";
               removal"/etc/scripts/huawei.sh removed swdl_mode vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno) -opath=$(USB_PATH),busnum=$(busno),devnum=$(devno)";
        };
    };
};

-- artf343343
-- Sony Experia Z1 in MSC mode is not handled generically as devb-umass is needed of 3 seconds delay approximately
device(0x0fce, 0xe19e) {
    class(USB_CLASS_MASS_STORAGE) {
        driver"devb-umass $(DISK_OPTS) $(UMASS_OPTS),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),iface=$(iface),ign_remove,rsettle=3000";
    };
};
device(0x0fce, 0xe1a7) {
    class(USB_CLASS_MASS_STORAGE) {
        driver"devb-umass $(DISK_OPTS) $(UMASS_OPTS),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),iface=$(iface),ign_remove,rsettle=3000";
    };
};
-- artf363781
device(0x0fce, 0x01ba) {
    class(USB_CLASS_MASS_STORAGE) {
        driver"devb-umass $(DISK_OPTS) $(UMASS_OPTS),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),iface=$(iface),ign_remove,rsettle=3000";
    };
};
device(0x0fce, 0xe1ba) {
    class(USB_CLASS_MASS_STORAGE) {
        driver"devb-umass $(DISK_OPTS) $(UMASS_OPTS),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),iface=$(iface),ign_remove,rsettle=3000";
    };
};

-- Cowan J3 in MTP mode is overridden
device(0x0e21, 0x0921) {
    ms_desc("MTP") {
	driver"devb-umass $(DISK_OPTS) $(UMASS_OPTS),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),iface=$(iface),ign_remove";
    };
};

-- Cowon X7 in MTP mode is overridden (Bugfix for artf151889)
device(0x0e21, 0x0931) {
    ms_desc("MTP") {
        driver"devb-umass $(DISK_OPTS) $(UMASS_OPTS),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),iface=$(iface),ign_remove";
    };
};

-- artf381858/KPM6930308
-- Smasung Galaxy J3
device(0x04e8, 0x6860) {                                                                                                                   
    class(USB_CLASS_IMAGING, USB_IMAGING_SUBCLASS_STILL, USB_IMAGING_STILL_PROTOCOL_PTP) {   
        driver "io-fs-media -c files=200000 -dpfs,device=$(busno):$(devno):$(iface),usbpath=$(USB_PATH),exitonconnerr,timeouts=45000:10000:10000,ppspath=/ramdisk/pps/mtp$(logverbose)";
    };
};

-- generic MTP rule should proceed generic MSC (mass storage) rule so that it is tried first.
device() {
    configuration() {
        -- Ignore some device classes often reported by Android devices in order to avoid starting of multiple io-fs-media instances
        class(USB_CLASS_COMMS) {
            Ignore;
        };
        class(USB_CLASS_CDC_DATA) {
            Ignore;
        }; 
        -- first handle the MS queries before evaluating other usb classes
        ms_desc("MTP") {
            driver"$(custom)";
        };
    };
};

-- generic mass storage rule
device() {
  class(USB_CLASS_MASS_STORAGE) {
        driver"devb-umass $(DISK_OPTS) $(UMASS_OPTS),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),iface=$(iface),ign_remove";
    };
};

-- Old SMSC-USB-Hub is overridden 
-- Need to start 2nd usblauncher instance with launching usb-stack in HOST mode
device(0x0424, 0x4040) {
    class(USB_CLASS_MASS_STORAGE) {
        old_media_connector_inserted = function(obj)
	        print('"[usblauncher.lua] old 0x4040 media connector detected"')
	        local runMode = os.getenv("RUN_MODE")
            if runMode ~= "hb_testmode" or runMode ~= "hb_production" then
	            local bLsResult = os.execute("ls /tmp/usblauncherFlag_mediaconnector_*")
	            if bLsResult then
	                return 'echo "[usblauncher.lua] old 0x4040 media connector NoOp because either 0x4040 or 0x2530 already detected"'
	            else
	                os.execute("touch /tmp/usblauncherFlag_mediaconnector_4040")
	                if posix.stat("/mnt/app/usblauncherVerbosity-vv_enabled") then
	        			return "usblauncher -w 10000 -r -e -vv -c /ramdisk/as_fusion_v115/fusion_otg.lua -M /etc/mcd_otg.mnt -t -l -m /ramdisk/pps -p 2 -s /mnt/app/armle/lib/dll/pubs -n /dev/io-usb/otg -S 1"
		        	elseif posix.stat("/mnt/app/usblauncherVerbosity-vvvvvv_enabled") then
		        		return "usblauncher -w 10000 -r -e -vvvvvv -c /ramdisk/as_fusion_v115/fusion_otg.lua -M /etc/mcd_otg.mnt -t -l -m /ramdisk/pps -p 2 -s /mnt/app/armle/lib/dll/pubs -n /dev/io-usb/otg -S 1"
		        	else
		        		return "usblauncher -w 10000 -r -e -v -c /ramdisk/as_fusion_v115/fusion_otg.lua -M /etc/mcd_otg.mnt -t -l -m /ramdisk/pps -p 2 -s /mnt/app/armle/lib/dll/pubs -n /dev/io-usb/otg -S 1"
		        	end	      
	            end
            else
                return 'echo "[usblauncher.lua] old 0x4040 media connector NoOp because production mode"'  
            end
        end;
        old_media_connector_removed = function(obj)
            os.remove("/tmp/usblauncherFlag_mediaconnector_4040")
            return 'echo "[usblauncher.lua] old 0x4040 media connector removed"'
        end;
        driver"$(old_media_connector_inserted)";
        removal"$(old_media_connector_removed)";
    };
};

-- New Microchip-USB-Hub is overridden 
-- Need to start 2nd usblauncher instance without launching usb-stack in HOST mode, setting option "-H"
device(0x0424, 0x2530) {
    new_media_connector_inserted = function(obj)
        print('"[usblauncher.lua] new 0x2530 media connector detected"')
        -- Check if there was already at least one bridge device found.
        local runMode = os.getenv("RUN_MODE")
        if runMode ~= "hb_testmode" or runMode ~= "hb_production" then
	        local bLsResult = os.execute("ls /tmp/usblauncherFlag_mediaconnector_*")
	        local sTouchCommand = string.format("touch /tmp/usblauncherFlag_mediaconnector_2530_%u", obj.devno)
	        os.execute(sTouchCommand)
	        if bLsResult then
	            return 'echo "[usblauncher.lua] new 0x2530 media connector NoOp because either 0x4040 or 0x2530 already detected"'
	        else
	        	if posix.stat("/mnt/app/usblauncherVerbosity-vv_enabled") then
	        		return "usblauncher -w 10000 -H -r -e -vv -c /ramdisk/as_fusion_v115/fusion_otg.lua -M /etc/mcd_otg.mnt -t -l -m /ramdisk/pps -p 2 -s /mnt/app/armle/lib/dll/pubs -n /dev/io-usb/otg -S 1"
		        elseif posix.stat("/mnt/app/usblauncherVerbosity-vvvvvv_enabled") then
		        	return "usblauncher -w 10000 -H -r -e -vvvvvv -c /ramdisk/as_fusion_v115/fusion_otg.lua -M /etc/mcd_otg.mnt -t -l -m /ramdisk/pps -p 2 -s /mnt/app/armle/lib/dll/pubs -n /dev/io-usb/otg -S 1"
		        else
		        	return "usblauncher -w 10000 -H -r -e -v -c /ramdisk/as_fusion_v115/fusion_otg.lua -M /etc/mcd_otg.mnt -t -l -m /ramdisk/pps -p 2 -s /mnt/app/armle/lib/dll/pubs -n /dev/io-usb/otg -S 1"
		        end
	        end
	    else
	        return 'echo "[usblauncher.lua] new 0x2530 media connector NoOp because production mode"'  
	    end
    end;
    new_media_connector_removed = function(obj)
        local sRemoveCommand = string.format("/tmp/usblauncherFlag_mediaconnector_2530_%u", obj.devno)
        os.remove(sRemoveCommand)
        return 'echo "[usblauncher.lua] new 0x2530 media connector removed"'
    end;
    driver"$(new_media_connector_inserted)";
    removal"$(new_media_connector_removed)";
};

--iPod
product(0x05AC, 0x1200, 0x12FF) {        
    -- iPod Connection via SMSC-USB-Hub
    -- In case of SMSC-Eval board, please change the addr=0x11 to addr=0x10 within the args of io-fs-media  
    class(USB_CLASS_HID) {
        -- Check existence of customer update and set path to ipod configuration accordingly, env CUSTOMER_UPDATE_FLAG_AVAILABLE set within startup.sh
        ipod_hid_inserted = function(obj)
            local sdcard  = "/fs/sda0"
            local ipodlog = "/mnt/ota/system/logs/ipod.log"
            local counter = 0

            if posix.stat("/etc/ipodlogging_enabled") then
                if posix.stat(sdcard) then
                    while posix.stat(sdcard .. "/__ipodtraces/ipod_" .. counter .. ".log") do
                        counter = counter + 1
                    end
                    ipodlogfile = "ipod_" .. counter .. ".log"
                    if os.execute("mount -uw " .. sdcard) then
                        print("[usblauncher.lua] SDCARD (" .. sdcard .. ") mounted in read-write mode. This is performance critical")
                        if os.execute("mkdir -p " .. sdcard .. "/__ipodtraces && touch " .. sdcard .. "/__ipodtraces/" .. ipodlogfile) then
                            ipodlog = sdcard .. "/__ipodtraces/" .. ipodlogfile
                        else
                            print("[usblauncher.lua] error creating traces directory on the sdcard (" .. sdcard .. ")")
                        end
                    else
                        print("[usblauncher.lua] SDCARD (" .. sdcard .. ") could not be mounted as read-write")
                        os.execute("mount -ur " .. sdcard)
                    end
                end

                print("[usblauncher.lua] IPOD LOGGING TO " .. ipodlog)
                logverbose = ",verbose=6,logfile=" .. ipodlog
            else
                logverbose = ""
            end

            local sFlagToCheck = string.format("/tmp/smFlagLaunch_iAP1_%.2u_%.2u", obj.upstream_device_address, obj.upstream_port)
            local bSmFlagWritten = posix.stat(sFlagToCheck) or posix.stat("/tmp/smFlagLaunch_iAP1_force")
            local bNewMediaconnectorAndFlag = bSmFlagWritten and os.execute("ls /tmp/usblauncherFlag_mediaconnector_2530_*")
            if bNewMediaconnectorAndFlag or posix.stat("/tmp/usblauncherFlag_mediaconnector_4040") then
                local sReturn = "io-fs-media -dipod,"
                local sMountPath = string.format("mount=/fs/ipod-%.2u,pps=/ramdisk/pps/ipod-%.2u", obj.devno, obj.devno)
                if posix.stat(posix.getenv("CUSTOMER_UPDATE_FLAG_AVAILABLE")) then
                    sReturn = sReturn .. "config=/eso/bin/apps/customerupdate_media/etc/ipod.cfg"
                else
                    sReturn = sReturn .. "config=/etc/ipod.cfg"
                end
                return sReturn .. ",transport=usb:busno=$(busno):devno=$(devno):normal_mA=1100:suspend_mA=1100:audio=/dev/snd/ipod-$(busno)-$(devno):path=$(USB_PATH),acp=i2c:addr=0x11:path=/dev/i2c8,darates,restore=!shuffle:!repeat,eq=off,sndchk=on,splash=:/etc/166x76.ipod:/etc/166x76.ipod$(logverbose)," .. sMountPath
            else
                return 'echo "[usblauncher.lua] io-usb ipod hid NoOp"'
            end
        end;
        driver"$(ipod_hid_inserted)";
    };
    -- Digital audio for iPod
    class(USB_CLASS_AUDIO, USB_AUDIO_PROTOCOL_CONTROL) {
        ipod_audio_inserted = function(obj)
            local sFlagToCheck = string.format("/tmp/smFlagLaunch_iAP1_%.2u_%.2u", obj.upstream_device_address, obj.upstream_port)
            local bSmFlagWritten = posix.stat(sFlagToCheck) or posix.stat("/tmp/smFlagLaunch_iAP1_force")
            local bNewMediaconnectorAndFlag = bSmFlagWritten and os.execute("ls /tmp/usblauncherFlag_mediaconnector_2530_*")
            if posix.stat("/tmp/usblauncherFlag_mediaconnector_4040") or bNewMediaconnectorAndFlag then
                return "io-audio -o intr_thread_prio=21 -dipod busno=$(busno),devno=$(devno),ign_remove,cap_name=ipod-$(busno)-$(devno),usbpath=$(USB_PATH)"
            else
                return 'echo "[usblauncher.lua] io-usb ipod audio NoOp"'
            end
        end;
        driver"$(ipod_audio_inserted)";
    };

    -- Ignore all other interfaces
    interface(0,127) {
        Ignore;
    };
};

-- D-Link DUB-E100 USB Dongles
device(0x2001, 0x3c05) {
    driver"/etc/scripts/extnet.sh -oname=en,lan=0,busnum=$(busno),devnum=$(devno),phy_88772=0,phy_check,wait=60,speed=100,duplex=1,ign_remove,path=$(USB_PATH) /lib/dll/devnp-asix.so /dev/io-net/en0";
    removal"ifconfig en0 destroy";
};

device(0x2001, 0x1a02) {
    driver"/etc/scripts/extnet.sh -oname=en,lan=0,busnum=$(busno),devnum=$(devno),phy_88772=0,phy_check,wait=60,speed=100,duplex=1,ign_remove,path=$(USB_PATH) /lib/dll/devnp-asix.so /dev/io-net/en0";
    removal"ifconfig en0 destroy";
};

-- SMSC9500
device(0x0424, 0x9500) {
	-- the extnet.sh script does an exec dhcp.client at the bottom, then usblauncher can slay the dhcp.client when the dongle is removed
	driver"/etc/scripts/extnet.sh -olan=0,busnum=$(busno),devnum=$(devno),path=$(USB_PATH) /lib/dll/devn-smsc9500.so /dev/io-net/en0";
	removal"ifconfig en0 destroy";
};

-- Germaneers LAN9514
device(0x2721, 0xec00) {
        -- the extnet.sh script does an exec dhcp.client at the bottom, then usblauncher can slay the dhcp.client when the dongle is removed
        driver"/etc/scripts/extnet.sh -olan=0,busnum=$(busno),devnum=$(devno),path=$(USB_PATH) /lib/dll/devn-smsc9500.so /dev/io-net/en0";
        removal"ifconfig en0 destroy";
};

-- ASIX AX88178
device(0x0b95, 0x1780) {
    driver"/etc/scripts/extnet.sh -oname=en,lan=0,busnum=$(busno),devnum=$(devno),wait=60,ign_remove,path=$(USB_PATH) /lib/dll/devnp-asix.so /dev/io-net/en0";
    removal"ifconfig en0 destroy";
};

-- ASIX AX88179
device(0x0b95, 0x1790) {
    driver"/etc/scripts/extnet.sh -oname=en,lan=0,busnum=$(busno),devnum=$(devno),wait=60,ign_remove,path=$(USB_PATH) /lib/dll/devnp-asix.so /dev/io-net/en0";
    removal"ifconfig en0 destroy";
};

-- Cinterion AH6A (3G)
device(0x1e2d, 0x0055) {
    interface(0) {
        driver"/etc/scripts/ah6a.sh path=$(USB_PATH),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),ign_remove,module=wireless_modules";
        removal"/etc/scripts/ah6a_removed.sh";
    };
    -- Don't try matching any generic rules for the other interfaces
    interface(1,127) {
        Ignore; 
    };
};

-- Cinterion ALS1/ALS6 (4G)
device(0x1e2d, 0x0060) {
    interface(0) {
                driver"/etc/scripts/als6.sh path=$(USB_PATH),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),ign_remove,module=wireless_modules -opath=$(USB_PATH),busnum=$(busno),devnum=$(devno),classid=0xff,subclassid=0xff /lib/dll/devnp-ecmplus.so /dev/serecm0";
                removal"/etc/scripts/als6_removed.sh";
    };
    -- Don't try matching any generic rules for the other interfaces
    interface(1,127) {
        Ignore; 
    };
};

-- Delock USB Serialadapter needed for hb_testmode
device(0x0403, 0x6001) {
    interface(0)
    {
	driver"devc-serusb -b115200 -e -F -S -d name=/dev/usbserialadapter,path=$(USB_PATH),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),ign_remove";
    };
    -- Don't try matching any generic rules for the other interfaces
    interface(1,127) {
	Ignore; 
    };
};

-- JRC DSRC Device
device(0x1145, 0x0008) {
   driver"devc-serusb -vvv -d name=/dev/serusb_dsrc,path=$(USB_PATH),vid=$(vendor_id),did=$(product_id),busno=$(busno),devno=$(devno),ign_remove";
};

-- USB certification test device, will be handled by media connector driver
product(0x1A0A, 0x0101, 0x0202) {
    Ignore;
};

------------------------------------------------------------------------------
custom = function(obj)
       sdcard  = "/fs/sda0"
       mtplog = "/mnt/ota/system/logs/mtp0.log"
       counter = 0
       
       if posix.stat("/etc/mtplogging_enabled") then
           if posix.stat(sdcard) then
               while posix.stat(sdcard .. "/__mtptraces/mtp0_" .. counter .. ".log") do
                   counter = counter + 1
               end
               mtplogfile = "mtp0_" .. counter .. ".log"
               if os.execute("mount -uw " .. sdcard) then
                   print("[usblauncher.lua] SDCARD (" .. sdcard .. ") mounted in read-write mode. This is performance critical")
                   if os.execute("mkdir -p " .. sdcard .. "/__mtptraces && touch " .. sdcard .. "/__mtptraces/" .. mtplogfile) then
                       mtplog = sdcard .. "/__mtptraces/" .. mtplogfile
                   else
                       print("[usblauncher.lua] error creating traces directory on the sdcard (" .. sdcard .. ")")
                   end
               else
                   print("[usblauncher.lua] SDCARD (" .. sdcard .. ") could not be mounted as read-write")
                   os.execute("mount -ur " .. sdcard)
               end
           end

           print("[usblauncher.lua] MTP LOGGING TO " .. mtplog)
           logverbose = ",debug=6 -l $(mtplog)"
       else -- mtplogging is not enabled
           logverbose = ""
       end
           return "io-fs-media -c files=200000 -dpfs,device=$(busno):$(devno):$(iface),usbpath=$(USB_PATH),exitonconnerr,timeouts=45000:10000:10000,ppspath=/ramdisk/pps/mtp$(logverbose)";
end
       
if verbose >= 3 then
    table.dump(new_conf)
    table.dump(new_conf.flags)
    show_config()
end

