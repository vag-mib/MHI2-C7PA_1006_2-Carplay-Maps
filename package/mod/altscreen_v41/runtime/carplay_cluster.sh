#!/bin/ksh
# CarPlay map on the cluster: runs stream-player while CarPlay sends its
# cluster video, and stops it when CarPlay stops.
#
#   carplay_cluster.sh <dio_manager pid>
#
# Started by libcarplay_cluster.so when dio_manager (CarPlay) starts; ends
# when that dio_manager does. harman-f's libaltscreen111.so, in the same
# process, receives CarPlay's cluster stream and serves it as H.264 on
# 127.0.0.1:19820, at the cluster map window's size (set by the installer).
# While it does, it writes "streaming" to its state file.
# The player draws that stream on the cluster exactly as it draws Android
# Auto's, and on SIGTERM gives the cluster back to the stock map.
# expr is in /mnt/app/armle/usr/bin on this unit (Golf R log: "expr: cannot execute").
PATH=/proc/boot:/bin:/usr/bin:/usr/sbin:/sbin:/eso/bin:/mnt/app/eso/bin:/mnt/app/navigation:/mnt/app/armle/bin:/mnt/app/armle/usr/bin
export PATH

OWNER=${1:-}
PLAYER=/mnt/app/eso/lib/altscreen-v41-g231/stream-player
SOURCE=tcp://127.0.0.1:19820
STATE=/tmp/mibr-carplay111.state
PIDFILE=/tmp/carplay_cluster.pid
PLAYER_LOG=/tmp/stream-player-carplay.log
PLAYER_PID=
PLAYER_START=0

log() { echo "carplay_cluster $*"; }

[ -n "$OWNER" ] || { log "no dio_manager pid given"; exit 2; }
[ -x "$PLAYER" ] || { log "no player at $PLAYER"; exit 3; }

# One supervisor at a time: a dio_manager restart starts a new one.
if [ -r "$PIDFILE" ]; then
    OLD=`cat "$PIDFILE" 2>/dev/null`
    if [ -n "$OLD" ] && [ "$OLD" != $$ ] && kill -0 "$OLD" 2>/dev/null; then
        kill "$OLD" 2>/dev/null
        sleep 1
    fi
fi
echo $$ > "$PIDFILE"

player_running() { [ -n "$PLAYER_PID" ] && kill -0 "$PLAYER_PID" 2>/dev/null; }

stop_player() {
    if ! player_running; then
        [ -z "$PLAYER_PID" ] || wait "$PLAYER_PID" 2>/dev/null
        PLAYER_PID=; return
    fi
    log "stopping player $PLAYER_PID ($1)"
    kill -TERM "$PLAYER_PID" 2>/dev/null
    n=0
    # It restores the stock map before it exits; allow it the time.
    while player_running && [ $n -lt 8 ]; do sleep 1; n=`expr $n + 1`; done
    player_running && kill -9 "$PLAYER_PID" 2>/dev/null
    wait "$PLAYER_PID" 2>/dev/null
    PLAYER_PID=
}

cleanup() {
    stop_player "supervisor exit"
    [ "`cat $PIDFILE 2>/dev/null`" = $$ ] && rm -f "$PIDFILE"
}
trap cleanup 0
trap 'exit 0' 1 2 15

log "started for dio_manager $OWNER animation=DISABLED direct_live_video=1"
FAILS=0
while kill -0 "$OWNER" 2>/dev/null; do
    # V4.1 uninstall uses the reference owner's existing cleanup path.
    [ ! -e /ramdisk/altscreen-v41-stop ] || { log "uninstall stop requested"; break; }
    CUR=`cat "$STATE" 2>/dev/null`
    if [ "$CUR" = streaming ]; then
        if ! player_running; then
            if [ -n "$PLAYER_PID" ]; then
                # It ended on its own while CarPlay still streams. Only a
                # player that dies within 30 s counts towards giving up: one
                # that ran for minutes before the hook reset its stream is
                # not failing, and counting those made the cluster stay on
                # the car's map after the fifth reset of a drive (#10, #43).
                wait "$PLAYER_PID" 2>/dev/null
                PLAYER_PID=
                if [ `expr ${SECONDS%%.*} - $PLAYER_START` -ge 30 ]; then
                    FAILS=0
                fi
                FAILS=`expr $FAILS + 1`
                [ $FAILS -ge 5 ] && { log "player failed $FAILS times; giving up until CarPlay restarts"; break; }
                sleep 2
            fi
            # Retain the bounded R2 recovery terminal gate, independent of animation.
            if [ -e /ramdisk/as43-recovery.block ]; then sleep 1; continue; fi
            log "CarPlay cluster stream is up; starting player"
            echo "==== stream-player for CarPlay ====" >> "$PLAYER_LOG"
            C7PA_D=/mnt/app/eso/lib/c7pa-overlay-v010
            C7PA_P=/mnt/persist/c7pa-overlay-v010
            C7PA_LOAD=0
            if [ -x "$C7PA_D/c7pa-filehash" ] && [ ! -f "$C7PA_P/disabled" ] && [ ! -f /tmp/c7pa-overlay-off ]; then
                C7PA_CRC=$(set -- $(cksum < "$C7PA_D/c7pa-filehash"); echo "${1:-} ${2:-}")
                if [ "$C7PA_CRC" = '1916727214 6585' ] && [ "$("$C7PA_D/c7pa-filehash" "$C7PA_D/libc7pa_overlay.so")" = '828bd9064d21b3674297b1520a25a5db6b05b534280fb77d383a62119cfeb5b7' ]; then C7PA_LOAD=1; fi
            fi
            if [ "$C7PA_LOAD" = 1 ]; then
                LD_PRELOAD="$C7PA_D/libc7pa_overlay.so${LD_PRELOAD:+:$LD_PRELOAD}" "$PLAYER" --no-ack "$SOURCE" >> "$PLAYER_LOG" 2>&1 &
            else
                "$PLAYER" --no-ack "$SOURCE" >> "$PLAYER_LOG" 2>&1 &
            fi
            PLAYER_PID=$!
            PLAYER_START=${SECONDS%%.*}
        fi
    else
        [ -n "$PLAYER_PID" ] && stop_player "stream state ${CUR:-none}"
        FAILS=0
    fi
    sleep 1
done
log "dio_manager $OWNER is gone"
