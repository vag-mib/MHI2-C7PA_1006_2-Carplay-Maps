#!/bin/ksh
set -u
PATH=/proc/boot:/bin:/usr/bin:/usr/sbin:/sbin:/mnt/app/armle/bin:/mnt/app/armle/usr/bin
export PATH
umask 077
base=/fs/sda0/mod/altscreen_v41
setup=$base/as41-setup
runtime=/mnt/app/eso/lib/altscreen-v41-g231
state=/mnt/system/etc/boot/altscreen-v41-g231
action=${1:-}
[ "$#" -eq 1 ] || exit 64
case "$action" in install|restore|collect|layout-full|layout-safe|map|ui-clean|ui-eta|ui-map-eta|ui-default|ui-no-eta|ui-left|ui-right|ui-right-clean|mode-map|mode-top|mode-top-narrow|mode-eta|mode-full|mode-right) ;; *) exit 64 ;; esac
[ "${RUN_MODE:-}" = normal ] && [ -z "${LD_PRELOAD:-}" ] || exit 20
unset LD_PRELOAD LD_LIBRARY_PATH
[ ! -L /fs/sda0/ALTSCREEN_CARD.ID ] && [ -f /fs/sda0/ALTSCREEN_CARD.ID ] || exit 65
read identity < /fs/sda0/ALTSCREEN_CARD.ID
[ "$identity" = 'ALTSCREEN_CARD_V1:612365fd-54e3-44d2-bb1c-9a7be183777b' ] || exit 65
[ ! -L /fs/sda0/mod ] && [ ! -L "$base" ] && [ ! -L "$setup" ] && [ -x "$setup" ] || exit 66
"$setup" verify-entry "$base/entry.sh" || exit $?
case "$action" in
layout-full|layout-safe|map|ui-clean|ui-eta|ui-map-eta|ui-default|ui-no-eta|ui-left|ui-right|ui-right-clean|mode-map|mode-top|mode-top-narrow|mode-eta|mode-full|mode-right)
    "$setup" verify "$runtime" || exit $?
    case "$action" in layout-full) mode=full ;; layout-safe) mode=safe ;; map) mode=map ;; ui-clean) mode=clean ;; ui-eta) mode=eta ;; ui-map-eta) mode=map-eta ;; ui-default) mode=default ;; ui-no-eta) mode=no-eta ;; ui-left) mode=left ;; ui-right) mode=right ;; ui-right-clean) mode=right-clean ;; mode-map|mode-top|mode-top-narrow|mode-eta|mode-full|mode-right) mode=$action ;; esac
    "$runtime/as41-layout" "$mode"
    exit $?
    ;;
esac
if [ "$action" = collect ]; then
    /bin/ksh "$base/runtime/log.sh" collect
    exit $?
fi
lock=/ramdisk/altscreen-v41-operation.lock
mkdir "$lock" 2>/dev/null || { echo V41_OPERATION_BUSY; exit 3; }
app_rw=0
system_rw=0
finish() {
    primary=$?
    result=$primary
    cleanup=0
    trap - 0
    sync || cleanup=74
    if [ "$system_rw" -eq 1 ]; then mount -ur /mnt/system || cleanup=77; fi
    if [ "$app_rw" -eq 1 ]; then mount -ur /mnt/app || cleanup=77; fi
    "$setup" unlock
    unlock=$?
    if [ "$unlock" -ne 0 ]; then
        echo "V41_CLEANUP_FAILURE step=unlock code=$unlock"
        [ "$cleanup" -ne 0 ] || cleanup=75
    fi
    # Preserve the actual refusal/transaction error and report cleanup separately.
    if [ "$result" -eq 0 ]; then result=$cleanup; fi
    echo "V41_TRANSACTION action=$action primary_code=$primary cleanup_code=$cleanup code=$result"
    exit "$result"
}
trap finish 0
trap 'exit 143' 1 2 15
# An interrupted current PF restore must not be mistaken for an old-generation
# clean core state. Retained, fully restored backups alone do not block legacy.
pf_pending=0
if [ "$action" = restore ]; then
    "$setup" pf-pending
    rc=$?
    case "$rc" in 0) pf_pending=1 ;; 1) ;; *) exit "$rc" ;; esac
