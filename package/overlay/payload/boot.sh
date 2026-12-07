# C7PA overlay v0.1.0, sourced from the HMI startup after integrity checks.
c7pa_d=/mnt/app/eso/lib/c7pa-overlay-v010
c7pa_p=/mnt/persist/c7pa-overlay-v010
if [ ! -f "$c7pa_p/disabled" ]; then
    if [ -f "$c7pa_p/pending" ]; then
        : > "$c7pa_p/disabled"
        echo 'C7PA overlay boot guard: disabled after interrupted startup' >> "$c7pa_p/boot.log"
    elif [ "$("$c7pa_d/c7pa-filehash" "$c7pa_d/C7PAOverlay.jar")" = 'df52ce40e89a6de1d7d067bb619dc7209cc0b53b6a099b672fcccc0357cb45e4' ] &&
         [ "$("$c7pa_d/c7pa-filehash" "$c7pa_d/libc7pa_overlay.so")" = '828bd9064d21b3674297b1520a25a5db6b05b534280fb77d383a62119cfeb5b7' ]; then
        if : > "$c7pa_p/pending"; then
            BOOTCLASSPATH="$c7pa_d/C7PAOverlay.jar:$BOOTCLASSPATH"
        fi
    else
        echo 'C7PA overlay payload invalid, original HMI continues' >> "$c7pa_p/boot.log"
    fi
fi
