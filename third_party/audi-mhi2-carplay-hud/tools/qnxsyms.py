#!/usr/bin/env python3
"""Dynamic symbols of a QNX ARM ELF (works on QNX libc, whose DT_* are file offsets).
usage: qnxsyms.py <elf>                      -> prints 'D name' / 'U name' per symbol
       qnxsyms.py --check <our.so> <lib>...  -> every U of our.so must be D in some lib; exit 1 if not
"""
import struct, sys

def syms(path):
    b = open(path, 'rb').read()
    phoff, = struct.unpack_from('<I', b, 0x1c); phnum, = struct.unpack_from('<H', b, 0x2c)
    phs = [struct.unpack_from('<8I', b, phoff + 32 * i) for i in range(phnum)]
    loads = [(p[1], p[2], p[4]) for p in phs if p[0] == 1]
    def off(v):
        for o, va, sz in loads:
            if va <= v < va + sz: return o + v - va
        return v                      # QNX libc: value is already a file offset
    dyn = next(p for p in phs if p[0] == 2); d = {}
    for i in range(dyn[4] // 8):
        t, v = struct.unpack_from('<iI', b, dyn[1] + 8 * i)
        if t == 0: break
        d.setdefault(t, v)
    nsym, = struct.unpack_from('<I', b, off(d[4]) + 4)          # DT_HASH nchain
    st, sy = off(d[5]), off(d[6])
    out = []
    for i in range(1, nsym):
        n, val, size, info, other, shndx = struct.unpack_from('<IIIBBH', b, sy + 16 * i)
        name = b[st + n:b.index(b'\0', st + n)].decode()
        if name and info >> 4 in (1, 2):                        # GLOBAL or WEAK
            out.append(('U' if shndx == 0 else 'D', name, info >> 4 == 2))
    return out

if __name__ == '__main__':
    if sys.argv[1] == '--check':
        have = {n for lib in sys.argv[3:] for k, n, _ in syms(lib) if k == 'D'}
        bad = [n for k, n, weak in syms(sys.argv[2]) if k == 'U' and n not in have and not weak]
        for n in bad: print('UNRESOLVED', n)
        print(f'{len(bad)} unresolved'); sys.exit(1 if bad else 0)
    for k, n, w in syms(sys.argv[1]): print(k, n)
