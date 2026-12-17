"""Burning Depths creatures (Milestone 10): the Fire Imp, small, quick and
spitting fire, and the Lava Beast, a hulking brute of cooling rock with
magma showing through its cracks.  16x24 cells, frames in the usual order
(down 0/1, up 0/1, left 0/1, right 0/1).  Also the imps' fire bolt (8x8)."""
import random
from palette import idx
from m6_art import tinted

W_, H_ = 16, 24


def _new():
    return [[0] * W_ for _ in range(H_)]


def _rect(gr, x0, y0, x1, y1, c):
    for y in range(max(0, y0), min(H_ - 1, y1) + 1):
        for x in range(max(0, x0), min(W_ - 1, x1) + 1):
            gr[y][x] = idx(c)


def _px(gr, x, y, c):
    if 0 <= x < W_ and 0 <= y < H_:
        gr[y][x] = idx(c)


def mirror(gr):
    return [list(reversed(r)) for r in gr]


# ---------------------------------------------------------------- Fire Imp
def _imp(view, step):
    gr = _new()
    bob = step
    # flame crown
    for (x, y, c) in ((7, 3, 'fa1'), (8, 3, 'fa1'), (6, 4, 'fa2'), (9, 4, 'fa2'), (7, 4, 'fa1'),
                      (8, 4, 'fa1'), (5, 5, 'fa3'), (10, 5, 'fa3'), (7, 2 - step, 'fa2')):
        _px(gr, x, y + bob, c)
    # head with horns
    _rect(gr, 5, 6 + bob, 10, 11 + bob, 'K')
    _rect(gr, 6, 7 + bob, 9, 10 + bob, 'R')
    _rect(gr, 6, 7 + bob, 7, 9 + bob, 'X')
    _px(gr, 4, 5 + bob, 'K')
    _px(gr, 11, 5 + bob, 'K')
    _px(gr, 4, 6 + bob, 'd')
    _px(gr, 11, 6 + bob, 'd')
    if view == 'down':
        _px(gr, 6, 8 + bob, 'fa1')
        _px(gr, 9, 8 + bob, 'fa1')
        _rect(gr, 7, 10 + bob, 8, 10 + bob, 'K')
    elif view == 'left':
        _px(gr, 6, 8 + bob, 'fa1')
        _px(gr, 5, 10 + bob, 'K')
    # body
    _rect(gr, 5, 12 + bob, 10, 18 + bob, 'K')
    _rect(gr, 6, 12 + bob, 9, 17 + bob, 'r')
    _rect(gr, 6, 12 + bob, 7, 16 + bob, 'R')
    _rect(gr, 7, 14 + bob, 8, 15 + bob, 'fa2')       # the fire inside
    # wings
    if view != 'up':
        _rect(gr, 1, 11 + bob, 4, 14 + bob, 'd')
        _rect(gr, 11, 11 + bob, 14, 14 + bob, 'd')
        _px(gr, 1, 10 + bob, 'd')
        _px(gr, 14, 10 + bob, 'd')
    else:
        _rect(gr, 2, 10 + bob, 5, 15 + bob, 'd')
        _rect(gr, 10, 10 + bob, 13, 15 + bob, 'd')
        _rect(gr, 7, 12 + bob, 8, 18 + bob, 'K')    # spine
    # legs and a tail
    lift = (0, 1) if step else (1, 0)
    _rect(gr, 6, 19 + bob - lift[0], 6, 22 - lift[0], 'K')
    _rect(gr, 9, 19 + bob - lift[1], 9, 22 - lift[1], 'K')
    _px(gr, 12, 19, 'd')
    _px(gr, 13, 18, 'd')
    _px(gr, 14, 17, 'R')
    return gr


def imp_frames():
    f = [_imp('down', 0), _imp('down', 1), _imp('up', 0), _imp('up', 1),
         _imp('left', 0), _imp('left', 1)]
    return f + [mirror(f[4]), mirror(f[5])]


def imp_dead():
    gr = _new()
    rnd = random.Random(4)
    for _ in range(14):
        _px(gr, rnd.randint(3, 12), rnd.randint(17, 22), rnd.choice(('d', 'K', 'fl1', 'mo1')))
    _px(gr, 7, 20, 'fa2')
    _px(gr, 8, 19, 'fa1')
    return gr


