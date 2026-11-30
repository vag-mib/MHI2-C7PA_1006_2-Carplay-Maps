#!/bin/sh
if [ -d /net/mmx/ramdisk/as_altscreen_v115_entry_lock ] || [ -d /net/mmx/ramdisk/altscreen-v41-operation.lock ]; then
 echo "AS_REBOOT=BUSY wait for install or uninstall to finish"
 exit 3
fi
sync || exit 74
exec /net/mmx/fs/sda0/esd/scripts/reboot.sh
