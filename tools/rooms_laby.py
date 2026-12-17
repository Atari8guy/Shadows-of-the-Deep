"""Level 7: the Sorcerer's Labyrinth (Milestone 11).

Enchanted passages of purple slate, cut with glowing runes.  Legend (rooms.py's,
plus):
  1 2 3  teleport pads, in pairs: step on one and appear on its twin (the same
         number, in the same room)
  :      a cyan force barrier, standing      ;  a magenta barrier, down
  K      a crystal switch: walk into it or shoot it, and every barrier in the
         room swaps (the standing ones drop, the dropped ones rise)
  &      a wall that isn't really there: you can walk through it, and Reveal
         shows it for what it is
Shadow Spirits drift through walls; Dark Mages blink away when Kira comes near.
"""
from roomkit import Room

NAME = "The Sorcerer's Labyrinth"
MUSIC = 'laby'
STORY = 6
THEME = 'laby'
MIN_W, MIN_H = 20, 11
ENEMY_KINDS = ['skel', 'rat', 'archer', 'mage', 'spirit']
RESPAWN = 600
START_ROOM = 0
OVERLAY = 'lvl_laby.s'
XSPRITE = 'mbolt0'


def LEVEL_SPRITES():
    import m11_art
    return m11_art.sprites()


PALETTE = {
    # stone: purple slate;  floor: grey-violet slate;  'moss': the runes' cyan
    'st0': '#0e0b16', 'st1': '#1a1626', 'st2': '#28223a', 'st3': '#3a3450',
    'st4': '#4e4668', 'st5': '#665c84', 'st6': '#8076a2',
    'fl0': '#0e0e16', 'fl1': '#1a1a26', 'fl2': '#262636', 'fl3': '#323246',
    'fl4': '#40405a', 'fl5': '#50506e',
    'mo1': '#126c86', 'mo2': '#30c8e0', 'mo3': '#a0f8ff',
}


def faces(w, every=6, start=3):
    d = {}
    marks = 'TcTx'
    for i, x in enumerate(range(start, w - 3, every)):
        d[x] = marks[i % len(marks)]
    return d


ROOMS = [None] * 16


def W(col, row):
    return (col * 32, row * 20)


def add(i, name, world, room, exits, spawns=(), pickups=()):
    ROOMS[i] = {'name': name, 'world': world, 'map': room.rows(), 'exits': list(exits),
                'spawns': list(spawns), 'pickups': list(pickups)}


# 0 Labyrinth Gate -----------------------------------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.put(5, 6, '@')
r.put(16, 4, 'A')
r.many('P', [(4, 3), (10, 3), (4, 9), (10, 9)])
r.many('q', [(18, 9), (13, 6)])
r.many('m', [(7, 5), (16, 8)])
r.right(6)
add(0, 'Labyrinth Gate', W(0, 0), r, [((21, 6), 1, (2, 6), 'right')])

# 1 Hall of Runes -------------------------------------------------------------------
r = Room(26, 13, faces(26, 6, 3))
r.left(6)
r.right(6)
r.many('P', [(7, 3), (13, 3), (19, 3), (7, 9), (13, 9), (19, 9)])
r.many('m', [(10, 6), (16, 5), (22, 7)])
add(1, 'Hall of Runes', W(1, 0), r, [((0, 6), 0, (19, 6), 'left'), ((25, 6), 2, (2, 6), 'right')],
    spawns=[(18, 6, 'mage'), (10, 10, 'spirit')], pickups=[((3, 10), 'mana')])

# 2 Twin Circles: a wall with no door, and a pair of pads ----------------------------
r = Room(26, 13, faces(26, 6, 3))
r.left(6)
r.right(6)
r.rect(12, 1, 13, 11, '#')
r.put(8, 6, '1')
r.put(17, 6, '1')
r.many('q', [(4, 3), (21, 9)])
r.many('m', [(6, 9), (19, 3)])
add(2, 'Twin Circles', W(2, 0), r, [((0, 6), 1, (23, 6), 'left'), ((25, 6), 3, (2, 7), 'right')],
    spawns=[(20, 9, 'spirit')])

# 3 Prism of Force: the first barriers ------------------------------------------------
r = Room(26, 14, faces(26, 6, 3))
r.left(7)
r.rect(2, 10, 23, 11, '#')
r.put(20, 10, ':')
r.put(20, 11, '.')
r.bottom(20)
r.put(6, 4, 'K')
r.many('q', [(12, 3), (17, 6)])
r.many('m', [(9, 7), (14, 12)])
add(3, 'Prism of Force', W(3, 0), r, [((0, 7), 2, (23, 6), 'left'), ((20, 13), 4, (20, 2), 'down')],
    spawns=[(16, 4, 'mage')], pickups=[((22, 12), 'arrows')])