# ---------------------------------------------------------------- Lava Beast
def _beast(view, step):
    gr = _new()
    # massive rocky body, low and wide, with magma in its cracks
    _rect(gr, 1, 7, 14, 19, 'K')
    _rect(gr, 2, 8, 13, 18, 'st2')
    _rect(gr, 2, 8, 7, 12, 'st3')
    rnd = random.Random(30 + (view == 'up'))
    for _ in range(3):                               # glowing seams
        x, y = rnd.randint(3, 11), 9
        for i in range(6):
            _px(gr, x, y + i, 'fa3' if i % 3 else 'fa2')
            x += rnd.choice((-1, 0, 1))
            x = max(2, min(13, x))
    if view != 'up':                                 # head, low between the shoulders
        hx = 5 if view == 'down' else 2
        _rect(gr, hx - 1, 3, hx + 6, 9, 'K')
        _rect(gr, hx, 4, hx + 5, 8, 'st3')
        _rect(gr, hx, 6, hx + 5, 6, 'K')
        if view == 'down':
            _px(gr, hx + 1, 6, 'fa1')
            _px(gr, hx + 4, 6, 'fa1')
            _rect(gr, hx + 1, 8, hx + 4, 8, 'fa2')   # a molten maw
        else:
            _px(gr, hx + 1, 6, 'fa1')
            _rect(gr, hx - 1, 8, hx + 2, 8, 'fa2')
    else:
        _rect(gr, 4, 4, 11, 8, 'K')                  # its humped back
        _rect(gr, 5, 4, 10, 7, 'st2')
        _px(gr, 7, 5, 'fa2')
    # four stumpy legs
    for i, lx in enumerate((2, 5, 9, 12)):
        lift = 1 if (i + step) % 2 else 0
        _rect(gr, lx - 1, 18 - lift, lx + 1, 23 - lift, 'K')
        _rect(gr, lx, 19 - lift, lx, 22 - lift, 'st1')
    return gr


def beast_frames():
    f = [_beast('down', 0), _beast('down', 1), _beast('up', 0), _beast('up', 1),
         _beast('left', 0), _beast('left', 1)]
    return f + [mirror(f[4]), mirror(f[5])]


def beast_dead():
    gr = _new()
    rnd = random.Random(8)
    _rect(gr, 2, 17, 13, 22, 'st1')
    for _ in range(18):
        _px(gr, rnd.randint(2, 13), rnd.randint(15, 22), rnd.choice(('st2', 'st3', 'K', 'd')))
    for (x, y) in ((5, 19), (9, 20), (11, 18)):
        _px(gr, x, y, 'fa3')
    return gr


# ---------------------------------------------------------------- the imps' fire
def fbolt(i):
    gr = [[0] * 8 for _ in range(8)]
    shape = ["..2112..",
             ".211112.",
             "21100112",
             "21000012",
             "21000012",
             "21100112",
             ".211112.",
             "..2112.."]
    m = ({'0': 'fa1', '1': 'fa2', '2': 'fa3'} if i == 0 else {'0': 'W', '1': 'fa1', '2': 'fa2'})
    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch != '.':
                gr[y][x] = idx(m[ch])
    return gr


def sprites():
    out = [('fbolt0', fbolt(0)), ('fbolt1', fbolt(1))]
    im = imp_frames()
    out += [('imp%d' % i, f) for i, f in enumerate(im)] + tinted(im, 'imp')
    out.append(('impdead', imp_dead()))
    bf = beast_frames()
    out += [('lbeast%d' % i, f) for i, f in enumerate(bf)] + tinted(bf, 'lbeast')
    out.append(('lbeastdead', beast_dead()))
    return out


# ---------------------------------------------------------------- the Flame Serpent
SW, SH = 24, 32


def _sn():
    return [[0] * SW for _ in range(SH)]


def _sr(gr, x0, y0, x1, y1, c):
    for y in range(max(0, y0), min(SH - 1, y1) + 1):
        for x in range(max(0, x0), min(SW - 1, x1) + 1):
            gr[y][x] = idx(c)


def _sp(gr, x, y, c):
    if 0 <= x < SW and 0 <= y < SH:
        gr[y][x] = idx(c)


