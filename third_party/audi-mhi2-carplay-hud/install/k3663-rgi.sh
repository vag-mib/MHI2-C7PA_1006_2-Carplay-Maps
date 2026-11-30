#!/bin/sh
# K3663 CarPlay -> factory HUD (RGI) installer for MHI2_ER_AU57x_K3663 / MU1425.
# RUN IN CAR ONLY, after reading. Parked, engine running (stable voltage).
#
# usage: sh k3663-rgi.sh install|rollback|status [payload_dir]
#   payload_dir (default: this script's folder) holds:
#     libk3663-rgi.so  k3663-rgi.jar  mm-ipod-rgi.sh  [rgi-table.txt]
#
# Touches exactly eight paths (rgi-table.txt optional). Originals (or "absent" markers) go to $BK once,
# and are never overwritten. Any failure during install restores them.
# Runs from M.I.B. "Run custom script" (via custom.sh) or over SSH.
set -u
PATH=/bin:/usr/bin:/sbin:/usr/sbin:/mnt/app/armle/bin:/mnt/app/armle/usr/bin:/mnt/app/armle/sbin:$PATH
APP=${RGI_APP:-/mnt/app}
SYS=${RGI_SYS:-/mnt/system}
PAY=${2:-${0%/*}}
BK=$APP/root/k3663-rgi-backup
TX=0

say(){ echo "[k3663-rgi] $*"; }
fail(){ say "ERROR $*"; exit 1; }

NAMES='so launcher jar bundles lsd lua iap2 table'
pathof(){ case $1 in
  so)       echo "$APP/root/hooks/libk3663-rgi.so";;
  launcher) echo "$APP/root/hooks/mm-ipod-rgi.sh";;
  jar)      echo "$APP/eso/hmi/lsd/jars/k3663-rgi.jar";;
  bundles)  echo "$APP/eso/hmi/lsd/bundles_rgi.properties";;
  lsd)      echo "$APP/eso/hmi/lsd/lsd.sh";;
  lua)      echo "$SYS/etc/usblauncher_otg.lua";;
  iap2)     echo "$SYS/etc/mm/iap2.cfg";;
  table)    echo "$APP/root/hooks/rgi-table.txt";;
esac; }

# Octal mode of a file from ls -l (no stat on QNX). Refuses setuid/sticky.
modeof(){ ls -l "$1" | awk 'NR==1{p=substr($1,2,9); m=""; for(i=0;i<3;i++){v=0
  if(substr(p,1+3*i,1)=="r")v+=4; if(substr(p,2+3*i,1)=="w")v+=2; x=substr(p,3+3*i,1)
  if(x=="x")v+=1; else if(x!="-")exit 7; m=m v}; print m}'; }

rw(){ t="$1/.k3663-rgi-rw.$$"; ( : > "$t" ) 2>/dev/null && { rm -f "$t"; return 0; }
  mount -uw "$1" >/dev/null 2>&1; ( : > "$t" ) 2>/dev/null && { rm -f "$t"; return 0; }; return 1; }

# copy to temp, chmod, rename: the target is never half-written
put(){ tmp="$2.k3663.$$"; cp "$1" "$tmp" && chmod "$3" "$tmp" && mv -f "$tmp" "$2" || { rm -f "$tmp"; return 1; }; }

backup(){ [ ! -e "$BK" ] || fail "backup $BK exists: run rollback first"
  mkdir -p "$BK" || return 1
  for n in $NAMES; do f=`pathof $n`
    if [ -f "$f" ]; then m=`modeof "$f"` && [ -n "$m" ] || return 1
      cp "$f" "$BK/$n" && echo "$m" > "$BK/$n.mode" || return 1
    else : > "$BK/$n.absent" || return 1; fi
  done; : > "$BK/complete"; sync; }

restore(){ [ -f "$BK/complete" ] || { say "no complete backup in $BK"; return 1; }
  for n in $NAMES; do f=`pathof $n`
    if [ -f "$BK/$n.absent" ]; then rm -f "$f" || return 1
    else put "$BK/$n" "$f" ""`cat "$BK/$n.mode"`"" || return 1; fi
  done; sync; }

onexit(){ rc=$?; trap - 0
  if [ $TX -eq 1 ]; then say 'INSTALL FAILED: restoring originals'
    if restore; then say 'AUTO_ROLLBACK=PASS (backup kept in place)'; else say 'AUTO_ROLLBACK=FAIL: do NOT reboot, run rollback over SSH'; fi
  fi; exit $rc; }

install(){
  for f in libk3663-rgi.so k3663-rgi.jar mm-ipod-rgi.sh; do [ -s "$PAY/$f" ] || fail "payload missing $PAY/$f"; done
  L=`pathof lsd`; U=`pathof lua`; I=`pathof iap2`; B="$APP/eso/hmi/lsd/bundles.properties"
  for f in "$L" "$U" "$I" "$B" "$APP/armle/usr/sbin/mm-ipod" "$APP/armle/lib/dll/ipod-drvr-iap2.so"; do [ -f "$f" ] || fail "stock file missing $f"; done
  grep -q k3663-rgi "$L" && fail 'lsd.sh already patched'
  grep -q mm-ipod-rgi "$U" && fail 'usblauncher_otg.lua already patched'
  T=${RGI_TMP:-/fs/tmpfs}/k3663-rgi.$$; mkdir -p $T || fail tmp   # /tmp is /dev/shmem: no directories
  # lsd.sh: add our jar + bundle list right before the j9 start line, guarded so a
  # missing jar or a k3663-rgi.disable file gives the stock HMI.
  awk '/^on -p 12 \/ifs\/jre\/bin\/j9 /{n++
    print "# k3663-rgi begin"
    print "if [ -f /eso/hmi/lsd/jars/k3663-rgi.jar ] && [ -f /eso/hmi/lsd/bundles_rgi.properties ] && [ ! -f /eso/hmi/lsd/k3663-rgi.disable ]; then"
    print "  BOOTCLASSPATH=\"$BOOTCLASSPATH:/eso/hmi/lsd/jars/k3663-rgi.jar\""
    print "  VMOPTIONS=\"$VMOPTIONS -Dlsd.bundles=/eso/hmi/lsd/bundles_rgi.properties\""
    print "fi"
    print "# k3663-rgi end"}
    {print} END{if(n!=1)exit 7}' "$L" > $T/lsd || fail 'lsd.sh layout not as expected'
  # bundle list = stock list + our activator in Autostart
  awk '/^Bundle.Startup.Autostart[ \t]*=/{n++; $0=$0 ",K3663RGI"} {print}
    END{print "K3663RGI=org.mib2high.carplay.rgi.Activator"; if(n!=1)exit 7}' "$B" > $T/bundles || fail 'bundles.properties layout not as expected'
  # usblauncher: run mm-ipod through our launcher (same arguments)
  awk '/return "mm-ipod -d iap2,/{n++; sub(/return "mm-ipod /, "return \"sh /mnt/app/root/hooks/mm-ipod-rgi.sh ")} {print}
    END{if(n!=1)exit 7}' "$U" > $T/lua || fail 'usblauncher_otg.lua layout not as expected'
  # iap2.cfg: declare the route-guidance messages (MMI sends 5200/5203, receives 5201/5202/5204),
  # same [ident] section as upstream docs/installation.md. Already present -> left as is.
  if grep -q 'recvmsgs=0x5201' "$I"; then cp "$I" $T/iap2 || fail iap2
  elif grep -q '^\[ident\]' "$I"; then fail 'iap2.cfg already has a different [ident] section'
  else { cat "$I"; echo; echo '[ident]'; echo 'recvmsgs=0x5201,0x5202,0x5204'; echo 'sendmsgs=0x5200,0x5203'; } > $T/iap2 || fail iap2; fi
  rw "$APP" || fail "$APP not writable"; rw "$SYS" || fail "$SYS not writable"
  mkdir -p "$APP/root/hooks" || fail mkdir
  backup || fail 'backup failed'
  cp "$0" "$BK/k3663-rgi.sh"   # rollback works after reboot: sh $BK/k3663-rgi.sh rollback
  TX=1
  put "$PAY/libk3663-rgi.so" "`pathof so`" 755 || fail so
  put "$PAY/mm-ipod-rgi.sh" "`pathof launcher`" 755 || fail launcher
  put "$PAY/k3663-rgi.jar" "`pathof jar`" 644 || fail jar
  if [ -s "$PAY/rgi-table.txt" ]; then put "$PAY/rgi-table.txt" "`pathof table`" 644 || fail table; fi
  put $T/bundles "`pathof bundles`" 644 || fail bundles
  put $T/lsd "$L" "`cat $BK/lsd.mode`" || fail lsd
  put $T/lua "$U" "`cat $BK/lua.mode`" || fail lua
  put $T/iap2 "$I" "`cat $BK/iap2.mode`" || fail iap2
  sync; TX=0; rm -rf $T
  say 'INSTALL=PASS'
  echo 'DONE - PLEASE RESTART'
}

status(){ for n in $NAMES; do f=`pathof $n`; [ -f "$f" ] && say "present $f" || say "absent  $f"; done
  grep -n k3663-rgi "`pathof lsd`"; grep -n mm-ipod-rgi "`pathof lua`"
  [ -f "$BK/complete" ] && say "backup ok: $BK" || say 'no backup'
  ls -l /dev/shmem/k2161-rgi-rx.log /dev/shmem/iap2.log 2>/dev/null; true; }

trap onexit 0
case ${1:-} in
  install) install;;
  rollback) rw "$APP" && rw "$SYS" || fail 'not writable'
            restore || fail 'restore failed: do NOT reboot'
            mv "$BK" "$BK.done.$$" && sync && say 'ROLLBACK=PASS. Reboot the MMI.';;
  status) status;;
  *) echo "usage: sh $0 install|rollback|status [payload_dir]"; exit 2;;
esac
