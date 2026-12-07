#!/bin/sh
# GPL-3.0-only. Runs on MMX, after the original open-base installation.
set -u
umask 077
PATH=/proc/boot:/bin:/usr/bin:/usr/sbin:/sbin:/mnt/app/armle/bin:/mnt/app/armle/usr/bin
export PATH
[ -z "${LD_PRELOAD:-}" ] || exit 20
unset LD_LIBRARY_PATH
[ "$#" -eq 2 ] || exit 64
action=$1
case "$action" in install|uninstall|status|collect) ;; *) exit 64 ;; esac
source_dir=$2
case "$source_dir" in /fs/sda0|/fs/sdb0|/fs/usb0_0|/fs/usb1_0) ;; *) echo C7PA_OVERLAY_INVALID_MEDIA; exit 65 ;; esac
R=/mnt/app/eso/lib/altscreen-v41-g231
D=/mnt/app/eso/lib/c7pa-overlay-v010
P=/mnt/persist/c7pa-overlay-v010
L=/mnt/app/eso/hmi/lsd/lsd.sh
S=$source_dir/overlay
for p in /mnt/app/eso /mnt/app/eso/lib "$R" "$D" /mnt/persist "$P" "$L" "$S" "$S/payload"; do
    [ ! -L "$p" ] || { echo "C7PA_OVERLAY_SYMLINK $p"; exit 66; }
done
for p in "$D"/* "$P"/*; do [ ! -L "$p" ] || { echo "C7PA_OVERLAY_MANAGED_SYMLINK $p"; exit 66; }; done
[ -d /mnt/app/eso/hmi/lsd ] && [ -d "$R" ] || { echo C7PA_OVERLAY_INSTALL_OPEN_BASE_FIRST; exit 65; }
if [ "$action" = status ] || [ "$action" = collect ]; then
    for f in "$P/installed.txt" "$P/loaded" "$P/disabled" "$P/data.log" /tmp/c7pa_overlay_speed /tmp/c7pa_overlay_fuel /tmp/c7pa_overlay_limit; do
        if [ -f "$f" ] && [ ! -L "$f" ]; then echo "FILE=$f"; cat "$f"; fi
    done
    if [ "$action" = collect ]; then
        mkdir -p "$S/logs" || exit 74
        for f in "$P/installed.txt" "$P/data.log" /tmp/c7pa_overlay_speed /tmp/c7pa_overlay_fuel /tmp/c7pa_overlay_limit /tmp/stream-player-carplay.log; do
            [ ! -f "$f" ] || cp "$f" "$S/logs/${f##*/}" || exit 74
        done
        echo "C7PA_OVERLAY_LOGS=$S/logs"
    fi
    exit 0
fi
HASH=$S/payload/c7pa-filehash
[ -f "$HASH" ] && [ ! -L "$HASH" ] && [ -x "$HASH" ] || exit 66
hash_crc=$(cksum < "$HASH") || exit 74
set -- $hash_crc
[ "${1:-} ${2:-}" = '1916727214 6585' ] || { echo C7PA_OVERLAY_HASH_TOOL_INVALID; exit 66; }
sha() { "$HASH" "$1"; }
good() { [ -f "$1" ] && [ ! -L "$1" ] && [ "$(sha "$1")" = "$2" ]; }
if ! good /ifs/lsd.jxe a5979e98eb765c942f8b2e2beca36c74ad4b4db31a08c1bf64e4b4f1da3d2787; then
    echo C7PA_OVERLAY_WRONG_K1006_JXE; exit 65
