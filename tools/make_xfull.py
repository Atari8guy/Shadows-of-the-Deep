"""The whole-game XEX: crunch every level's chunks into a stream for the extended
RAM banks (build/xbankNN.bin + build/xbanks.inc), and the core boot chunks
(title, sprites, panel, fonts) into LOADBUF-sized pieces (build/chunks_x.inc).

Crunching is LZSS with a 512-byte history (see z_unpack in src/sotd.s): a flag
byte for 8 items, bit 0 first, 1 = a literal byte, 0 = a match of two bytes:
distance-1 (low 8 bits), then bit 7 = distance-1 bit 8, bits 0-6 = length-3.
"""
import os
import re
import sys

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'build')
WIN, MINM, MAXM = 512, 3, 130
BANK = 16384
LOADMAX = 5990                          # LOADBUF + 5 + this stays below $9000


def pack(data):
    n = len(data)
    out = bytearray()
    heads = {}
    i = 0
    flag_pos, bit = None, 8
    while i < n:
        if bit == 8:
            flag_pos, bit = len(out), 0
            out.append(0)
        best, bd = 0, 0
        if i + MINM <= n:
            for p in reversed(heads.get(data[i:i + 3], ())):
                d = i - p
                if d > WIN:
                    break
                ln = 0
                while ln < MAXM and i + ln < n and data[p + ln] == data[i + ln]:
                    ln += 1
                if ln > best:
                    best, bd = ln, d
                    if ln == MAXM:
                        break
        step = best if best >= MINM else 1
        if best >= MINM:
            out.append((bd - 1) & 255)
            out.append(((bd - 1) >> 8) << 7 | (best - MINM))
        else:
            out[flag_pos] |= 1 << bit
            out.append(data[i])
        bit += 1
        for k in range(i, i + step):
            if k + 3 <= n:
                lst = heads.setdefault(data[k:k + 3], [])
                lst.append(k)
                if len(lst) > 48:
                    del lst[:16]
        i += step
    return bytes(out)


def unpack(z, n):
    out = bytearray()
    i, flags, bit = 0, 0, 8
    while len(out) < n:
        if bit == 8:
            flags, bit = z[i], 0
            i += 1
        if flags >> bit & 1:
            out.append(z[i])
            i += 1
        else:
            d = z[i] | (z[i + 1] >> 7) << 8
            ln = (z[i + 1] & 127) + MINM
            i += 2
            for _ in range(ln):
                out.append(out[-d - 1])
        bit += 1
    return bytes(out[:n])


def main():
    # ---- the levels, into the banks
    levels = {}
    for line in open(os.path.join(OUT, 'levels.txt')):
        lv, kind, dest, f = line.split()
        levels.setdefault(int(lv), []).append((0 if kind == 'ram' else 1, int(dest.strip('$'), 16), f))
    nlev = max(levels) + 1
    head = bytearray(64 * (nlev + 1))
    head[0] = nlev
    data = bytearray()
    raw = packed = 0
    for lv in range(nlev):
        ents = levels[lv]
        assert 1 + 9 * len(ents) <= 64, lv
        e = 64 * (lv + 1)
        head[e] = len(ents)
        for k, (kind, dest, f) in enumerate(ents):
            d = open(os.path.join(OUT, f), 'rb').read()
            z = pack(d)
            assert unpack(z, len(d)) == d, f
            pos = len(head) + len(data)
            head[e + 1 + 9 * k:e + 10 + 9 * k] = bytes([kind, dest & 255, dest >> 8 & 255, dest >> 16,
                                                        len(d) & 255, len(d) >> 8,
                                                        pos & 255, pos >> 8 & 255, pos >> 16])
            data += z
            raw += len(d)
            packed += len(z)
    stream = bytes(head) + bytes(data)
    nb = (len(stream) + BANK - 1) // BANK
    assert nb <= 16, nb
    lines = ['NBANKS = %d' % nb, 'NLEVELS = %d' % nlev]
    for b in range(nb):
        fn = 'xbank%02d.bin' % b
        with open(os.path.join(OUT, fn), 'wb') as f:
            f.write(stream[b * BANK:(b + 1) * BANK])
        lines += ['        ini xbsel', '        org $4000', "        ins '../build/%s'" % fn]
    with open(os.path.join(OUT, 'xbanks.inc'), 'w') as f:
        f.write('\n'.join(lines) + '\n')
    print('  levels: %d bytes crunched to %d (%d banks of 16K)' % (raw, packed, nb))

    # ---- the core boot chunks (the levels' own come from the banks)
    skip = re.compile(r'(tiles|roommaps|tutorial|level0_\w+)\.bin')
    files = []
    for line in open(os.path.join(OUT, 'chunks.inc')):
        m = re.match(r"\s*VCHUNK '\.\./build/([\w.]+)', (\d+), (\d+), (.+)$", line)
        if not m or skip.fullmatch(m.group(1)):
            continue
        fn, off, dest = m.group(1), int(m.group(2)), m.group(4).strip()
        if off == 0:
            base = re.sub(r'\+0$', '', dest)
            files.append((fn, base))
    zdir = os.path.join(OUT, 'z')
    os.makedirs(zdir, exist_ok=True)
    out, raw = [], 0
    zt = 0
    for fn, base in files:
        d = open(os.path.join(OUT, fn), 'rb').read()
        raw += len(d)
        off, k = 0, 0
        while off < len(d):
            size = min(12000, len(d) - off)
            while True:
                z = pack(d[off:off + size])
                if len(z) <= LOADMAX:
                    break
                size = size * LOADMAX // len(z) - 64
            assert unpack(z, size) == d[off:off + size]
            zn = '%s_%d.lz' % (fn.split('.')[0], k)
            with open(os.path.join(zdir, zn), 'wb') as f:
                f.write(z)
            out.append("        ZCHUNK '../build/z/%s', %d, %s+%d" % (zn, size, base, off))
            zt += len(z)
            off += size
            k += 1
    with open(os.path.join(OUT, 'chunks_x.inc'), 'w') as f:
        f.write('\n'.join(out) + '\n')
    print('  boot: %d bytes crunched to %d' % (raw, zt))


if __name__ == '__main__':
    main()