# 4 Hub of Echoing Steps -----------------------------------------------------------------
r = Room(28, 16, faces(28, 6, 3))
r.top(20)
r.left(7)
r.right(7)
r.bottom(14)
r.many('P', [(7, 4), (14, 4), (7, 11), (21, 11)])
r.many('q', [(3, 13), (24, 2)])
r.many('m', [(11, 8), (18, 9)])
add(4, 'Hub of Echoing Steps', W(3, 1), r,
    [((20, 1), 3, (20, 12), 'up'), ((0, 7), 7, (25, 7), 'left'), ((27, 7), 5, (2, 6), 'right'),
     ((14, 15), 8, (14, 2), 'down')],
    spawns=[(17, 6, 'spirit'), (9, 10, 'rat')], pickups=[((3, 3), 'potion')])

# 5 Hall of False Stone: a wall that isn't there -----------------------------------------
r = Room(26, 13, faces(26, 6, 3))
r.left(6)
r.rect(16, 1, 18, 11, '#')
r.rect(16, 6, 18, 6, '&')
r.top(21)
r.many('q', [(4, 3), (12, 9), (21, 9)])
r.many('m', [(8, 5), (20, 4)])
add(5, 'Hall of False Stone', W(4, 1), r, [((0, 6), 4, (25, 7), 'left'), ((21, 1), 6, (18, 11), 'up')],
    spawns=[(9, 8, 'mage')], pickups=[((3, 10), 'mana')])

# 6 Hidden Study: the gate key ---------------------------------------------------------------
r = Room(24, 13, faces(24, 5, 2))
r.bottom(18)
r.many('P', [(6, 4), (12, 4), (6, 9)])
r.many('q', [(3, 2), (20, 2)])
add(6, 'Hidden Study', W(4, 0), r, [((18, 12), 5, (21, 2), 'down')],
    spawns=[(12, 7, 'mage')], pickups=[((3, 6), 'key'), ((20, 6), 'gold'), ((14, 10), 'potion')])

# 7 Spirit Gallery: walls are no bar to them ---------------------------------------------------
r = Room(28, 14, faces(28, 6, 3))
r.right(7)
r.left(7)
r.bottom(14)
r.rect(10, 2, 10, 9, '#')
r.rect(19, 2, 19, 9, '#')
r.many('q', [(4, 3), (13, 3), (23, 3)])
r.many('m', [(6, 11), (21, 11)])
add(7, 'Spirit Gallery', W(2, 1), r,
    [((27, 7), 4, (2, 7), 'right'), ((0, 7), 10, (25, 7), 'left'), ((14, 13), 9, (14, 2), 'down')],
    spawns=[(5, 5, 'spirit'), (14, 5, 'spirit'), (23, 7, 'mage')])

# 10 Teleport Maze: four sealed cells and three pairs of pads ------------------------------------
r = Room(28, 16, faces(28, 6, 3))
r.right(7)
r.left(12)
r.rect(10, 1, 11, 14, '#')              # cell walls
r.rect(19, 1, 20, 14, '#')
r.rect(2, 7, 9, 9, '#')
r.put(23, 10, '1')                      # east (the way in) -> middle
r.put(15, 12, '1')
r.put(15, 3, '2')                       # middle -> north-west
r.put(6, 3, '2')
r.put(3, 5, '3')                        # north-west -> south-west (the way out)
r.put(6, 12, '3')
r.many('q', [(25, 3), (17, 8), (8, 5)])
r.many('m', [(22, 13), (13, 7), (4, 13)])
add(10, 'Teleport Maze', W(1, 1), r, [((27, 7), 7, (2, 7), 'right'), ((0, 12), 11, (17, 6), 'left')],
    spawns=[(13, 9, 'spirit'), (4, 11, 'mage')], pickups=[((17, 2), 'gold')])

# 11 Shrine of Stars --------------------------------------------------------------------------------
r = Room(20, 11, faces(20, 5, 2))
r.right(6)
r.put(10, 4, 'A')
r.many('q', [(4, 3), (15, 3), (4, 8), (15, 8)])
add(11, 'Shrine of Stars', W(0, 1), r, [((19, 6), 10, (2, 12), 'right')],
    pickups=[((7, 7), 'mana'), ((13, 7), 'potion')])

