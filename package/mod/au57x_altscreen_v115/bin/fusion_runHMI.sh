#!/bin/sh
# 
# runHMI.sh [CONFIGSET_PATH]
#

if [ ! $IPL_CONFIG_MYPROCNAME ]; then
	IPL_CONFIG_MYPROCNAME="hmi"
fi

IPL_BASE_DIR="/mnt/app/eso"
cd "$IPL_BASE_DIR"
IPL_BASE_DIR="`pwd`"

"$IPL_BASE_DIR/bin/slogprint" "Running runHMI.sh"

HMI_LSD_SCRIPT=$IPL_BASE_DIR/hmi/lsd/lsd.sh

if [ "x$1" = "x-h" ]; then
  echo "Usage: $0 [CONFIGSET_PATH]"
  echo "Or:    $0 -redirect [REMOTEHMI_IP]"
  exit 1
elif [ "x$1" == "x-redirect" ]; then
	echo "redirecting to remote HMI on $2"
	$IPL_BASE_DIR/bin/redirect.sh $2
	exit 1
elif [ "x$1" != "x" ]; then
	export IPL_CONFIG_DIR="$1"
elif [ ! $IPL_CONFIG_DIR ]; then
	export IPL_CONFIG_DIR="$IPL_BASE_DIR/config/production"
fi

VMOPTIONS="-Dipl.config.dir=$IPL_CONFIG_DIR -Dipl.config.myProcName=$IPL_CONFIG_MYPROCNAME"

if [ "x$IPL_CONFIG_DIR_FRAMEWORK" != "x" ]; then
	VMOPTIONS="$VMOPTIONS -Dipl.config.dir.framework=$IPL_CONFIG_DIR_FRAMEWORK"
	echo  superseded framework config with $IPL_CONFIG_DIR_FRAMEWORK
fi

if [ "x$IPL_CONFIG_DIR_TRACING" != "x" ]; then
	VMOPTIONS="$VMOPTIONS -Dipl.config.dir.tracing=$IPL_CONFIG_DIR_TRACING"
	echo  superseded tracing config with $IPL_CONFIG_DIR_TRACING
fi

if [ "x$IPL_CONFIG_DIR_DSIADAPTER" != "x" ]; then
	VMOPTIONS="$VMOPTIONS -Dipl.config.dir.dsiadapter=$IPL_CONFIG_DIR_DSIADAPTER"
	echo  superseded dsi adapter config with $IPL_CONFIG_DIR_DSIADAPTER
fi

VMOPTIONS="$VMOPTIONS -Dlsd.bundles=/ramdisk/as_fusion_v115/fusion_bundles.properties -Das.fusion.enabled=v115 -Dau57x.observer.enabled=true -Dau57x.distance.profile=700_300 -Dau57x.multitrip.enabled=true -Dau57x.longtrip.enabled=true -Dau57x.extended58.enabled=true -Dau57x.glyph59.enabled=true -Dau57x.glyph68.enabled=true -Dau57x.handoff60.enabled=true -Dau57x.display.policy=hybrid62 -Dau57x.reentry76.enabled=true -Dau57x.clear77.enabled=true -Daltscreen.phone.star=true"

. $HMI_LSD_SCRIPT