def _serpent(sway, mouth=False, cut=0):
    """head and neck reared out of the lava; sway shifts the head; cut hides
    the top rows (rising out of the pool)"""
    gr = _sn()
    # the neck: a thick S of scales, wider at the bottom where it leaves the lava
    for y in range(12, 30):
        t = (y - 12) / 18.0
        cx = 12 + int(round(sway * (1 - t) * 2))
        w = 3 + int(t * 3)
        _sr(gr, cx - w - 1, y, cx + w + 1, y, 'K')
        _sr(gr, cx - w, y, cx + w, y, 'r')
        _sr(gr, cx - w, y, cx - w + 1, y, 'R')
        if y % 3 == 0:
            _sr(gr, cx - 1, y, cx + 1, y, 'fa3')       # belly scales
        else:
            _sp(gr, cx, y, 'fa2')
    # the head: a broad, flat viper's skull tapering to the snout
    hx = 12 + sway * 2
    widths = {2: 3, 3: 5, 4: 7, 5: 8, 6: 8, 7: 8, 8: 7, 9: 6, 10: 5, 11: 4, 12: 3, 13: 2}
    for y, w in widths.items():
        _sr(gr, hx - w - 1, y, hx + w + 1, y, 'K')
    for y, w in widths.items():
        _sr(gr, hx - w, y, hx + w, y, 'r')
        _sr(gr, hx - w, y, hx - w + 2, y, 'R')
    for y in (4, 6, 8):                                  # scale ridges
        _sp(gr, hx - 3, y, 'd')
        _sp(gr, hx + 3, y, 'd')
    _sp(gr, hx, 0, 'fa1')                                # a crest of flame
    _sp(gr, hx - 1, 1, 'fa2')
    _sp(gr, hx + 1, 1, 'fa2')
    _sp(gr, hx, 1, 'fa1')
    _sp(gr, hx - 3, 2, 'fa3')
    _sp(gr, hx + 3, 2, 'fa3')
    _sr(gr, hx - 6, 6, hx - 4, 6, 'go4')                 # slit eyes
    _sr(gr, hx + 4, 6, hx + 6, 6, 'go4')
    _sp(gr, hx - 5, 6, 'K')
    _sp(gr, hx + 5, 6, 'K')
    _sp(gr, hx - 1, 11, 'K')                             # nostrils
    _sp(gr, hx + 1, 11, 'K')
    if mouth:                                            # jaws agape, fire within
        _sr(gr, hx - 4, 12, hx + 4, 16, 'K')
        _sr(gr, hx - 3, 13, hx + 3, 15, 'fa2')
        _sr(gr, hx - 1, 13, hx + 1, 14, 'fa1')
        _sp(gr, hx - 3, 13, 'W')                         # fangs
        _sp(gr, hx + 3, 13, 'W')
    else:
        _sp(gr, hx - 2, 13, 'W')
        _sp(gr, hx + 2, 13, 'W')
    # where it leaves the lava: a ring of spatter
    for x in range(3, 21):
        if x % 2:
            _sp(gr, x, 30, 'fa1')
        _sp(gr, x, 31, 'fa2' if x % 3 else 'fa3')
    for y in range(cut):
        gr[y] = [0] * SW
    return gr


def _ripple():
    """bubbles where it is about to surface"""
    gr = _sn()
    for (x, y, c) in ((6, 28, 'fa1'), (12, 26, 'W'), (17, 29, 'fa1'), (9, 30, 'fa2'),
                      (15, 30, 'fa2'), (12, 29, 'fa1'), (4, 30, 'fa3'), (20, 30, 'fa3')):
        _sp(gr, x, y, c)
        _sp(gr, x + 1, y, c)
    return gr


def serpent():
    a = _serpent(-1)
    out = [('serp0', a), ('serp1', _serpent(1)), ('serpopen', _serpent(0, mouth=True))]
    white = [[idx('W') if c and c not in (idx('K'),) else c for c in row] for row in a]
    out.append(('serpwhite', white))
    out.append(('serprise', _serpent(0, cut=14)))
    out.append(('serpripple', _ripple()))
    return out


_old_sprites10 = sprites


def sprites():
    return _old_sprites10() + serpent()
