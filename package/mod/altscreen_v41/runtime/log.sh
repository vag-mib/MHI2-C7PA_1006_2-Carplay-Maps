#!/bin/ksh
# Read-only observer. No connection, player, Context or USB commands.
PATH=/proc/boot:/bin:/usr/bin:/usr/sbin:/sbin:/mnt/app/armle/bin:/mnt/app/armle/usr/bin
export PATH
umask 077
marker='ALTSCREEN_CARD_V1:612365fd-54e3-44d2-bb1c-9a7be183777b'
card_rw=0
restore_card() {
    if [ "$card_rw" -eq 1 ]; then
        # If media was removed/replaced, never remount the replacement.
        card_ok "$card" || { card_rw=0; return 65; }
        mount -ur "$card" || return 77
        card_rw=0
    fi
}
trap 'restore_card' 0
trap 'exit 143' 1 2 15
card_ok() {
    [ ! -L "$1" ] && [ ! -L "$1/ALTSCREEN_CARD.ID" ] && [ -f "$1/ALTSCREEN_CARD.ID" ] || return 1
    read identity < "$1/ALTSCREEN_CARD.ID"
    [ "$identity" = "$marker" ] || return 1
    [ ! -L "$1/mod" ] && [ ! -L "$1/mod/altscreen_v41" ] && [ -d "$1/mod/altscreen_v41" ] || return 1
    [ ! -L "$1/mod/altscreen_v41/logs" ] || return 1
}
snapshot() {
    card=
    for slot in /fs/sda0 /fs/sdb0; do
        if card_ok "$slot"; then card=$slot; break; fi
    done
    [ -n "$card" ] || return 65
    checker=/mnt/app/eso/lib/altscreen-v41-g231/as41-check
    [ -x "$checker" ] || checker=$card/mod/altscreen_v41/as41-setup
    "$checker" space "$card" || return 28
    # Boot normally mounts SD read-only. Only the identified AS card is
    # temporarily made writable; ordinary media never reaches mount.
    "$checker" readonly "$card"
    rc=$?
    case "$rc" in 0) mount -uw "$card" || return 3; card_rw=1 ;; 1) ;; *) return "$rc" ;; esac
    write_snapshot "$1"
    rc=$?
    restore_card || rc=$?
    return "$rc"
}
write_snapshot() {
    card_ok "$card" || return 65
    base=$card/mod/altscreen_v41/logs
    [ -d "$base" ] || mkdir "$base" || return 74
    if [ "${auto_card:-}" != "$card" ]; then auto_dest=; auto_card=$card; fi
    if [ -n "${auto_dest:-}" ] && [ ! -e "$auto_dest" ]; then auto_dest=; fi
    if [ "$1" = automatic ] && [ -n "${auto_dest:-}" ]; then
        dest=$auto_dest
        [ ! -L "$dest" ] && [ -d "$dest" ] || return 66
    else
        n=1
        while [ -e "$base/run-$n" ] || [ -L "$base/run-$n" ]; do n=$((n+1)); done
        dest=$base/run-$n
        mkdir "$dest" || return 74
        [ "$1" != automatic ] || auto_dest=$dest
    fi
    [ ! -L "$dest/status.txt" ] && [ ! -L "$dest/display.state" ] || return 66
    echo "V41_LOG mode=$1 pid=$$" > "$dest/status.txt" || return 74
    for file in /tmp/altscreen-v41-*.log /tmp/altscreen111.log /tmp/carplay_cluster.log /tmp/stream-player-carplay.log /tmp/stream-player.log /tmp/mibr-carplay111.* /tmp/mibr-alt111-capture.status /tmp/mibr-alt111-gen2.status /dev/shmem/iap2.log /dev/shmem/as-f115-*.log /dev/shmem/as-f115-hmi-ring-* /dev/shmem/as-f115-rgi-stream30 /dev/shmem/as-f115-producer61-* /ramdisk/altscreen-v41-window-observed.conf /ramdisk/altscreen-v41-player_window /ramdisk/as41-animation.lease /ramdisk/as41-animation.state /ramdisk/as41-animation.once /ramdisk/as41-animation.claim /ramdisk/as41-animation.block /ramdisk/as43-recovery.lease /ramdisk/as43-recovery.used /ramdisk/as43-recovery.block /ramdisk/as43-recovery.connection /ramdisk/as43-recovery.status /ramdisk/as43-safety.first /ramdisk/as43-safety.log /ramdisk/as43-safety.previous /tmp/altscreen-v43-events.first /tmp/altscreen-v43-events.log /tmp/altscreen-v43-events.previous; do
        [ ! -L "$file" ] && [ -f "$file" ] || continue
        card_ok "$card" || return 65
        # Bounded snapshot, including the end of boot/failure/recovery logs.
        [ ! -L "$dest/${file##*/}" ] || return 66
        tail -c 262144 "$file" > "$dest/${file##*/}" || return 74
    done
    [ ! -f /ramdisk/altscreen-v41-display.state ] || cp /ramdisk/altscreen-v41-display.state "$dest/display.state" || return 74
    # Fixed read-only commands run in a separate, bounded helper. Diagnostic
    # errors remain visible but never cancel the normal failure-log collection.
    diag=/mnt/app/eso/lib/altscreen-v41-g231/as41-netdiag
    for name in network.current.txt network.previous.txt network.first.txt network.history.txt network.history.new network.verify.txt; do
        [ ! -L "$dest/$name" ] || return 66
    done
    card_ok "$card" || return 65
    if [ ! -x "$diag" ]; then
        # A refused install still needs useful diagnostics. The marked card's
        # complete runtime must pass the installer hash check before execution.
        candidate=$card/mod/altscreen_v41/runtime/as41-netdiag
        setup=$card/mod/altscreen_v41/as41-setup
        if [ -x "$candidate" ] && [ ! -L "$setup" ] && [ -x "$setup" ] &&
            "$setup" verify "$card/mod/altscreen_v41/runtime" > "$dest/network.verify.txt" 2>&1; then
            diag=$candidate
        fi
    fi
    [ ! -f "$dest/network.current.txt" ] || cp "$dest/network.current.txt" "$dest/network.previous.txt" || return 74
    if [ -x "$diag" ]; then
        "$diag" > "$dest/network.current.txt" 2>&1
        diag_rc=$?
    else
        echo 'NETDIAG_COMPLETE=0 reason=helper_unavailable' > "$dest/network.current.txt" || return 74
        diag_rc=127
    fi
    echo "NETDIAG_EXIT=$diag_rc" >> "$dest/status.txt" || return 74
    [ -f "$dest/network.first.txt" ] || cp "$dest/network.current.txt" "$dest/network.first.txt" || return 74
    if [ -f "$dest/network.history.txt" ]; then
        cat "$dest/network.history.txt" "$dest/network.current.txt" | tail -c 262144 > "$dest/network.history.new" || return 74
    else
        tail -c 262144 "$dest/network.current.txt" > "$dest/network.history.new" || return 74
    fi
    mv "$dest/network.history.new" "$dest/network.history.txt" || return 74
    echo 'COLLECT_COMPLETE=1' >> "$dest/status.txt" || return 74
}
case "${1:-}" in
collect) snapshot manual; exit $? ;;
auto)
    # A RAM directory gives one observer per boot. It never manages core lifetime.
    mkdir /ramdisk/altscreen-v41-autolog.lock 2>/dev/null || exit 0
    auto_dest=
    previous_rc=-1
    while :; do
        snapshot automatic
        rc=$?
        if [ "$rc" -ne "$previous_rc" ]; then echo "V41_AUTOLOG_STATUS code=$rc"; previous_rc=$rc; fi
        sleep 30
    done
    ;;
*) exit 64 ;;
esac
