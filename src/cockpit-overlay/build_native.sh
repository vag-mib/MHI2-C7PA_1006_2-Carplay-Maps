#!/bin/sh
set -eu
cd "$(dirname "$0")"
OUT="$(pwd)/build"
mkdir -p "$OUT"
export QNX_HOST=${QNX_HOST:-/opt/qnx650/host/linux/x86}
export QNX_TARGET=${QNX_TARGET:-/opt/qnx650/target/qnx6}
export PATH="$QNX_HOST/usr/bin:$PATH"
P=arm-unknown-nto-qnx6.5.0eabi
B=/tmp/codex-c7pa-overlay-native-v11
mkdir -p "$B"
# Build on Linux storage: the 32-bit SDK cannot stat some Windows inode values.
cp -R src "$B/"
cd "$B"
$P-g++ -march=armv7-a -marm -mfloat-abi=softfp -mfpu=vfpv3-d16 \
    -mno-unaligned-access -fno-short-enums -fPIC -O2 -std=gnu++11 \
    -fno-exceptions -fno-rtti -fno-stack-protector -fno-builtin \
    -isystem "$QNX_TARGET/usr/include" -I src -c src/overlay_hook.cc -o overlay_hook.o
$P-gcc -shared -nostdlib -Wl,--no-undefined,-soname,libc7pa_overlay.so,--version-script=src/overlay.exports \
    -L"$QNX_TARGET/armle-v7/usr/lib" -L"$QNX_TARGET/armle-v7/lib" \
    -o libc7pa_overlay.so overlay_hook.o \
    -l:libEGL.so.1 -l:libGLESv2.so.1 -l:libc.so.3 -lgcc
cp libc7pa_overlay.so "$OUT/"
$P-gcc -march=armv7-a -marm -mfloat-abi=soft -O2 -std=gnu99 \
    -fno-stack-protector -isystem "$QNX_TARGET/usr/include" -c src/filehash.c -o filehash.o
for f in crt1.o crti.o crtn.o; do cp "$QNX_TARGET/armle-v7/lib/$f" "$B/$f"; done
cp "$($P-gcc -print-file-name=libgcc.a)" "$B/libgcc.a"
$P-ld --dynamic-linker /usr/lib/ldqnx.so.2 --no-undefined -o c7pa-filehash \
    crt1.o crti.o filehash.o "$QNX_TARGET/armle-v7/lib/libc.so.3" libgcc.a crtn.o
cp c7pa-filehash "$OUT/"
readelf -d libc7pa_overlay.so | grep -E 'NEEDED|SONAME|TEXTREL'
sha256sum libc7pa_overlay.so
