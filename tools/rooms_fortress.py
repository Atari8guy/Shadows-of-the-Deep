"""Level 8: the Obsidian Fortress (Milestone 12).

The Shadow Sorcerer's stronghold: halls of black glass and grey flags, hung with
crimson.  A gauntlet of everything Kira has learned, and two new dangers.
Legend (rooms.py's, plus):
  a      an arrow slit: in a wall face it shoots down at the floor; in the side
         of a wall it shoots across.  They loose on a beat (a Shield turns arrows)
  ^      a spike floor: step on it and, a moment later, the spikes in the room
         rise (then sink again for a while)
  : ;    force barriers, crimson standing and violet down; K the crystal switch
         that swaps them (walk into it or shoot it)
Obsidian Knights raise their shields once struck: hit them as they swing, or
from the side.  The Knight Captain guards the way to the Throne.
"""
from roomkit import Room

NAME = 'The Obsidian Fortress'
MUSIC = 'fortress'
STORY = 7
THEME = 'fortress'
MIN_W, MIN_H = 20, 11
ENEMY_KINDS = ['skel', 'rat', 'archer', 'knight', 'mage']
ENEMY_STATS = {
    'skel':   dict(hp=16, dmg=10, spdw=0, spdf=0xC8, wind=20, strk=8, cool=34),
    'archer': dict(hp=10, dmg=8, spdw=0, spdf=0x90, wind=24, strk=1, cool=52),
}
RESPAWN = 600
START_ROOM = 0
OVERLAY = 'lvl_fortress.s'
XSPRITE = 'mbolt0'


def LEVEL_SPRITES():
    import m12_art
    return m12_art.sprites()


