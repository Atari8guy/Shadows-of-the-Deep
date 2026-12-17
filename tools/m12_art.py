"""Obsidian Fortress creatures (Milestone 12): the Obsidian Knight, an elite
defender in black plate behind a crimson-blazoned shield, and its Captain
(32x40), a towering knight with a horned helm, a tower shield and a great
blade.  Knights' cells are 16x24, frames in the usual order (down 0/1,
up 0/1, left 0/1, right 0/1).  'st' is the level's obsidian, 'mo' its crimson."""
from palette import idx
from m6_art import tinted

W_, H_ = 16, 24


def _new(w=W_, h=H_):
    return [[0] * w for _ in range(h)]


def _rect(gr, x0, y0, x1, y1, c):
    h, w = len(gr), len(gr[0])
    for y in range(max(0, y0), min(h - 1, y1) + 1):
        for x in range(max(0, x0), min(w - 1, x1) + 1):
            gr[y][x] = idx(c)


def _px(gr, x, y, c):
    if 0 <= y < len(gr) and 0 <= x < len(gr[0]):
        gr[y][x] = idx(c) if c else 0


def mirror(gr):
    return [list(reversed(r)) for r in gr]


# ---------------------------------------------------------------- Obsidian Knight
def _legs(gr, step, x0=5, x1=9):
    for i, x in enumerate((x0, x1)):
        lift = 1 if (i == 0) == (step == 1) else 0
        _rect(gr, x, 17 - lift, x + 2, 22 - lift, 'K')
        _rect(gr, x, 17 - lift, x + 1, 21 - lift, 'st3')
        _px(gr, x, 17 - lift, 'st5')
        _rect(gr, x - (1 if i == 0 else 0), 22 - lift, x + 2 + (1 if i else 0), 23 - lift, 'K')


def _helm(gr, view, x=5, y=1):
    _rect(gr, x, y, x + 5, y + 6, 'K')
    _rect(gr, x + 1, y + 1, x + 4, y + 5, 'st3')
    _rect(gr, x + 1, y + 1, x + 1, y + 5, 'st5')
    _rect(gr, x + 2, y - 1, x + 3, y, 'mo2')        # a crimson plume
    _px(gr, x + 2, y - 1, 'mo3')
    if view == 'down':
        _rect(gr, x + 1, y + 3, x + 4, y + 3, 'K')  # the visor slit
        _px(gr, x + 2, y + 3, 'mo3')
        _px(gr, x + 3, y + 3, 'mo3')
    elif view == 'left':
        _rect(gr, x, y + 3, x + 2, y + 3, 'K')
        _px(gr, x + 1, y + 3, 'mo3')


def _shield(gr, x0, y0, x1, y1):
    """a kite shield, black with a crimson cross"""
    _rect(gr, x0, y0, x1, y1, 'K')
    _rect(gr, x0 + 1, y0 + 1, x1 - 1, y1 - 2, 'st2')
    _rect(gr, x0 + 1, y0 + 1, x0 + 1, y1 - 2, 'st4')
    _px(gr, x0, y1, 0)
    _px(gr, x1, y1, 0)
    mx = (x0 + x1 + 1) // 2
    _rect(gr, mx, y0 + 2, mx, y1 - 2, 'mo2')
    _rect(gr, x0 + 2, y0 + 4, x1 - 2, y0 + 4, 'mo2')


