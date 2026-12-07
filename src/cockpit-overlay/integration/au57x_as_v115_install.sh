#!/bin/sh
# R4: one final result, including early validation/sync/log failures.
as_final_result() {
    as_final_code=$?
    trap - 0
    echo "AS_RESULT action=install code=$as_final_code"
    echo '================================'
    if [ "$as_final_code" -eq 0 ]; then
        echo 'INSTALL_OK'
    else
        echo "ERROR_CODE=$as_final_code"
    fi
    echo '================================'
    exit "$as_final_code"
}
trap as_final_result 0
# AS_General Release_V4.4.7-LicenceRequired: fixed SD1 entry; card-only bootstrap audit, native owns lock.
set -u
PATH=/proc/boot:/bin:/usr/bin:/usr/sbin:/sbin
export PATH
if [ -n "${LD_PRELOAD-}" ]; then echo 'AS_V41=UNEXPECTED_INHERITED_PRELOAD'; exit 20; fi
unset LD_LIBRARY_PATH
umask 077
card=/net/mmx/fs/sda0
base=$card/mod/altscreen_v41
if [ "$#" -ne 0 ] || [ -L "$card/ALTSCREEN_CARD.ID" ] || [ ! -f "$card/ALTSCREEN_CARD.ID" ]; then echo 'AS_V41=WRONG_CARD_OR_ARGUMENT'; exit 65; fi
identity=
IFS= read -r identity < "$card/ALTSCREEN_CARD.ID"
if [ "$identity" != 'ALTSCREEN_CARD_V1:612365fd-54e3-44d2-bb1c-9a7be183777b' ]; then echo 'AS_V41=WRONG_CARD'; exit 65; fi
if [ -L "$card/mod" ] || [ -L "$base" ] || [ ! -d "$base" ] || [ -L "$base/bootstrap" ]; then echo 'AS_V41=UNEXPECTED_PATH'; exit 66; fi
if ! mount -uw "$card"; then echo 'AS_V41=SD_NOT_WRITABLE'; exit 3; fi
if [ ! -d "$base/bootstrap" ]; then if ! mkdir "$base/bootstrap"; then echo 'AS_V41=NO_BOOT_LOG'; exit 74; fi; fi
n=1
while :; do
    log=$base/bootstrap/click-$n.jsonl
    detail=$base/bootstrap/click-$n.txt
    if [ ! -e "$log" ] && [ ! -L "$log" ] && [ ! -e "$detail" ] && [ ! -L "$detail" ]; then break; fi
    n=$((n + 1))
done
if ! ( set -C; : > "$log" ) 2>/dev/null; then echo 'AS_V41=LOG_RESERVATION'; exit 74; fi
echo '{"event":"click_begin","version":"AS_General Release_V4.4.7-LicenceRequired","phase":"install"}' >> "$log" || exit 74
cancelled=0
trap 'cancelled=1' 2 15
# Test variant: installer entry does not perform pre-install license verification.
echo "AS_AUTH=SKIPPED_TEST_VARIANT"
if [ "$cancelled" -ne 0 ]; then exit 143; fi

if on -f mmx /bin/sh -c 'grep -q "^# C7PA_OVERLAY_V010_BEGIN$" /mnt/app/eso/hmi/lsd/lsd.sh'; then
    on -f mmx /bin/sh /fs/sda0/overlay/install-feature.sh uninstall /fs/sda0 || exit $?
fi
echo 'AS INSTALL RUNNING - wait for final FINISHED before reboot'
echo 'Wait for: AS_V41=FINISHED phase=install code=0'
if [ -L "$base/entry.sh" ] || [ ! -x "$base/entry.sh" ]; then
    rc=126
else
    set -C
    if exec 3>"$detail"; then
        set +C
        on -f mmx /fs/sda0/mod/altscreen_v41/entry.sh install >&3 2>&1
        rc=$?
        exec 3>&-
        cat "$detail" || { [ "$rc" -ne 0 ] || rc=74; }
        echo "AS_V41_DETAIL=$detail"
    else
        set +C
        echo AS_V41=DETAIL_LOG_RESERVATION
        rc=74
    fi
fi
if [ "$rc" -eq 0 ] && [ "$cancelled" -eq 0 ]; then
    on -f mmx /bin/sh /fs/sda0/overlay/install-feature.sh install /fs/sda0
    rc=$?
fi
if [ "$cancelled" -ne 0 ]; then rc=143; fi
if ! sync; then echo AS_V41_SYNC_FAILED; [ "$rc" -ne 0 ] || rc=74; fi
echo "{\"event\":\"click_end\",\"code\":$rc}" >> "$log" || exit 74
echo "AS_V41=FINISHED phase=install code=$rc"
exit "$rc"