fi
previous=$base/as41-restore-g200
restore_previous=0
previous_generation=g200
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g230 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g230
    "$setup" verify-previous32 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g230
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g229 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g229
    "$setup" verify-previous31 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g229
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g228 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g228
    "$setup" verify-previous30 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g228
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g227 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g227
    "$setup" verify-previous29 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g227
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g226 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g226
    "$setup" verify-previous28 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g226
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g225 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g225
    "$setup" verify-previous27 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g225
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g224 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g224
    "$setup" verify-previous26 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g224
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g223 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g223
    "$setup" verify-previous25 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g223
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g222 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g222
    "$setup" verify-previous24 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g222
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g221 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g221
    "$setup" verify-previous23 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g221
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g220 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g220
    "$setup" verify-previous22 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g220
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g219 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g219
    "$setup" verify-previous21 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g219
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g218 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g218
    "$setup" verify-previous20 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g218
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g217 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g217
    "$setup" verify-previous19 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g217
        restore_previous=1
    else
        # A8's exact appended startup is accepted by the separately pinned C1
        # restorer; never relax the original g217 recovery engine's hash.
        candidate=$base/as41-restore-g217-a8
        "$setup" verify-previous19-a8 "$candidate" || exit $?
        if "$candidate" preflight; then
            previous=$candidate
            previous_generation=g217
            restore_previous=1
        fi
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g216 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g216
    "$setup" verify-previous18 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g216
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g215 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g215
    "$setup" verify-previous17 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g215
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g214 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g214
    "$setup" verify-previous16 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g214
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g213 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g213
    "$setup" verify-previous15 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g213
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g212 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g212
    "$setup" verify-previous14 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g212
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g211 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g211
    "$setup" verify-previous13 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g211
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g210 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g210
    "$setup" verify-previous12 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g210
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g209 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g209
    "$setup" verify-previous11 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g209
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g208 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g208
    "$setup" verify-previous10 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g208
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g207 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g207
    "$setup" verify-previous9 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g207
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g206 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g206
    "$setup" verify-previous8 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g206
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g205 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g205
    "$setup" verify-previous7 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g205
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g204 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g204
    "$setup" verify-previous6 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g204
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g203 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g203
    "$setup" verify-previous5 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g203
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g202 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g202
    "$setup" verify-previous4 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g202
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g201 ] && [ ! -e "$state/active" ]; then
    candidate=$base/as41-restore-g201
    "$setup" verify-previous3 "$candidate" || exit $?
    if "$candidate" preflight; then
        previous=$candidate
        previous_generation=g201
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ -d /mnt/system/etc/boot/altscreen-v41-g200 ] && [ ! -e "$state/active" ]; then
    "$setup" verify-previous "$previous" || exit $?
    if [ ! -e "$state" ]; then
        restore_previous=1
    elif [ ! -e "$state/active" ] && "$previous" preflight; then
        restore_previous=1
    fi
fi
if [ "$action" = restore ] && [ "$pf_pending" -eq 0 ] && [ "$restore_previous" -eq 0 ] && [ ! -e "$state" ]; then
    if "$setup" preflight; then
        echo V41_ALREADY_OEM
        exit 0
    fi
    # The shipped V3.3 recovery engine recognizes supported old generations.
    # Its only reachable actions here are collect and restore, never install/boot.
    /fs/sda0/mod/au57x_altscreen_v115/as-g0-entry collect
    /fs/sda0/mod/au57x_altscreen_v115/as-g0-entry restore
    rc=$?
    [ "$rc" -eq 0 ] || exit "$rc"
    "$setup" preflight || exit $?
    : > /ramdisk/altscreen-v41-stop || exit 74
    echo V41_LEGACY_RESTORE_VERIFIED_REBOOT_REQUIRED
    exit 0
fi
if [ "$action" = install ]; then
    # A previous AS process must not survive the uninstall into a new core.
    if [ -e /dev/shmem/as_altscreen_dio_v115_boot ] || [ -e /dev/shmem/as_altscreen_dio_v115_stop ] || [ -e /ramdisk/as_fusion_v115 ] || [ -e /ramdisk/altscreen-v41-stop ]; then echo V41_REBOOT_AFTER_UNINSTALL; exit 27; fi
    "$setup" preflight || exit $?
    "$setup" verify "$base/runtime" || exit $?
fi
"$setup" readonly /mnt/app
rc=$?
case "$rc" in 0) mount -uw /mnt/app || exit 3; app_rw=1 ;; 1) ;; *) exit "$rc" ;; esac
"$setup" readonly /mnt/system
rc=$?
case "$rc" in 0) mount -uw /mnt/system || exit 3; system_rw=1 ;; 1) ;; *) exit "$rc" ;; esac
if [ "$action" = install ]; then
    "$setup" install "$base/runtime"
    exit $?
else
    /bin/ksh "$base/runtime/log.sh" collect
    if [ "$restore_previous" -eq 1 ]; then
        echo V41_RESTORE_PREVIOUS_GENERATION=$previous_generation
        "$previous" restore
    else
        "$setup" restore
    fi
    rc=$?
    [ "$rc" -eq 0 ] || exit "$rc"
    : > /ramdisk/altscreen-v41-stop || exit 74
    echo V41_UNINSTALLED_REBOOT_REQUIRED
    exit 0
fi
