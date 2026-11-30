#!/bin/sh
# Build libk3663-rgi.so for QNX 6.5 SP1 armle-v7 without the QNX SDP:
# upstream native/ (edzenis bfea868) + ../patches/native-k3663.patch, arm-none-eabi-gcc,
# our own minimal headers in compat/, linked against a stub that carries exactly the
# exports of YOUR unit's libc.so.3 (so --no-undefined proves every import exists there).
# usage: sh build.sh <upstream checkout> <unit libc.so.3>
set -eu
UP=$(cd "$1" && pwd); LIBC=$(cd "$(dirname "$2")" && pwd)/$(basename "$2"); H=$(cd "$(dirname "$0")" && pwd)
cd "$H"; B=out/build   # relative: the repo path may contain spaces
rm -rf out; mkdir -p "$B/obj"
cp -R "$UP/native" "$B/native"; (cd "$B" && patch -s -p1 < "$H/../patches/native-k3663.patch")
GI=$(arm-none-eabi-gcc -print-file-name=include)
CF="-march=armv7-a -marm -mfloat-abi=soft -mno-unaligned-access -fno-short-enums -fPIC -O2 -std=gnu99
 -ffreestanding -fno-builtin -nostdinc -Icompat -isystem $GI
 -I$B/native -I$B/native/framework -I$B/native/routeguidance -Wall -Wno-unused-parameter -Wno-format"
for s in observer ident_hook message_table send_hook receive_probe status rgi_bridge diagnostics \
         framework/logging framework/bus framework/iap2_protocol routeguidance/rgd_tlv routeguidance/rgd_hook; do
  arm-none-eabi-gcc $CF -c "$B/native/$s.c" -o "$B/obj/$(basename $s).o"
done
stub(){ # $1 soname, rest: symbol names -> tiny .so exporting them
  so=$1; shift; { echo '.syntax unified'; echo '.text'; for n; do printf '.global %s\n.type %s,%%function\n%s: bx lr\n' $n $n $n; done; } > "$B/$so.S"
  arm-none-eabi-as -march=armv7-a -o "$B/$so.o" "$B/$so.S" && arm-none-eabi-ld -shared -soname $so -o "$B/$so" "$B/$so.o"; }
stub libc.so.3 $(python3 "$H/../tools/qnxsyms.py" "$LIBC" | awk '$1=="D"{print $2}')
# ponytail: libsocket.so.3 is not in the dump; these six are the QNX socket API. Re-check against the unit's /lib/libsocket.so.3.
stub libsocket.so.3 socket connect send recv setsockopt shutdown
arm-none-eabi-ld -shared -soname libk3663-rgi.so --no-undefined --version-script "$H/exports.map" \
  -o "$H/out/libk3663-rgi.so" "$B"/obj/*.o "$B/libc.so.3" "$B/libsocket.so.3"
# match the stock e_flags (0x5000002: EABI5); the linker writes 0x5000200 (soft-float flag)
python3 -c "import struct,sys;f=open(sys.argv[1],'r+b');f.seek(0x24);f.write(struct.pack('<I',0x5000002))" "$H/out/libk3663-rgi.so"
python3 "$H/../tools/qnxsyms.py" --check "$H/out/libk3663-rgi.so" "$LIBC" "$B/libsocket.so.3"
arm-none-eabi-readelf -d "$H/out/libk3663-rgi.so" | grep -E 'NEEDED|SONAME|TEXTREL' || true
echo "exports: $(python3 "$H/../tools/qnxsyms.py" "$H/out/libk3663-rgi.so" | awk '$1=="D"{printf "%s ",$2}')"
shasum -a 256 "$H/out/libk3663-rgi.so"