def _knight(view, step):
    gr = _new()
    _legs(gr, step)
    # body: black plate, a crimson tabard
    _rect(gr, 3, 7, 12, 17, 'K')
    _rect(gr, 4, 8, 11, 16, 'st2')
    _rect(gr, 4, 8, 5, 15, 'st4')
    if view != 'up':
        _rect(gr, 6, 10, 9, 16, 'mo1')
        _rect(gr, 7, 10, 8, 16, 'mo2')
    else:
        _rect(gr, 4, 8, 11, 17, 'mo1')              # the cape
        _rect(gr, 5, 8, 6, 16, 'mo2')
    _rect(gr, 2, 7, 4, 9, 'st4')                     # pauldrons
    _rect(gr, 11, 7, 13, 9, 'st4')
    _px(gr, 2, 7, 'st5')
    _px(gr, 11, 7, 'st5')
    _helm(gr, view)
    sw = -step                                       # the sword bobs with the stride
    if view == 'down':
        _rect(gr, 14, 4 + sw, 14, 16 + sw, 'ir3')    # sword at its right
        _rect(gr, 13, 13 + sw, 15, 13 + sw, 'go2')
        _px(gr, 14, 14 + sw, 'K')
        _shield(gr, 0, 9, 6, 19)                     # shield held across its left
    elif view == 'up':
        _rect(gr, 1, 9, 2, 18, 'st2')                # the shield's edge
        _rect(gr, 1, 9, 1, 18, 'K')
        _rect(gr, 13, 6 + sw, 13, 12 + sw, 'go2')    # the hilt over its shoulder
        _px(gr, 13, 5 + sw, 'go1')
    else:                                            # left: shield to the front
        _rect(gr, 12, 8 + sw, 12, 20 + sw, 'ir3')    # blade held back
        _rect(gr, 11, 10 + sw, 13, 10 + sw, 'go2')
        _shield(gr, 0, 7, 5, 19)
    return gr


def knight_frames():
    f = [_knight('down', 0), _knight('down', 1), _knight('up', 0), _knight('up', 1),
         _knight('left', 0), _knight('left', 1)]
    return f + [mirror(f[4]), mirror(f[5])]


def knight_dead():
    gr = _new()
    _rect(gr, 2, 18, 12, 21, 'K')                   # a heap of black plate
    _rect(gr, 3, 18, 11, 20, 'st2')
    _rect(gr, 3, 18, 6, 18, 'st4')
    _rect(gr, 7, 16, 11, 19, 'K')                   # the helm, rolled aside
    _rect(gr, 8, 17, 10, 18, 'st3')
    _px(gr, 9, 15, 'mo2')
    _rect(gr, 0, 22, 14, 22, 'ir3')                 # the sword
    _rect(gr, 11, 21, 11, 23, 'go2')
    _shield(gr, 1, 12, 6, 19)
    return gr


# ---------------------------------------------------------------- the Captain
CW, CH = 32, 40


