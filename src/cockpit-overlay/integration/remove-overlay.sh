#!/bin/sh
[ "$#" -eq 0 ] || exit 64
case "$0" in */*) dir=${0%/*} ;; *) dir=. ;; esac
root=$(cd -P "$dir" && pwd -P) || exit 65
case "$root" in /net/mmx/fs/*) root=${root#/net/mmx} ;; esac
if [ -f /mnt/app/eso/hmi/lsd/lsd.sh ]; then
    exec /bin/sh "$root/overlay/install-feature.sh" uninstall "$root"
else
    exec on -f mmx /bin/sh "$root/overlay/install-feature.sh" uninstall "$root"
fi
