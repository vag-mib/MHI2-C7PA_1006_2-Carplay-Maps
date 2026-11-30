#!/bin/sh
# One command, from your Mac/Linux, with SSH to the MMI already working (see SETUP-SSH.md).
# Build first (README "Build"), then this copies the build output to the head unit and runs the
# on-unit installer. Prints "DONE - PLEASE RESTART".
#
#   sh install.sh              # install
#   sh install.sh rollback     # undo (then restart the MMI)
#
# SSH host alias defaults to "mib"; override with:  MIB=myhost sh install.sh
set -u
H=$(cd "$(dirname "$0")" && pwd)
MIB=${MIB:-mib}
S="ssh -o ConnectTimeout=8 $MIB"
RGI=/fs/tmpfs/rgi

$S true 2>/dev/null || { echo "CANNOT REACH THE MMI over 'ssh $MIB'. Join the car Wi-Fi and check SETUP-SSH.md."; exit 1; }

if [ "${1:-}" = rollback ]; then
  $S 'sh /mnt/app/root/k3663-rgi-backup/k3663-rgi.sh rollback' || { echo "rollback failed - do NOT restart; see GUIDE.md section 8"; exit 1; }
  echo "DONE - PLEASE RESTART"; exit 0
fi

SO="$H/native-build/out/libk3663-rgi.so"; JAR="$H/java-k3663/out/k3663-rgi.jar"; INST="$H/install"
for f in "$SO" "$JAR" "$INST/mm-ipod-rgi.sh" "$INST/k3663-rgi.sh"; do
  [ -f "$f" ] || { echo "missing $f (build first, see README)"; exit 1; }
done

$S "mkdir -p $RGI" || { echo "could not create $RGI on the MMI"; exit 1; }
scp -O "$SO" "$JAR" "$INST/mm-ipod-rgi.sh" "$INST/k3663-rgi.sh" "$MIB:$RGI/" \
  || { echo "copy to the MMI failed"; exit 1; }
# optional arrow override table, if you captured one (see GUIDE.md 7b)
[ -f "$H/rgi-table.txt" ] && scp -O "$H/rgi-table.txt" "$MIB:$RGI/" 2>/dev/null

$S "sh $RGI/k3663-rgi.sh install $RGI"   # prints INSTALL=PASS then DONE - PLEASE RESTART, or an ERROR (nothing changed)