# 8 Switchback: flip, cross, flip again --------------------------------------------------------------
r = Room(28, 12, faces(28, 6, 3))
r.top(14)
r.rect(2, 5, 25, 5, '#')
r.put(14, 5, ':')
r.put(20, 3, 'K')
r.put(22, 9, 'K')
r.left(8)
r.rect(3, 6, 4, 10, '#')
r.put(3, 8, ';')
r.put(4, 8, ';')
r.right(8)
r.many('q', [(5, 3), (9, 9)])
r.many('m', [(11, 3), (17, 7)])
add(8, 'Switchback', W(3, 2), r,
    [((14, 1), 4, (14, 14), 'up'), ((0, 8), 9, (25, 7), 'left'), ((27, 8), 14, (2, 8), 'right')],
    spawns=[(8, 7, 'mage')], pickups=[((3, 3), 'arrows')])

# 14 Runic Vault (optional): barrier, hidden pad, barrier - and the Runic Sword ------------------------
r = Room(30, 18, faces(30, 6, 3))
r.left(8)
r.put(4, 3, 'K')                        # west: a switch, and the cyan barrier
r.rect(8, 1, 8, 16, '#')
r.put(8, 8, ':')
r.put(11, 3, 'K')                       # middle: a switch (for the way back)
r.rect(15, 12, 19, 12, '#')             # ... and a cell walled off, but for an
r.rect(15, 13, 15, 16, '#')             #     illusion, holding the pad
r.rect(19, 13, 19, 16, '#')
r.put(17, 12, '&')
r.put(17, 15, '1')
r.rect(20, 1, 20, 16, '#')              # east: the pad's twin, a switch,
r.put(24, 14, '1')                      #     and the inner vault behind magenta
r.put(22, 11, 'K')
r.rect(21, 7, 27, 7, '#')
r.put(24, 7, ';')
r.many('q', [(12, 9), (26, 10)])
r.many('m', [(5, 12), (13, 6), (25, 4)])
add(14, 'Runic Vault', W(4, 2), r, [((0, 8), 8, (25, 8), 'left')],
    spawns=[(12, 13, 'mage'), (24, 11, 'spirit'), (25, 4, 'spirit')],
    pickups=[((25, 3), 'equip:6'), ((5, 15), 'mana')])

# 9 Mage Court ------------------------------------------------------------------------------------------
r = Room(28, 14, faces(28, 6, 3))
r.right(7)
r.top(14)
r.left(7)
r.many('P', [(8, 4), (19, 4), (8, 10), (19, 10)])
r.many('q', [(13, 7), (3, 11)])
add(9, 'Mage Court', W(2, 2), r,
    [((27, 7), 8, (2, 8), 'right'), ((14, 1), 7, (14, 12), 'up'), ((0, 7), 13, (21, 7), 'left')],
    spawns=[(10, 7, 'mage'), (18, 7, 'mage'), (14, 11, 'spirit')], pickups=[((24, 11), 'potion')])

# 13 Gate of Runes: the study's key ---------------------------------------------------------------------
r = Room(24, 14, faces(24, 5, 2))
r.right(7)
r.rect(8, 2, 8, 12, '#')
r.put(8, 7, 'G')
r.left(7)
r.many('q', [(12, 3), (18, 11)])
r.many('m', [(14, 6), (4, 8)])
add(13, 'Gate of Runes', W(1, 2), r, [((23, 7), 9, (2, 7), 'right'), ((0, 7), 12, (23, 6), 'left')],
    spawns=[(16, 5, 'mage'), (14, 9, 'spirit')], pickups=[((3, 3), 'arrows')])

# 12 Sorcerer's Approach ----------------------------------------------------------------------------------
r = Room(26, 13, faces(26, 6, 3))
r.right(6)
r.bottom(4)
r.many('P', [(8, 3), (14, 3), (20, 3), (8, 9), (14, 9), (20, 9)])
r.many('m', [(11, 6), (17, 6)])
add(12, "Sorcerer's Approach", W(0, 2), r, [((25, 6), 13, (2, 7), 'right'), ((4, 12), 15, (4, 2), 'down')],
    spawns=[(11, 6, 'spirit'), (18, 6, 'spirit'), (22, 10, 'mage')], pickups=[((3, 3), 'mana')])

# 15 The Descent ---------------------------------------------------------------------------------------------
r = Room(20, 11, faces(20, 5, 2))
r.top(4)
r.put(12, 6, 'v')
r.many('P', [(8, 3), (16, 3), (8, 8), (16, 8)])
add(15, 'The Descent', W(0, 3), r, [((4, 1), 12, (4, 11), 'up')],
    pickups=[((15, 6), 'potion')])

assert all(ROOMS), [i for i, r_ in enumerate(ROOMS) if not r_]