def _captain(step=0, pose='walk'):
    """pose: walk, wind (blade raised), cleave (blade swept down), recov (spent:
    shield dropped, head bowed, blade's point on the floor)"""
    gr = _new(CW, CH)
    bow = 2 if pose == 'recov' else 0
    # cape behind
    _rect(gr, 6, 10, 25, 34, 'K')
    _rect(gr, 7, 11, 24, 33, 'mo1')
    _rect(gr, 8, 11, 10, 32, 'mo2')
    # legs
    for i, x in enumerate((10, 17)):
        lift = 2 if pose == 'walk' and (i == 0) == (step == 1) else 0
        _rect(gr, x, 28 - lift, x + 5, 39 - lift, 'K')
        _rect(gr, x + 1, 28 - lift, x + 4, 37 - lift, 'st3')
        _rect(gr, x + 1, 28 - lift, x + 1, 36 - lift, 'st5')
        _rect(gr, x + 1, 32 - lift, x + 4, 32 - lift, 'K')
        _rect(gr, x - 1, 37 - lift, x + 6, 39 - lift, 'K')
        _rect(gr, x, 37 - lift, x + 5, 38 - lift, 'st2')
    # body
    _rect(gr, 8, 11 + bow, 23, 29, 'K')
    _rect(gr, 9, 12 + bow, 22, 28, 'st2')
    _rect(gr, 9, 12 + bow, 11, 27, 'st4')
    _rect(gr, 13, 15 + bow, 18, 28, 'mo1')          # tabard
    _rect(gr, 14, 15 + bow, 17, 28, 'mo2')
    _rect(gr, 15, 17 + bow, 16, 22 + bow, 'K')      # a black tower on it
    _rect(gr, 14, 17 + bow, 17, 17 + bow, 'K')
    _rect(gr, 9, 25, 22, 26, 'K')                   # belt
    _rect(gr, 15, 25, 16, 26, 'go2')
    # pauldrons, spiked
    for x0 in (4, 21):
        _rect(gr, x0, 9 + bow, x0 + 6, 14 + bow, 'K')
        _rect(gr, x0 + 1, 10 + bow, x0 + 5, 13 + bow, 'st3')
        _rect(gr, x0 + 1, 10 + bow, x0 + 5, 10 + bow, 'st5')
        _px(gr, x0 + 3, 8 + bow, 'st4')
        _px(gr, x0 + 3, 7 + bow, 'st5')
    # horned helm
    hy = 1 + bow
    _rect(gr, 11, hy, 20, hy + 10, 'K')
    _rect(gr, 12, hy + 1, 19, hy + 9, 'st3')
    _rect(gr, 12, hy + 1, 13, hy + 9, 'st5')
    _rect(gr, 12, hy + 5, 19, hy + 5, 'K')          # visor
    _px(gr, 14, hy + 5, 'mo3')
    _px(gr, 17, hy + 5, 'mo3')
    for (x, y) in ((10, hy + 2), (9, hy + 1), (8, hy), (8, hy - 1)):
        _px(gr, x, y, 'bn2')
        _px(gr, 31 - x, y, 'bn2')
    # arms, the blade and the shield
    if pose == 'wind':                               # blade raised behind its head
        _rect(gr, 23, 5, 27, 14, 'K')
        _rect(gr, 24, 6, 26, 13, 'st3')
        _rect(gr, 23, 4, 29, 5, 'go2')               # crossguard
        for i in range(17):                          # the blade, back over the helm
            x, y = 26 - i, 3 - i // 5
            _px(gr, x, y, 'W')
            _px(gr, x, y + 1, 'mo3')
            if i % 2:
                _px(gr, x, y - 1, 'mo3')
    elif pose == 'cleave':                           # swept down and across
        _rect(gr, 23, 15, 27, 24, 'K')
        _rect(gr, 24, 16, 26, 23, 'st3')
        for i in range(14):
            _px(gr, 24 - i, 25 + i // 2, 'W')
            _px(gr, 24 - i, 26 + i // 2, 'ir3')
        _rect(gr, 23, 23, 27, 24, 'go2')
    else:                                            # walk / recov: held at its side
        _rect(gr, 24, 15 + bow, 27, 26 + bow, 'K')
        _rect(gr, 25, 16 + bow, 26, 25 + bow, 'st3')
        tip = 39 if pose == 'recov' else 36
        _rect(gr, 28, 14 + bow, 29, tip, 'ir3')
        _rect(gr, 29, 14 + bow, 29, tip, 'W')
        _rect(gr, 26, 24 + bow, 31, 25 + bow, 'go2')
    if pose == 'recov':                              # the shield hangs low, open
        sx0, sy0 = 0, 24
    else:
        sx0, sy0 = 1, 13
    _rect(gr, sx0, sy0, sx0 + 11, sy0 + 20, 'K')
    _rect(gr, sx0 + 1, sy0 + 1, sx0 + 10, sy0 + 18, 'st2')
    _rect(gr, sx0 + 1, sy0 + 1, sx0 + 2, sy0 + 18, 'st4')
    _rect(gr, sx0 + 5, sy0 + 3, sx0 + 6, sy0 + 16, 'mo2')
    _rect(gr, sx0 + 2, sy0 + 7, sx0 + 9, sy0 + 8, 'mo2')
    _px(gr, sx0 + 5, sy0 + 3, 'mo3')
    return gr


def _recolor(gr, mapping):
    names = {idx(k): v for k, v in mapping.items()}
    return [[idx(names[c]) if c in names else c for c in row] for row in gr]


def captain():
    a, b = _captain(0), _captain(1)
    white = [[idx('W') if c else 0 for c in row] for row in a]
    wind = _recolor(_captain(0, 'wind'), {'st2': 'hp1', 'st3': 'hp2', 'st4': 'hp2', 'st5': 'hp3'})
    return [('capt0', a), ('capt1', b), ('captwhite', white), ('captwind', wind),
            ('captcleave', _captain(0, 'cleave')), ('captrecov', _captain(0, 'recov'))]


def sprites():
    import m11_art
    out = [('mbolt0', m11_art.mbolt(0)), ('mbolt1', m11_art.mbolt(1))]
    kn = knight_frames()
    out += [('knight%d' % i, f) for i, f in enumerate(kn)] + tinted(kn, 'knight')
    out.append(('knightdead', knight_dead()))
    mg = m11_art.mage_frames()
    out += [('mage%d' % i, f) for i, f in enumerate(mg)] + tinted(mg, 'mage')
    out.append(('magedead', m11_art.mage_dead()))
    return out + captain()
