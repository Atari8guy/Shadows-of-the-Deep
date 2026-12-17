"""Fungal Caverns creatures: the Fungal Crawler, the Spore Beast and its spore cloud.
16x24 cells (the cloud is 32x24), feet on the bottom rows like everything else."""
import random
from palette import idx

KEY = {'.': 0, 'K': idx('K'), 'a': idx('cr1'), 'b': idx('cr2'), 'c': idx('cr3'), 'd': idx('cr4'),
       'e': idx('hp3'), 'f': idx('go3'), 'm': idx('pu1'), 'n': idx('pu2'), 'o': idx('pu3'),
       'w': idx('bn3'), 'x': idx('bn2'), 'y': idx('bn1'), 'z': idx('bn0'), 'g': idx('sp2'),
       'h': idx('sp3'), 'r': idx('hp2'), 'R': idx('hp3'), 'X': idx('hp4'), 'W': idx('W')}


def g(rows):
    rows = [r for r in rows.strip('\n').split('\n') if r]
    assert len(rows) == 24, len(rows)
    for r in rows:
        assert len(r) == 16, (len(r), r)
    return [[KEY[c] for c in r] for r in rows]


def mirror(gr):
    return [list(reversed(r)) for r in gr]


E = "................\n"

# ---------------------------------------------------------------- fungal crawler
# a fat pale grub, mushroom caps sprouting from its back, mandibles in front
CR_LEFT_A = E * 10 + """
.........KK.KK..
........KRXKRXK.
...KKK..KrrKrrK.
..KdcbKKKKKKKKK.
.KeccbbcccbbbcK.
KeKcbbccbbccbbaK
KKdcbcccbccbbbaK
.KKcbbcbbcbbbaK.
..KabbabbabbaaK.
..KKaKKaKKaKaK..
...K.K..K..K.K..
................
................
................
"""
CR_LEFT_B = E * 10 + """
..........KK.KK.
.........KRXKRXK
...KKK...KrrKrrK
..KdcbKKKKKKKKKK
.KeccbbcccbbbcaK
KeKcbbccbbccbbaK
KKdcbcccbccbbbaK
.KKcbbcbbcbbbaK.
..KabbabbabbaaK.
...KaKKaKKaKaK..
...K..K..K..K...
................
................
................
"""
CR_DOWN_A = E * 8 + """
.....KK..KK.....
....KRXKKRXK....
....KrrKKrrK....
...KKKKKKKKKK...
...KcbbccbbcK...
..KcbcccccbbcK..
..KbcbbccbbcbK..
..KcbcKcKccbcK..
..KbbKeKeKbbbK..
..KacbcccccbaK..
...KdKdKdKdK....
...KK.K.K.KK....
................
................
................
................
"""
CR_DOWN_B = E * 8 + """
.....KK..KK.....
....KRXKKRXK....
....KrrKKrrK....
...KKKKKKKKKK...
...KcbbccbbcK...
..KcbcccccbbcK..
..KbcbbccbbcbK..
..KcbcKcKccbcK..
..KbbKeKeKbbbK..
..KacbcccccbaK..
....KdKdKdKdK...
....KK.K.K.KK...
................
................
................
................
"""
CR_UP_A = E * 8 + """
.....KK..KK.....
....KRXKKRXK....
....KrrKKrrK....
...KKKKKKKKKK...
...KcbbccbbcK...
..KcbcccccbbcK..
..KbcbbccbbcbK..
..KcbbccbcccbK..
..KbbccbbccbbK..
..KacbcccccbaK..
...KaKaKaKaK....
...KK.K.K.KK....
................
................
................
................
"""
CR_UP_B = E * 8 + """
.....KK..KK.....
....KRXKKRXK....
....KrrKKrrK....
...KKKKKKKKKK...
...KcbbccbbcK...
..KcbcccccbbcK..
..KbcbbccbbcbK..
..KcbbccbcccbK..
..KbbccbbccbbK..
..KacbcccccbaK..
....KaKaKaKaK...
....KK.K.K.KK...
................
................
................
................
"""
CR_DEAD = E * 14 + """
................
.....KKKKKK.....
...KKbbaabbKK...
..KbaKaKaKbbaK..
..KKbaaaaabaKK..
...KKKKKKKKKK...
................
................
................
................
"""

