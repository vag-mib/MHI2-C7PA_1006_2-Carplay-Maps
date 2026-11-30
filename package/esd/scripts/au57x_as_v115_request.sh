#!/bin/sh
# R4: one final result, including early validation/sync/log failures.
as_final_result() {
    as_final_code=$?
    trap - 0
    echo "AS_RESULT action=request code=$as_final_code"
    echo '================================'
    if [ "$as_final_code" -eq 0 ]; then
        echo 'REQUEST_OK'
    else
        echo "ERROR_CODE=$as_final_code"
    fi
    echo '================================'
    exit "$as_final_code"
}
trap as_final_result 0
set -u
PATH=/proc/boot:/bin:/usr/bin:/usr/sbin:/sbin
export PATH
if [ "$#" -ne 0 ] || [ -n "${LD_PRELOAD-}" ]; then exit 20; fi
unset LD_LIBRARY_PATH
umask 077
card=/net/mmx/fs/sda0
identity=
if [ -L "$card/ALTSCREEN_CARD.ID" ] || [ ! -f "$card/ALTSCREEN_CARD.ID" ]; then exit 65; fi
IFS= read -r identity < "$card/ALTSCREEN_CARD.ID"
if [ "$identity" != 'ALTSCREEN_CARD_V1:612365fd-54e3-44d2-bb1c-9a7be183777b' ]; then exit 65; fi
if [ -L "$card/mod" ] || [ -L "$card/mod/vin_export" ] || [ ! -d "$card/mod/vin_export" ] || [ -L "$card/mod/vin_export/as_vin_auth" ] || [ ! -f "$card/mod/vin_export/as_vin_auth" ] || [ ! -x "$card/mod/vin_export/as_vin_auth" ]; then exit 87; fi
mount -uw "$card" || exit 74
on -f mmx /fs/sda0/mod/vin_export/as_vin_auth request
rc=$?
if ! sync; then rc=74; fi
echo "AS_REQUEST=FINISHED code=$rc"
exit "$rc"
