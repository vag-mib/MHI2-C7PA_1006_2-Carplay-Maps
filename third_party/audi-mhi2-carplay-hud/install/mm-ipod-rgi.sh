#!/bin/sh
# Launched by usblauncher_otg.lua instead of mm-ipod (same arguments).
# Preloads the RGI library into mm-ipod only. Falls back to stock mm-ipod if the
# library is missing, /mnt/app/root/hooks/DISABLE exists, or the iAP2 driver is not
# the K3663/MU1425 build the offsets were taken from (size 739925, sha256 af8d2ab3...a7).
# ponytail: size check only (no sha tool on the unit); the .so itself re-validates the
# driver's tables and symbols before patching anything.
LIB=/mnt/app/root/hooks/libk3663-rgi.so
DRV=/mnt/app/armle/lib/dll/ipod-drvr-iap2.so
if [ -f "$LIB" ] && [ ! -f /mnt/app/root/hooks/DISABLE ] && [ "`wc -c < $DRV`" -eq 739925 ]; then
  LD_PRELOAD=$LIB; export LD_PRELOAD
fi
exec /mnt/app/armle/usr/sbin/mm-ipod "$@"