# ---------------------------------------------------------------- spore beast
# a hulking walking toadstool: wide purple cap with pale spots, thick stalk body
SB_DOWN_A = """
................
.....KKKKKK.....
...KKnnonnnKK...
..KnnoWnnnonnK..
.KnnonnnnWnnonK.
.KnWnnnnonnnnnK.
KnnnnonnnnnWnnnK
KmnnnnnnonnnnnmK
KKmmmmmmmmmmmmKK
.KKzKKKKKKKKzKK.
..KxwwwxxwwwxK..
..KxwKeKKeKwxK..
..KxwwwwwwwwxK..
.KyxwwKKKKwwxyK.
.KyxwwwwwwwwxyK.
.KzyxwwwwwwxyzK.
.KKzyxxwwxxyzKK.
..KKzyxxxxyzKK..
...KzyyxxyyzK...
...KzzyKKyzzK...
...KKzK..KzKK...
...KzzK..KzzK...
...KKKK..KKKK...
................
"""
SB_DOWN_B = """
................
................
.....KKKKKK.....
...KKnnonnnKK...
..KnnoWnnnonnK..
.KnnonnnnWnnonK.
.KnWnnnnonnnnnK.
KnnnnonnnnnWnnnK
KmnnnnnnonnnnnmK
KKmmmmmmmmmmmmKK
.KKzKKKKKKKKzKK.
..KxwKeKKeKwxK..
..KxwwwwwwwwxK..
.KyxwwKKKKwwxyK.
.KyxwwwwwwwwxyK.
.KzyxwwwwwwxyzK.
.KKzyxxwwxxyzKK.
..KKzyxxxxyzKK..
...KzyyxxyyzK...
...KzzyKKyzzK...
....KzK..KzK....
...KzzK..KzzK...
...KKKK..KKKK...
................
"""
SB_UP_A = SB_DOWN_A.replace('KxwKeKKeKwxK', 'KxwwwwwwwwxK')
SB_UP_B = SB_DOWN_B.replace('KxwKeKKeKwxK', 'KxwwwwwwwwxK')
SB_LEFT_A = """
................
.....KKKKKK.....
...KKnnonnnKK...
..KnnoWnnnonnK..
.KnnonnnnWnnonK.
.KnWnnnnonnnnnK.
KnnnnonnnnnWnnnK
KmnnnnnnonnnnnmK
KKmmmmmmmmmmmmKK
.KKKzKKKKKKKKKK.
..KeKxwwwwxxK...
..KxwwwwwwwxK...
..KKKwwwwwwxyK..
..KwwwwwwwxxyK..
..KxwwwwwwxyzK..
..KyxwwwwxxyzK..
..KzyxxwwxyzK...
...KzyxxxyzK....
...KzyyxyyzK....
...KzzyKyzzK....
...KKzKKKzKK....
...KzzK.KzzK....
...KKKK.KKKK....
................
"""
SB_LEFT_B = SB_LEFT_A.replace("...KzzK.KzzK....\n...KKKK.KKKK....", "..KzzK...KzzK...\n..KKKK...KKKK...")
SB_DEAD = E * 12 + """
................
.....KKKKKK.....
...KKnnonnnKK...
..KnnoWnnnonnK..
.KnnonnnnWnnonK.
KmnnnnnnonnnnnmK
KKmmmmmmmmmmmmKK
.KKzyxwxxwxyzKK.
..KKKzzKKzzKKK..
................
................
................
"""


def cloud(frame):
    """32 x 24 drifting spores: speckled, mostly see-through"""
    rnd = random.Random(77 + frame * 13)
    gr = [[0] * 32 for _ in range(24)]
    for _ in range(320):
        x, y = rnd.gauss(16, 7.5), rnd.gauss(12, 5.5)
        xi, yi = int(x), int(y)
        if 0 <= xi < 32 and 0 <= yi < 24:
            d = ((x - 16) / 16) ** 2 + ((y - 12) / 12) ** 2
            if d < 1:
                gr[yi][xi] = idx('sp3') if rnd.random() < 0.25 else (idx('sp2') if rnd.random() < 0.7 else idx('sp1'))
    return gr


