"""Level 3: the Sunken Ruins (Milestone 7b) - the drowned old city.

Hand-built rooms (same legend as rooms.py), plus water:
  w  still water: Frost freezes a path across it (it melts once she is off it);
     a stone block pushed into it sinks and becomes a stepping stone for good
  ~  rushing water (flowing across)   |  rushing water (flowing down)
     - too fast to freeze or fill; arrows and spells fly over all water
  =  fixed bridge over rushing water
  J  drawbridge, raised: a lever or a block on a plate in the room lowers every
     drawbridge tile in that room
  L  lever (walk into it to pull)   i  puddle   q  broken statue   g  weed

Rooms are drawn with a little canvas helper so the maps stay exact.
"""

NAME = 'The Sunken Ruins'
MUSIC = 'ruins'                        # its tune (music.py)
STORY = 2
THEME = 'ruins'
MIN_W, MIN_H = 20, 11
ENEMY_KINDS = ['skel', 'rat', 'archer', 'guardian', 'lurker']


def LEVEL_SPRITES():
    import m7_art
    return m7_art.sprites()
RESPAWN = 540
START_ROOM = 0

PALETTE = {
    # stone: wet slate, blue-green;  floor: grey-blue slabs;  moss: sea-green weed
    'st0': '#0a1117', 'st1': '#131e27', 'st2': '#1c2c38', 'st3': '#2a3f4e',
    'st4': '#3b5666', 'st5': '#547282', 'st6': '#7595a3',
    'fl0': '#0b1015', 'fl1': '#141c23', 'fl2': '#1d2832', 'fl3': '#283541',
    'fl4': '#364553', 'fl5': '#465665',
    'mo1': '#0e2823', 'mo2': '#153d34', 'mo3': '#1d5646',
}


