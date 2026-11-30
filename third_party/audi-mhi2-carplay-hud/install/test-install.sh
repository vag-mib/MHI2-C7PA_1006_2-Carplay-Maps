#!/bin/sh
# Off-car test of k3663-rgi.sh against stock files from the dump (fake /mnt/app, /mnt/system).
# usage: sh test-install.sh <dump>/fs     (runs under ksh if present, like QNX)
set -e
FS=$1; H=$(cd "$(dirname "$0")" && pwd); T=$(mktemp -d); SH=$(command -v ksh || echo sh)
mk(){ rm -rf $T/app $T/sys $T/pay; mkdir -p $T/app/eso/hmi/lsd/jars $T/app/root $T/app/armle/usr/sbin $T/app/armle/lib/dll $T/sys/etc/mm $T/pay
  cp $FS/etc/mm/iap2.cfg $T/sys/etc/mm/
  cp $FS/mnt/app/eso/hmi/lsd/lsd.sh $FS/mnt/app/eso/hmi/lsd/bundles.properties $T/app/eso/hmi/lsd/
  cp $FS/etc/usblauncher_otg.lua $T/sys/etc/; : > $T/app/armle/usr/sbin/mm-ipod; : > $T/app/armle/lib/dll/ipod-drvr-iap2.so
  echo so > $T/pay/libk3663-rgi.so; echo jar > $T/pay/k3663-rgi.jar; echo "12 1 2 3" > $T/pay/rgi-table.txt; cp "$H/mm-ipod-rgi.sh" $T/pay/; }
snap(){ (cd $T && find app sys -type f | sort | xargs cksum); }
run(){ RGI_TMP=$T RGI_APP=$T/app RGI_SYS=$T/sys $SH "$H/k3663-rgi.sh" "$@" $T/pay; }
mk; before=$(snap)
run install; run status
grep -q 'k3663-rgi.jar' $T/app/eso/hmi/lsd/lsd.sh; grep -q 'K3663RGI' $T/app/eso/hmi/lsd/bundles_rgi.properties
grep -q 'return "sh /mnt/app/root/hooks/mm-ipod-rgi.sh -d iap2' $T/sys/etc/usblauncher_otg.lua
$SH -n $T/app/eso/hmi/lsd/lsd.sh
tail -3 $T/sys/etc/mm/iap2.cfg | tr '\n' ' ' | grep -q '^\[ident\] recvmsgs=0x5201,0x5202,0x5204 sendmsgs=0x5200,0x5203 $' && echo 'PASS iap2.cfg [ident] section added'
if run install; then echo 'FAIL: second install allowed'; exit 1; fi
run rollback; after=$(snap | grep -v k3663-rgi-backup.done)
[ "$before" = "$after" ] && echo 'PASS install/rollback restores byte-identical stock files'
# failure mid-install must auto-restore: make the lua target unwritable via a missing dir
mk; before=$(snap); rm -f $T/pay/k3663-rgi.jar; if run install; then echo FAIL; exit 1; fi
[ "$before" = "$(snap)" ] && echo 'PASS missing payload refused, nothing changed'
mk; before=$(snap); chmod 555 $T/app/eso/hmi/lsd/jars; if run install; then echo FAIL; exit 1; fi; chmod 755 $T/app/eso/hmi/lsd/jars
[ "$before" = "$(snap | grep -v k3663-rgi-backup)" ] && echo 'PASS failure mid-install auto-restored stock files'
rm -rf $T
