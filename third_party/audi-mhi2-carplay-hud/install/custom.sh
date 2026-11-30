#!/bin/sh
# M.I.B. "Run custom script" entry (SD card: /mod/custom.sh). RUN IN CAR ONLY.
# Put ROLLBACK (an empty file) next to this script to uninstall instead.
SD=${0%/*}
LOG=$SD/k3663-rgi-`date +%Y%m%d-%H%M%S 2>/dev/null || echo $$`.log
if [ -f "$SD/ROLLBACK" ]; then M=rollback; else M=install; fi
sh "$SD/k3663-rgi/k3663-rgi.sh" $M "$SD/k3663-rgi" 2>&1 | tee "$LOG"
sh "$SD/k3663-rgi/k3663-rgi.sh" status "$SD/k3663-rgi" 2>&1 | tee -a "$LOG"
