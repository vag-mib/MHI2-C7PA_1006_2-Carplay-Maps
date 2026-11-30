#!/bin/sh
# Turn SSH off for good (last step of GUIDE.md). RUN IN CAR ONLY, after reading.
# Removes the inetd "ssh" line and root's authorized_keys, then tells inetd to reload.
# Your current SSH session keeps running; new connections are refused.
# Undo (needs another way in, e.g. M.I.B. custom script): copy /etc/inetd.conf.with-ssh back.
set -u
PATH=/bin:/usr/bin:/sbin:/usr/sbin:/mnt/app/armle/bin:/mnt/app/armle/usr/bin:$PATH
I=/mnt/system/etc/inetd.conf
mount -uw /mnt/system 2>/dev/null; mount -uw /mnt/app 2>/dev/null
if grep -q '^ssh[[:space:]]' $I; then
  cp $I $I.with-ssh && awk '!/^ssh[[:space:]]/' $I.with-ssh > $I.new && mv -f $I.new $I || { echo 'FAILED editing inetd.conf'; exit 1; }
fi
rm -f /mnt/app/root/.ssh/authorized_keys
slay -s SIGHUP inetd
sync
grep -q '^ssh' $I && echo 'ssh line still present: FAILED' || echo 'SSH_OFF=PASS. Check from the laptop: ssh mib  -> "Connection refused". Reboot to be sure.'