def tinted(frames, prefix):
    """white (hit), red (wind-up) and blue (frozen) copies, by brightness"""
    def lum(c):
        from palette import PAL
        r, g_, b = PAL[c]
        return 0.3 * r + 0.59 * g_ + 0.11 * b
    reds = [idx('hp1'), idx('hp2'), idx('hp3'), idx('hp4')]
    blues = [idx('mp1'), idx('ic1'), idx('ic2'), idx('ic3')]
    K = idx('K')
    def ramp(c, ramp4):
        if c in (0, K):
            return c
        l = lum(c)
        return ramp4[0 if l < 60 else 1 if l < 110 else 2 if l < 170 else 3]
    out = []
    for kind, f in (('white', lambda c: idx('W') if c else 0),
                    ('red', lambda c: ramp(c, reds)), ('blue', lambda c: ramp(c, blues))):
        for i in (0, 2, 4, 6):
            out.append(('%s%s%d' % (prefix, kind, i // 2), [[f(c) for c in r] for r in frames[i]]))
    return out


def crawler_frames():
    l, lb = g(CR_LEFT_A), g(CR_LEFT_B)
    return [g(CR_DOWN_A), g(CR_DOWN_B), g(CR_UP_A), g(CR_UP_B), l, lb, mirror(l), mirror(lb)]


def beast_frames():
    l, lb = g(SB_LEFT_A), g(SB_LEFT_B)
    return [g(SB_DOWN_A), g(SB_DOWN_B), g(SB_UP_A), g(SB_UP_B), l, lb, mirror(l), mirror(lb)]


def crawler_sprites():
    """the poison crawler (core: it lurks on every level)"""
    cr = crawler_frames()
    return [('crawler%d' % i, f) for i, f in enumerate(cr)] + tinted(cr, 'crawler') + \
        [('crawlerdead', g(CR_DEAD))]


def sprites():
    """level sprites for the Fungal Caverns (loaded with the level)"""
    out = []                            # (the crawler is a core sprite now)
    sb = beast_frames()
    out += [('beast%d' % i, f) for i, f in enumerate(sb)] + tinted(sb, 'beast')
    out.append(('beastdead', g(SB_DEAD)))
    out += [('cloud0', cloud(0)), ('cloud1', cloud(1))]
    out += queen_sprites()
    return out


# ---------------------------------------------------------------- the Spore Queen
QW, QH = 40, 36


def queen(frame):
    """40 x 36: a towering fungus with a pale swollen body, a purple cap
    speckled with glowing spores, burning eyes and grasping root-arms"""
    P = idx
    gr = [[0] * QW for _ in range(QH)]

    def put(x, y, c):
        if 0 <= x < QW and 0 <= y < QH:
            gr[y][x] = c

    def ell(cx, cy, rx, ry, fn):
        for y in range(QH):
            for x in range(QW):
                d = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2
                if d <= 1:
                    c = fn(x, y, d)
                    if c is not None:
                        put(x, y, c)
    up = 1 if frame == 1 else 0
    # roots spreading over the floor
    rnd = random.Random(5)
    for side in (-1, 1):
        for k in range(3):
            x, y = 20 + side * (3 + k * 2), 31 + k % 2
            for s in range(5 + k * 2):
                put(x, y, P('bn1') if s % 3 else P('bn0'))
                put(x, y + 1, P('K'))
                x += side
                if rnd.random() < 0.35:
                    y += 1 if y < 34 else -1
    # swollen body
    ell(20, 26 - up * 0.5, 9, 9, lambda x, y, d: P('cr4') if d < 0.25 and x < 19 else
        P('cr3') if d < 0.6 else P('cr2') if d < 0.85 else P('cr1'))
    # root-arms reaching forward
    for side in (-1, 1):
        for i in range(8):
            ax = 20 + side * (8 + i)
            ay = 24 + (i * i) // 10 - (up if i > 4 else 0)
            put(ax, ay, P('cr2'))
            put(ax, ay + 1, P('cr1'))
            put(ax, ay - 1, P('K'))
        put(20 + side * 16, 26 - up, P('cr3'))
        put(20 + side * 17, 27 - up, P('cr2'))
        put(20 + side * 17, 25 - up, P('cr2'))
    # face: burning eyes and a dark maw
    for ex in (16, 23):
        put(ex, 23, P('hp4')); put(ex + 1, 23, P('hp3'))
        put(ex, 24, P('hp3')); put(ex + 1, 24, P('hp2'))
    put(15, 21, P('K')); put(16, 22, P('K')); put(17, 22, P('K'))      # scowl
    put(25, 21, P('K')); put(24, 22, P('K')); put(23, 22, P('K'))
    for mx in range(16, 25):
        put(mx, 27, P('K'))
        put(mx, 28, P('E'))
        if 17 <= mx <= 23:
            put(mx, 29, P('K'))
    for mx in (16, 18, 20, 22, 24):
        put(mx, 27, P('bn3'))
    for mx in (17, 21, 23):
        put(mx, 29, P('bn2'))
    for bx, by in ((13, 25), (26, 26), (15, 31), (25, 31), (12, 29)):   # mottling
        put(bx, by, P('cr1'))
    # the cap
    cy = 12 - up
    ell(20, cy, 19, 10, lambda x, y, d: None if y > cy + 4 else
        P('pu3') if ((x - 13) / 7.0) ** 2 + ((y - cy + 5) / 3.5) ** 2 < 1 else
        P('pu2') if d < 0.7 else P('pu1'))
    for x in range(2, 38):                          # gills under the rim
        if gr[cy + 4][x] in (P('pu1'), P('pu2'), P('pu3')):
            put(x, cy + 5, P('cr1') if x % 2 else P('cr2'))
    # glowing spore spots
    for sx, sy, r in ((10, 8, 2), (20, 5, 2), (29, 9, 2), (14, 13, 1), (26, 14, 1), (34, 13, 1),
                      (6, 13, 1), (22, 10, 1)):
        for yy in range(-r, r + 1):
            for xx in range(-r, r + 1):
                if xx * xx + yy * yy <= r * r and gr[sy - up + yy][sx + xx]:
                    lit = frame == 1 or (sx + sy) % 2
                    put(sx + xx, sy - up + yy, P('sp3') if (xx == 0 and yy == 0 and lit) else P('sp2'))
    # dark outline
    out = [row[:] for row in gr]
    K = P('K')
    for y in range(QH):
        for x in range(QW):
            if gr[y][x] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < QW and 0 <= yy < QH and gr[yy][xx] not in (0, K):
                        out[y][x] = K
                        break
    return out


def queen_sprites():
    q0, q1 = queen(0), queen(1)
    t = tinted([q0, q0, q0, q0, q0, q0, q0, q0], 'q')
    return [('queen0', q0), ('queen1', q1), ('queenwhite', t[0][1]), ('queenred', t[4][1])]