class Room:
    def __init__(self, w, h, faces=None):
        self.w, self.h = w, h
        self.g = [['#'] * w for _ in range(h)]
        for y in range(2, h - 1):
            for x in range(2, w - 2):
                self.g[y][x] = '.'
        if faces:                                   # decorations along the top face row
            for x, c in faces.items():
                self.g[1][x] = c

    def put(self, x, y, c):
        self.g[y][x] = c

    def rect(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.g[y][x] = c

    def many(self, c, pts):
        for (x, y) in pts:
            self.g[y][x] = c

    def left(self, y):
        self.g[y][0], self.g[y][1] = 'E', '.'

    def right(self, y):
        self.g[y][self.w - 1], self.g[y][self.w - 2] = 'E', '.'

    def bottom(self, x):
        self.g[self.h - 1][x] = 'E'

    def top(self, x, c='D'):
        self.g[1][x] = c

    def rows(self):
        return [''.join(r) for r in self.g]


def faces(w, every=7, start=3):
    d = {}
    marks = 'TcTx'
    for i, x in enumerate(range(start, w - 3, every)):
        d[x] = marks[i % len(marks)]
    return d


ROOMS = []


def add(name, world, room, exits, spawns=(), pickups=()):
    ROOMS.append({'name': name, 'world': world, 'map': room.rows(), 'exits': list(exits),
                  'spawns': list(spawns), 'pickups': list(pickups)})


# ---------------------------------------------------------------- 0 Flooded Stair
r = Room(22, 12, faces(22, 5, 2))
r.many('P', [(4, 3), (9, 3), (14, 3), (4, 9), (9, 9), (14, 9)])
r.many('i', [(6, 2), (12, 4), (17, 7), (3, 6), (11, 10), (18, 3)])
r.many('g', [(16, 9), (7, 7)])
r.many('r', [(18, 10)])
r.put(5, 6, '@')
r.put(17, 5, 'A')
r.right(6)
add('Flooded Stair', (0, 16), r, [((21, 6), 1, (2, 3), 'right')])

# ---------------------------------------------------------------- 1 Canal Walk
r = Room(32, 14, faces(32, 7, 2))
r.left(3)
r.rect(2, 6, 29, 7, 'w')                           # the canal: only Frost crosses it
r.many('P', [(8, 3), (20, 3), (8, 10), (20, 10)])
r.many('i', [(5, 4), (14, 2), (25, 4), (12, 9), (27, 11)])
r.many('g', [(16, 5), (6, 8), (23, 8)])
r.many('U', [(28, 2)])
r.right(10)
add('Canal Walk', (24, 15), r, [((0, 3), 0, (20, 6), 'left'), ((31, 10), 2, (2, 10), 'right')],
    spawns=[(16, 10, 'archer'), (25, 9, 'guardian'), (18, 7, 'lurker')],
    pickups=[((28, 12), 'potion')])

# ---------------------------------------------------------------- 2 Fallen Colonnade
r = Room(28, 16, faces(28, 6, 4))
r.left(10)
r.rect(14, 2, 14, 14, 'w')                         # a channel, top to bottom
r.put(13, 10, 'B')                                 # ...and a block beside it
r.many('P', [(4, 4), (8, 4), (4, 13), (8, 13), (18, 4), (22, 4), (18, 13), (22, 13)])
r.many('r', [(10, 3), (6, 7), (24, 9), (20, 8)])
r.many('i', [(11, 12), (17, 10), (24, 3)])
r.top(7)
r.right(6)
add('Fallen Colonnade', (58, 14), r,
    [((0, 10), 1, (29, 10), 'left'), ((7, 1), 4, (10, 9), 'up'), ((27, 6), 3, (2, 6), 'right')],
    spawns=[(20, 10, 'guardian'), (14, 4, 'lurker'), (6, 10, 'rat')],
    pickups=[((25, 14), 'arrows')])

# ---------------------------------------------------------------- 4 Drowned Shrine (above 2)
r4 = Room(20, 12, faces(20, 5, 3))
r4.put(10, 3, 'A')
r4.rect(13, 6, 17, 8, 'w')                         # a still pool
r4.many('q', [(3, 3), (17, 3)])
r4.many('i', [(5, 7), (8, 9), (12, 4)])
r4.many('g', [(15, 9), (4, 9)])
r4.bottom(10)

# ---------------------------------------------------------------- 3 Sluice Hall
r = Room(30, 16, faces(30, 6, 3))
r.left(6)
r.rect(14, 2, 15, 14, '|')                         # the sluice: far too fast
r.put(14, 8, 'J')
r.put(15, 8, 'J')
r.put(11, 4, 'L')                                  # its lever
r.many('P', [(5, 4), (5, 12), (22, 4), (22, 12)])
r.many('i', [(8, 10), (19, 6), (25, 11), (9, 3)])
r.many('r', [(26, 3), (3, 13)])
r.right(8)
add('Sluice Hall', (88, 14), r, [((0, 6), 2, (25, 6), 'left'), ((29, 8), 5, (2, 8), 'right')],
    spawns=[(22, 7, 'archer'), (25, 12, 'guardian'), (15, 12, 'lurker')],
    pickups=[((3, 2), 'mana')])

add('Drowned Shrine', (62, 1), r4, [((10, 11), 2, (7, 2), 'down')],
    spawns=[(6, 5), (15, 7, 'lurker')],
    pickups=[((16, 3), 'key'), ((4, 3), 'gold')])

# ---------------------------------------------------------------- 5 Great Cistern
r = Room(32, 20, faces(32, 8, 4))
r.left(8)
r.rect(8, 5, 23, 15, 'w')                          # the cistern
r.rect(14, 9, 17, 11, '.')                         # its island
r.put(16, 10, 'q')
r.many('P', [(4, 3), (27, 3)])
r.many('i', [(6, 12), (25, 7), (12, 16), (20, 3)])
r.many('g', [(26, 12), (5, 5)])
r.top(16)
r.rect(2, 17, 29, 18, '#')                         # the way down, behind a gate (key)
r.put(20, 17, 'G')
r.put(20, 18, '.')
r.bottom(20)
add('Great Cistern', (120, 12), r,
    [((0, 8), 3, (28, 8), 'left'), ((16, 1), 6, (13, 11), 'up'), ((20, 19), 8, (24, 2), 'down')],
    spawns=[(26, 5, 'archer'), (27, 15, 'guardian'), (12, 8, 'lurker')],
    pickups=[((15, 10), 'tome:3'), ((9, 3), 'gold')])

# ---------------------------------------------------------------- 6 Library of Tides (above 5)
r = Room(26, 13, faces(26, 6, 2))
r.top(5, 'H')                                      # a crack that is more than a crack
r.rect(9, 5, 16, 6, 'w')
r.many('U', [(3, 3), (22, 3), (22, 10)])
r.many('q', [(4, 8), (21, 6)])
r.many('i', [(12, 9), (7, 4), (18, 10)])
r.bottom(13)
add('Library of Tides', (123, -2), r, [((13, 12), 5, (16, 2), 'down'), ((5, 1), 11, (10, 8), 'up')],
    spawns=[(8, 9, 'guardian'), (19, 4, 'archer'), (12, 6, 'lurker')],
    pickups=[((3, 10), 'arrows'), ((20, 2), 'potion')])

# ---------------------------------------------------------------- 7 Bathhouse (below 9)
r = Room(28, 16, faces(28, 6, 3))
r.top(8)
r.rect(5, 5, 22, 13, 'w')                          # the great bath
r.rect(7, 7, 8, 8, '.')                            # two islands, a brazier on each
r.put(7, 7, 'Y')
r.rect(19, 10, 20, 11, '.')
r.put(20, 11, 'Y')
r.many('P', [(3, 4), (24, 4), (3, 13), (24, 13)])
r.many('i', [(4, 9), (14, 3), (12, 14)])
r.rect(25, 2, 25, 14, '#')
r.put(25, 9, 'Z')                                  # opens when both braziers burn
r.right(9)
add('Bathhouse', (80, 55), r, [((8, 1), 9, (14, 16), 'up'), ((27, 9), 10, (2, 5), 'right')],
    spawns=[(4, 3, 'guardian'), (23, 14, 'archer'), (14, 10, 'lurker')],
    pickups=[((23, 3), 'mana')])

# ---------------------------------------------------------------- 8 Tide Gate (below 5)
r = Room(30, 14, faces(30, 6, 3))
r.top(24)
r.rect(14, 2, 15, 12, '|')
r.put(14, 7, 'J')
r.put(15, 7, 'J')
r.put(21, 7, 'B')                                  # push it onto the plate
r.put(23, 12, 'O')                                 # (on the bottom row: a block
                                                   # pushed down can always reach it)
r.many('P', [(18, 11), (27, 11), (5, 3), (5, 11)])
r.many('i', [(26, 5), (19, 8), (8, 7), (10, 3)])
r.many('r', [(11, 11)])
r.left(7)
add('Tide Gate', (120, 36), r, [((24, 1), 5, (20, 18), 'up'), ((0, 7), 9, (29, 8), 'left')],
    spawns=[(21, 11, 'guardian'), (7, 4, 'archer'), (14, 10, 'lurker')],
    pickups=[((3, 12), 'gold')])

# ---------------------------------------------------------------- 9 Temple Nave
r = Room(32, 18, faces(32, 5, 3))
r.right(8)
r.put(16, 4, 'A')
for x in (6, 11, 20, 25):
    r.put(x, 6, 'P')
    r.put(x, 12, 'P')
r.many('q', [(3, 3), (28, 3)])
r.rect(13, 13, 18, 15, 'w')                        # a font, sunk into the floor
r.many('i', [(9, 9), (22, 9), (15, 8), (4, 14)])
r.many('g', [(26, 15), (5, 10)])
r.left(9)
r.bottom(14)
add('Temple Nave', (86, 34), r,
    [((31, 8), 8, (2, 7), 'right'), ((0, 9), 12, (28, 8), 'left'), ((14, 17), 7, (8, 2), 'down')],
    spawns=[(10, 9, 'guardian'), (22, 9), (15, 14, 'lurker')],
    pickups=[((3, 15), 'potion')])

# ---------------------------------------------------------------- 10 Treasury (right of 7)
r = Room(18, 11, faces(18, 5, 3))
r.left(5)
r.many('U', [(3, 2), (14, 2), (14, 8)])
r.many('i', [(8, 8), (11, 3)])
add('Treasury', (110, 58), r, [((0, 5), 7, (26, 9), 'left')],
    pickups=[((12, 5), 'equip:3'), ((14, 5), 'gold'), ((7, 3), 'potion')])

# ---------------------------------------------------------------- 11 Hidden Archive (above 6)
r = Room(20, 11, faces(20, 6, 2))
r.many('U', [(3, 2), (16, 2), (3, 8), (16, 8)])
r.many('q', [(10, 3)])
r.bottom(10)
r.put(10, 9, '.')
add('Hidden Archive', (126, -13), r, [((10, 10), 6, (5, 2), 'down')],
    pickups=[((6, 4), 'gold'), ((13, 4), 'mana'), ((10, 6), 'potion')])

# ---------------------------------------------------------------- 12 Hall of Kings
r = Room(30, 16, faces(30, 4, 3))
r.right(8)
r.rect(13, 2, 14, 14, 'w')                         # the kings' moat: two wide
r.put(18, 8, 'B')                                  # two blocks: one sinks, the next
r.put(18, 5, 'B')                                  # rides over it and sinks too
for x in (4, 8, 21, 25):
    r.put(x, 3, 'q')
    r.put(x, 13, 'q')
r.many('i', [(23, 7), (6, 9), (10, 12), (27, 11)])
r.left(8)
r.bottom(6)
add('Hall of Kings', (54, 34), r,
    [((29, 8), 9, (2, 9), 'right'), ((0, 8), 13, (25, 4), 'left'), ((6, 15), 15, (12, 2), 'down')],
    spawns=[(22, 5, 'guardian'), (6, 6, 'archer'), (13, 12, 'lurker')],
    pickups=[((3, 14), 'arrows')])

# ---------------------------------------------------------------- 13 Gatehouse
r = Room(28, 18, faces(28, 6, 3))
r.right(4)
r.rect(2, 9, 25, 10, '~')                          # the moat runs across
r.put(8, 9, 'J')
r.put(8, 10, 'J')
r.rect(17, 2, 22, 7, 'w')                          # a still pool; the lever on its rock
r.rect(19, 4, 20, 5, '.')
r.put(20, 4, 'L')
r.many('P', [(4, 4), (12, 4), (4, 14), (12, 14), (20, 14)])
r.many('i', [(14, 6), (24, 15), (9, 13)])
r.bottom(8)
add('Gatehouse', (24, 34), r, [((27, 4), 12, (2, 8), 'right'), ((8, 17), 14, (10, 2), 'down')],
    spawns=[(10, 6, 'guardian'), (16, 14, 'archer'), (14, 10, 'lurker')],
    pickups=[((24, 6), 'mana')])

# ---------------------------------------------------------------- 14 The Deep Steps
r = Room(20, 11, faces(20, 5, 2))
r.top(10)
r.put(10, 6, 'v')
r.many('P', [(5, 4), (15, 4), (5, 8), (15, 8)])
r.many('i', [(8, 8), (13, 3)])
add('The Deep Steps', (30, 54), r, [((10, 1), 13, (8, 16), 'up')],
    pickups=[((3, 8), 'potion')])

# ---------------------------------------------------------------- 15 Sunken Garden (below 12)
r = Room(24, 13, faces(24, 5, 3))
r.top(12)
r.rect(6, 6, 17, 10, 'w')                          # a drowned garden pool
r.rect(10, 8, 13, 8, '.')
r.many('g', [(3, 4), (20, 9), (5, 11), (18, 3)])
r.many('i', [(9, 3), (15, 4), (20, 11)])
add('Sunken Garden', (56, 53), r, [((12, 1), 12, (6, 14), 'up')],
    spawns=[(4, 8, 'rat'), (8, 7, 'lurker')],
    pickups=[((11, 8), 'gold'), ((12, 8), 'mana'), ((3, 10), 'arrows')])

# ROOMS were appended in drawing order; put them in index order
_order = ['Flooded Stair', 'Canal Walk', 'Fallen Colonnade', 'Sluice Hall', 'Drowned Shrine',
          'Great Cistern', 'Library of Tides', 'Bathhouse', 'Tide Gate', 'Temple Nave', 'Treasury',
          'Hidden Archive', 'Hall of Kings', 'Gatehouse', 'The Deep Steps', 'Sunken Garden']
ROOMS.sort(key=lambda rm: _order.index(rm['name']))