PALETTE = {
    # stone: black glass;  floor: cold grey flags;  'moss': a restrained crimson
    'st0': '#08080a', 'st1': '#111114', 'st2': '#1c1c22', 'st3': '#2a2a32',
    'st4': '#3c3c46', 'st5': '#56565f', 'st6': '#72727c',
    'fl0': '#121214', 'fl1': '#1e1e22', 'fl2': '#2a2a2e', 'fl3': '#36363b',
    'fl4': '#46464c', 'fl5': '#58585f',
    'mo1': '#4a0c12', 'mo2': '#8c1620', 'mo3': '#d0303a',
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


# 0 Gatehouse ----------------------------------------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.put(5, 6, '@')
r.put(15, 4, 'A')
r.many('P', [(4, 3), (10, 3), (4, 9), (10, 9)])
r.many('q', [(18, 3), (18, 9)])
r.many('m', [(7, 5), (14, 8)])
r.right(6)
add(0, 'Gatehouse', W(0, 0), r, [((21, 6), 1, (2, 6), 'right')], pickups=[((17, 6), 'potion')])

# 1 Outer Bailey: the first slits, the first knight -----------------------------------
r = Room(26, 13, faces(26, 6, 3))
r.left(6)
r.right(6)
r.many('a', [(8, 1), (14, 1), (20, 1)])
r.many('P', [(11, 4), (17, 4), (11, 9), (17, 9)])
r.many('m', [(5, 4), (22, 9)])
add(1, 'Outer Bailey', W(1, 0), r, [((0, 6), 0, (19, 6), 'left'), ((25, 6), 2, (2, 5), 'right')],
    spawns=[(16, 6, 'knight'), (21, 9, 'skel')], pickups=[((3, 10), 'arrows')])

# 2 Arrow Gallery: lanes of arrows, on a beat ---------------------------------------------
r = Room(30, 11)
r.left(5)
r.right(5)
r.many('a', [(5, 1), (9, 1), (13, 1), (17, 1), (21, 1), (25, 1)])
r.many('T', [(7, 1), (19, 1)])
r.many('c', [(11, 1), (23, 1)])
r.many('q', [(3, 8), (27, 2)])
r.many('m', [(10, 7), (20, 3)])
add(2, 'Arrow Gallery', W(2, 0), r, [((0, 5), 1, (23, 6), 'left'), ((29, 5), 3, (2, 6), 'right')],
    spawns=[(26, 8, 'archer')], pickups=[((15, 9), 'mana')])

# 3 Barbican: one switch, two barriers - down, or into the vault ------------------------
r = Room(26, 14, faces(26, 6, 3))
r.left(6)
r.rect(2, 10, 23, 10, '#')                  # the way down, behind crimson
r.put(20, 10, ':')
r.bottom(20)
r.rect(20, 11, 20, 12, '.')
r.rect(22, 2, 22, 9, '#')                   # the vault's door, behind violet (down)
r.put(22, 6, ';')
r.right(6)
r.put(12, 10, 'K')                   # set in the wall: struck from either side
r.many('q', [(12, 3), (17, 7)])
r.many('m', [(9, 7), (14, 12)])
add(3, 'Barbican', W(3, 0), r,
    [((0, 6), 2, (27, 5), 'left'), ((25, 6), 9, (2, 6), 'right'), ((20, 13), 4, (20, 2), 'down')],
    spawns=[(15, 5, 'mage'), (10, 8, 'knight')], pickups=[((22, 12), 'arrows')])

# 9 Brazier Vault (optional): light both, and the inner vault opens ----------------------
r = Room(24, 13, faces(24, 5, 2))
r.left(6)
r.many('Y', [(5, 3), (18, 3)])
r.rect(2, 8, 21, 8, '#')
r.put(12, 8, 'Z')
r.many('P', [(8, 5), (15, 5)])
r.many('q', [(3, 10), (20, 10)])
add(9, 'Brazier Vault', W(4, 0), r, [((0, 6), 3, (23, 6), 'left')],
    spawns=[(16, 6, 'archer')], pickups=[((8, 10), 'mana'), ((12, 11), 'gold'), ((16, 10), 'potion')])

# 4 Spike Court: spike floors, and a moment's warning ------------------------------------
r = Room(28, 16, faces(28, 6, 3))
r.top(20)
r.left(7)
r.right(7)
r.bottom(14)
r.rect(8, 2, 12, 14, '^')                   # a band to cross going west
r.rect(13, 10, 25, 13, '^')                 # and one before the way down
r.many('P', [(17, 5), (23, 5)])
r.many('q', [(3, 3), (3, 12)])
add(4, 'Spike Court', W(3, 1), r,
    [((20, 1), 3, (20, 12), 'up'), ((0, 7), 5, (25, 7), 'left'), ((27, 7), 12, (2, 7), 'right'),
     ((14, 15), 11, (14, 2), 'down')],
    spawns=[(21, 7, 'knight'), (4, 8, 'rat')], pickups=[((25, 3), 'potion')])

# 12 Treasury (optional): a block for the plate, and the Heart of Stone -------------------
r = Room(24, 13, faces(24, 5, 2))
r.left(7)
r.rect(16, 2, 16, 11, '#')
r.put(16, 7, 'Z')
r.put(8, 5, 'B')
r.put(8, 9, 'O')
r.many('^', [(10, 8), (10, 9), (10, 10), (11, 8), (11, 9), (11, 10)])
r.many('q', [(3, 3), (13, 3)])
add(12, 'Treasury', W(4, 1), r, [((0, 7), 4, (25, 7), 'left')],
    spawns=[(12, 5, 'knight')], pickups=[((20, 5), 'equip:3'), ((20, 9), 'gold')])

# 5 Great Hall --------------------------------------------------------------------------
r = Room(28, 16, faces(28, 6, 3))
r.right(7)
r.left(7)
r.many('P', [(6, 4), (12, 4), (18, 4), (6, 11), (12, 11), (18, 11)])
r.many('q', [(24, 3), (24, 12)])
r.many('m', [(9, 8), (21, 9)])
add(5, 'Great Hall', W(2, 1), r, [((27, 7), 4, (2, 7), 'right'), ((0, 7), 6, (23, 7), 'left')],
    spawns=[(10, 7, 'knight'), (17, 9, 'knight'), (14, 3, 'archer')], pickups=[((3, 13), 'potion')])

# 6 Moat Hall: freeze it, or push the block in - under the slits --------------------------
r = Room(26, 14, faces(26, 6, 3))
r.right(7)
r.left(7)
r.rect(12, 2, 12, 12, 'w')
r.many('a', [(10, 1), (14, 1)])
r.put(15, 7, 'B')
r.many('q', [(4, 3), (20, 11)])
r.many('m', [(7, 10), (18, 4)])
add(6, 'Moat Hall', W(1, 1), r, [((25, 7), 5, (2, 7), 'right'), ((0, 7), 7, (19, 6), 'left')],
    spawns=[(6, 4, 'archer'), (19, 10, 'skel')], pickups=[((3, 11), 'arrows')])

# 7 Chapel ---------------------------------------------------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.right(6)
r.bottom(11)
r.put(11, 4, 'A')
r.many('q', [(5, 3), (17, 3)])
r.many('P', [(5, 7), (17, 7)])
add(7, 'Chapel', W(0, 1), r, [((21, 6), 6, (2, 7), 'right'), ((11, 11), 8, (11, 2), 'down')],
    pickups=[((8, 8), 'mana'), ((14, 8), 'potion')])

# 8 Armoury: the gate key, behind crimson; the switch beyond the spikes ---------------------
r = Room(26, 14, faces(26, 6, 3))
r.top(11)
r.rect(2, 8, 23, 8, '#')
r.put(19, 8, ':')
r.rect(4, 3, 8, 6, '^')                     # the switch stands in a spike floor
r.put(6, 4, 'K')
r.many('X', [(14, 3), (15, 3), (2, 12)])
r.many('u', [(23, 3), (23, 12)])
add(8, 'Armoury', W(0, 2), r, [((11, 1), 7, (11, 10), 'up')],
    spawns=[(16, 5, 'knight'), (9, 11, 'skel')], pickups=[((20, 11), 'key'), ((13, 11), 'gold'), ((3, 5), 'arrows')])

# 11 Gauntlet Run: barrier, spikes, crossfire -------------------------------------------------
r = Room(30, 16, faces(30, 6, 3))
r.top(14)
r.rect(2, 6, 27, 6, '#')
r.put(14, 6, ':')
r.put(20, 6, 'K')                   # set in the wall: struck from either side
r.rect(2, 8, 27, 11, '^')
r.many('a', [(1, 9), (28, 10)])             # slits in the side walls, across the spikes
r.left(13)
r.many('q', [(4, 3), (27, 14)])
add(11, 'Gauntlet Run', W(3, 2), r, [((14, 1), 4, (14, 14), 'up'), ((0, 13), 10, (25, 7), 'left')],
    spawns=[(8, 13, 'archer'), (20, 13, 'knight')], pickups=[((26, 3), 'mana'), ((3, 14), 'potion')])

# 10 Barracks ---------------------------------------------------------------------------------
r = Room(28, 14, faces(28, 6, 3))
r.right(7)
r.left(7)
r.many('X', [(4, 3), (5, 3), (4, 11), (5, 11), (22, 3), (23, 3), (22, 11), (23, 11)])
r.many('u', [(13, 3), (14, 11)])
add(10, 'Barracks', W(2, 2), r, [((27, 7), 11, (2, 13), 'right'), ((0, 7), 13, (21, 7), 'left')],
    spawns=[(10, 5, 'knight'), (17, 9, 'knight'), (21, 6, 'mage')], pickups=[((13, 7), 'potion')])

# 13 Captain's Gate: the armoury's key -----------------------------------------------------------
r = Room(24, 14, faces(24, 5, 2))
r.right(7)
r.many('a', [(7, 1), (17, 1)])
r.rect(2, 10, 21, 10, '#')
r.put(12, 10, 'G')
r.bottom(12)
r.many('q', [(4, 12), (20, 12)])
r.many('m', [(9, 5), (15, 8)])
add(13, "Captain's Gate", W(1, 2), r, [((23, 7), 10, (2, 7), 'right'), ((12, 13), 14, (15, 2), 'down')],
    spawns=[(8, 6, 'knight'), (16, 4, 'mage')], pickups=[((3, 3), 'arrows')])

# 14 Captain's Hall: the Knight Captain and his guard ------------------------------------------------
r = Room(30, 18, faces(30, 5, 6))
r.top(15)
r.rect(2, 2, 3, 16, '#')
r.put(2, 12, '.')
r.put(3, 12, 'Z')
r.left(12)
r.many('P', [(8, 5), (22, 5), (8, 13), (22, 13)])
r.many('q', [(5, 3), (26, 3)])
add(14, "Captain's Hall", W(1, 3), r, [((15, 1), 13, (12, 12), 'up'), ((0, 12), 15, (17, 6), 'left')],
    spawns=[(10, 9, 'knight'), (20, 9, 'knight')], pickups=[((26, 15), 'mana'), ((5, 15), 'potion')])

# 15 The Descent ---------------------------------------------------------------------------------------
r = Room(20, 11, faces(20, 5, 2))
r.right(6)
r.put(8, 5, 'v')
r.many('P', [(4, 3), (12, 3), (4, 8), (12, 8)])
add(15, 'The Descent', W(0, 3), r, [((19, 6), 14, (2, 12), 'right')],
    pickups=[((15, 8), 'potion')])

assert all(ROOMS), [i for i, r_ in enumerate(ROOMS) if not r_]

# the Knight Captain: his shield turns every blow but those struck after he swings
BOSS_ROOM_I = 14
BOSS = dict(room=BOSS_ROOM_I, pos=(15, 9), sprite='capt', minion='knight', hp=100)
