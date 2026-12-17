"""Build the 1MB Atarimax (8 Mbit) cartridge image from the game XEX.

Bank 0 (copied to bank 127 too, for carts that power up there):
  $A000 boot stub (INIT = rts, RUN = copy loader to page 6)
  $A100 loader (cart/loader.asm, runs at $0600)
  $A200 segment table, replaying the XEX: loads, INIT calls, then RUN
Banks 1.. : the XEX segment data, back to back.
Output: build/sotd.car (Altirra / Atari800, type 42) and build/sotd.rom (raw 1MB, for flashing).
Usage: make_car.py game.xex out_dir
"""
import sys, os, struct

BANK = 8192
NBANKS = 128
CART_TYPE = 42          # Atarimax 1 MB Flash (8 Mbit)
DIR_BANK = 32           # level directory; level data follows


def xex_segments(data):
    i, segs = 0, []
    while i < len(data):
        if data[i] == 0xFF and data[i + 1] == 0xFF:
            i += 2
        s, e = struct.unpack_from('<HH', data, i)
        i += 4
        segs.append((s, data[i:i + e - s + 1]))
        i += e - s + 1
    return segs


def build(xex, outdir, here):
    segs = xex_segments(open(xex, 'rb').read())
    rom = bytearray(b'\xFF' * (BANK * NBANKS))
    table = bytearray()
    pos = BANK                       # data starts in bank 1
    runad = None
    for s, body in segs:
        if s == 0x2E2 and len(body) == 2:          # INIT vector
            table += bytes([2]) + body
            continue
        if s == 0x2E0 and len(body) == 2:          # RUN vector
            runad = body
            continue
        assert not (s <= 0x2E3 and s + len(body) > 0x2E0), 'odd segment at %04x' % s
        while body:                                 # split at bank ends
            bank, off = divmod(pos, BANK)
            take = min(len(body), BANK - off)
            table += bytes([1]) + struct.pack('<HHB', s, take, bank) + struct.pack('<H', 0xA000 + off)
            rom[pos:pos + take] = body[:take]
            pos += take
            s += take
            body = body[take:]
    assert runad, 'no RUN address'
    table += bytes([0]) + runad
    stub = open(os.path.join(here, 'stub.bin'), 'rb').read()
    loader = open(os.path.join(here, 'loader.bin'), 'rb').read()
    assert len(loader) <= 0xFF and len(table) <= 0x1DF0
    b0 = bytearray(b'\xFF' * BANK)
    b0[0:len(stub)] = stub
    b0[0x100:0x100 + len(loader)] = loader
    b0[0x200:0x200 + len(table)] = table
    b0[0x1FF8:0x1FFA] = runad                      # for the test harness
    b0[0x1FFA:0x2000] = struct.pack('<HBBH', 0xA001, 0, 0x04, 0xA000)   # RUN, flag, option, INIT
    rom[0:BANK] = b0
    rom[(NBANKS - 1) * BANK:] = b0
    used = (pos + BANK - 1) // BANK
    assert used <= DIR_BANK, 'program data reaches the level directory'
    # ---- levels: directory in bank DIR_BANK, data from the next bank on
    levels = {}
    for ln in open(os.path.join(os.path.dirname(xex), 'levels.txt')):
        lv, kind, dest, fname = ln.split()
        levels.setdefault(int(lv), []).append((kind, int(dest[1:], 16), fname))
    d = bytearray(b'\0' * BANK)
    d[0] = len(levels)
    lpos = (DIR_BANK + 1) * BANK
    for lv in sorted(levels):
        e = 64 + lv * 64
        d[e] = len(levels[lv])
        for i, (kind, dest, fname) in enumerate(levels[lv]):
            data = open(os.path.join(os.path.dirname(xex), fname), 'rb').read()
            bank, off = divmod(lpos, BANK)
            d[e + 1 + i * 9:e + 10 + i * 9] = bytes([kind == 'vram', dest & 255, (dest >> 8) & 255, dest >> 16]) \
                + struct.pack('<HBH', len(data), bank, 0xA000 + off)
            rom[lpos:lpos + len(data)] = data
            lpos += len(data)
        assert len(levels[lv]) <= 7         # (64-byte entries: 1 + 9 each)
    rom[DIR_BANK * BANK:(DIR_BANK + 1) * BANK] = d
    assert lpos <= (NBANKS - 1) * BANK, 'cartridge full'
    print('levels: %d, data to bank %d' % (len(levels), lpos // BANK))
    with open(os.path.join(outdir, 'sotd.rom'), 'wb') as f:
        f.write(rom)
    with open(os.path.join(outdir, 'sotd.car'), 'wb') as f:
        f.write(b'CART' + struct.pack('>II', CART_TYPE, sum(rom) & 0xFFFFFFFF) + b'\0' * 4 + rom)
    print('cartridge: %d segments, data %d bytes in banks 1-%d of 127, table %d bytes'
          % (len(segs), pos - BANK, used - 1, len(table)))


if __name__ == '__main__':
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'cart')
    build(sys.argv[1], sys.argv[2], here)