fi
[ -f "$S/payload.sha256" ] && [ ! -L "$S/payload.sha256" ] || exit 66
while read digest relative extra; do
    [ -z "${extra:-}" ] || exit 66
    case "$relative" in payload/*|runtime/*|boot-block.txt) ;; *) exit 66 ;; esac
    case "$relative" in *..*) exit 66 ;; esac
    good "$S/$relative" "$digest" || { echo "C7PA_OVERLAY_PAYLOAD_INVALID $relative"; exit 66; }
done < "$S/payload.sha256"
[ ! -e /ramdisk/altscreen-v41-operation.lock ] || { echo C7PA_OVERLAY_CORE_BUSY; exit 75; }
lock=/ramdisk/c7pa-overlay-v010.lock
mkdir "$lock" 2>/dev/null || { echo C7PA_OVERLAY_BUSY; exit 75; }
# QNX on this car has no rmdir. Remove only this exact, self-created empty lock.
rw=0
changed=0
committed=0
stage=$D.transaction
finish() {
    result=$?
    trap - 0
    if [ "$changed" = 1 ] && [ "$committed" = 0 ]; then
        rollback=0
        for pair in "lsd.sh:$L" "as41-check:$R/as41-check" "carplay_cluster.sh:$R/carplay_cluster.sh"; do
            name=${pair%%:*}; target=${pair#*:}
            cp -p "$stage/$name" "$target.c7pa-restore" && mv -f "$target.c7pa-restore" "$target" || rollback=1
        done
        [ "$rollback" = 0 ] || { echo "C7PA_OVERLAY_ROLLBACK_FAILED backups=$stage"; result=79; }
        { echo 'version=0.2.0-test / V1.1'; echo "status=rolled-back-or-recovery-required"; echo "code=$result"; echo "recovery=$stage"; } > "$P/installed.txt" || result=74
    fi
    sync || { [ "$result" -ne 0 ] || result=74; }
    if [ "$rw" = 1 ]; then mount -ur /mnt/app || { [ "$result" -ne 0 ] || result=77; }; fi
    # Never delete a lock through a changed path.
    if [ -d "$lock" ] && [ ! -L "$lock" ]; then rm -r "$lock" || { [ "$result" -ne 0 ] || result=75; }; fi
    echo "C7PA_OVERLAY_RESULT action=$action code=$result"
    exit "$result"
}
trap finish 0
trap 'exit 143' 1 2 15
if [ "$action" = uninstall ]; then
    [ -d "$D" ] || exit 0
    [ ! -L "$P/disabled" ] && [ ! -L /tmp/c7pa-overlay-off ] || exit 66
    : > "$P/disabled" || exit 74
    : > /tmp/c7pa-overlay-off || exit 74
    if ! grep -q '^# C7PA_OVERLAY_V010_BEGIN$' "$L"; then echo C7PA_OVERLAY_ALREADY_REMOVED; exit 0; fi
    [ -f "$D/installed-lsd.sha256" ] && [ ! -L "$D/installed-lsd.sha256" ] || exit 66
    read expected < "$D/installed-lsd.sha256"
    good "$L" "$expected" || { echo C7PA_OVERLAY_LSD_CHANGED_REFUSE_OVERWRITE; exit 66; }
    good "$D/lsd.sh.base" d9d86feffb3f8d7fe814bb57ac3298e6a792b63412359ce1c8a5dd861c0cfb02 || exit 66
    mount -uw /mnt/app || exit 3; rw=1
    cp -p "$D/lsd.sh.base" "$L.c7pa-new" && mv -f "$L.c7pa-new" "$L" || exit 74
    good "$L" d9d86feffb3f8d7fe814bb57ac3298e6a792b63412359ce1c8a5dd861c0cfb02 || exit 66
    echo C7PA_OVERLAY_REMOVED_REBOOT_REQUIRED
    # The optional launcher branch remains checksum-valid and bypasses the disabled overlay.
    exit 0
fi
if grep -q '^# C7PA_OVERLAY_V010_BEGIN$' "$L"; then
    read expected < "$D/installed-lsd.sha256" || exit 66
    good "$L" "$expected" || exit 66
    same=1
    for f in C7PAOverlay.jar libc7pa_overlay.so c7pa-filehash boot.sh; do
        good "$D/$f" "$(sha "$S/payload/$f")" || same=0
    done
    if [ "$same" = 1 ]; then
        "$R/as41-check" verify "$R" || exit 66
        rm -f "$P/disabled" "$P/pending" /tmp/c7pa-overlay-off || exit 74
        echo C7PA_OVERLAY_ALREADY_INSTALLED_REARMED_REBOOT_REQUIRED
        exit 0
    fi
    # Supported upgrade from the exact previously delivered 0.1.0 component.
    good "$D/C7PAOverlay.jar" '17c41fef837304245e667251da7f1be7b5f2ac27f76f51e9c7575612efbbc388' && good "$D/libc7pa_overlay.so" '65162d46f00eb087cd5d2ad01c570413dc2f53170cc8b42c1699d4d427846b8d' &&
        good "$R/as41-check" 'bf166fe0ca19ff950d5c3c6d329ccd283037d681bf87beedfa816a395808c08c' || { echo C7PA_OVERLAY_UNKNOWN_PREVIOUS_VERSION; exit 66; }
    "$R/as41-check" verify "$R" || exit 66
    good "$D/lsd.sh.base" d9d86feffb3f8d7fe814bb57ac3298e6a792b63412359ce1c8a5dd861c0cfb02 || exit 66
    mount -uw /mnt/app || exit 3; rw=1
    : > "$P/disabled" && : > /tmp/c7pa-overlay-off || exit 74
    cp -p "$D/lsd.sh.base" "$L.c7pa-new" && mv -f "$L.c7pa-new" "$L" || exit 74
    echo C7PA_OVERLAY_PREVIOUS_STARTUP_RESTORED_FOR_UPGRADE
fi
good "$L" d9d86feffb3f8d7fe814bb57ac3298e6a792b63412359ce1c8a5dd861c0cfb02 || { echo C7PA_OVERLAY_EXPECTED_OPEN_BASE_LSD; exit 66; }
check_hash=$(sha "$R/as41-check") || exit 66
case "$check_hash" in 4407507accff759868aafe8eeb9e03688acdaf7ef6aabbb6b2ef5c20ca84bf2c|fe6222182a5ecc1a444c0f76e984b299e9d9b33a32e6b4e6a01b954cb25c39e3|bf166fe0ca19ff950d5c3c6d329ccd283037d681bf87beedfa816a395808c08c) ;; *) echo C7PA_OVERLAY_UNKNOWN_CHECKER; exit 66 ;; esac
"$R/as41-check" verify "$R" || { echo C7PA_OVERLAY_BASE_RUNTIME_INVALID; exit 66; }
for p in "$D" "$P" "$stage"; do [ ! -L "$p" ] || exit 66; done
mount -uw /mnt/app || exit 3; rw=1
mkdir -p "$D" "$P" || exit 74
# Leave a failed transaction for inspection; do not overwrite its recovery copies.
if [ -e "$stage" ]; then
    [ -f "$stage/complete" ] && [ ! -L "$stage/complete" ] || { echo "C7PA_OVERLAY_PREVIOUS_TRANSACTION $stage"; exit 75; }
    for f in lsd.sh as41-check carplay_cluster.sh complete; do [ ! -L "$stage/$f" ] || exit 66; rm -f "$stage/$f" || exit 74; done
else mkdir "$stage" || exit 74; fi
for pair in "lsd.sh:$L" "as41-check:$R/as41-check" "carplay_cluster.sh:$R/carplay_cluster.sh"; do
    name=${pair%%:*}; target=${pair#*:}
    [ ! -L "$target" ] && [ ! -L "$target.c7pa-new" ] && [ ! -L "$target.c7pa-restore" ] || exit 66
    cp -p "$target" "$stage/$name" || exit 74
    good "$stage/$name" "$(sha "$target")" || exit 66
done
cp -p "$L" "$D/lsd.sh.base" || exit 74
for f in C7PAOverlay.jar libc7pa_overlay.so c7pa-filehash boot.sh; do
    [ ! -L "$D/$f" ] && [ ! -L "$D/$f.new" ] || exit 66
    cp "$S/payload/$f" "$D/$f.new" && chmod 755 "$D/$f.new" && mv -f "$D/$f.new" "$D/$f" || exit 74
done
for f in data.conf display.conf; do
    [ ! -L "$P/$f" ] || exit 66
    [ -f "$P/$f" ] || cp "$S/payload/$f" "$P/$f" || exit 74
done
tmp=$L.c7pa-new
count=0
: > "$tmp" || exit 74
while IFS= read -r line || [ -n "$line" ]; do
    if [ "$line" = 'BOOTCLASSPATH="$BOOTCLASSPATH:$LSD_DIR/lsd.jxe"' ]; then
        count=$((count+1)); cat "$S/boot-block.txt" >> "$tmp" || exit 74
    fi
    echo "$line" >> "$tmp" || exit 74
done < "$L"
[ "$count" = 1 ] || { echo C7PA_OVERLAY_UNKNOWN_BOOT_LAYOUT; exit 66; }
chmod 755 "$tmp" || exit 74
expected=$(sha "$tmp") || exit 66
echo "$expected" > "$D/installed-lsd.sha256" || exit 74
changed=1
for f in carplay_cluster.sh as41-check; do
    cp "$S/runtime/$f" "$R/$f.c7pa-new" && chmod 755 "$R/$f.c7pa-new" && mv -f "$R/$f.c7pa-new" "$R/$f" || exit 74
done
mv -f "$tmp" "$L" || exit 74
good "$L" "$expected" || exit 66
"$R/as41-check" verify "$R" || exit 66
rm -f "$P/pending" "$P/disabled" /tmp/c7pa-overlay-off || exit 74
{ echo 'version=0.2.0-test / V1.1'; echo 'base=GitHub-d332ee956d4e9d4f6b54ee6e7d9428d26fe2c01e'; echo 'fuel=ESTIMATED'; echo "lsd_sha256=$expected"; } > "$P/installed.txt" || exit 74
sync || exit 74
: > "$stage/complete" || exit 74
committed=1
echo C7PA_OVERLAY_INSTALL_OK_REBOOT_REQUIRED
exit 0
