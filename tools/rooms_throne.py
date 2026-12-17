"""Level 9: the Obsidian Throne (Milestone 13) - the last level.

A short climb through the fortress's heart, its fiercest guards and its last
traps, to the Throne Room and the Shadow Sorcerer.  Behind the throne, once he
falls, the Way Up: its stair ends the game (FINAL).
Legend as the Obsidian Fortress (rooms_fortress.py): a slits, ^ spikes, plus
  n      the Obsidian Throne
"""
from roomkit import Room

NAME = 'The Obsidian Throne'
MUSIC = 'throne'
STORY = 8
THEME = 'fortress'
FINAL = True
MIN_W, MIN_H = 20, 11
ENEMY_KINDS = ['skel', 'rat', 'archer', 'knight']
ENEMY_STATS = {
    'skel':   dict(hp=20, dmg=12, spdw=0, spdf=0xD8, wind=18, strk=8, cool=30),
    'archer': dict(hp=12, dmg=10, spdw=0, spdf=0x90, wind=22, strk=1, cool=46),
    'knight': dict(hp=36, dmg=18, spdw=0, spdf=0xC0, wind=28, strk=10, cool=54),
}
RESPAWN = 600
START_ROOM = 0
OVERLAY = 'lvl_throne.s'
XSPRITE = 'mbolt0'


def LEVEL_SPRITES():
    import m13_art
    return m13_art.sprites()


PALETTE = {
    # the fortress's black glass, colder; its crimson deeper, near the throne
    'st0': '#060609', 'st1': '#0f0f15', 'st2': '#1a1a24', 'st3': '#272734',
    'st4': '#383848', 'st5': '#505062', 'st6': '#6c6c80',
    'fl0': '#0f0f13', 'fl1': '#1a1a20', 'fl2': '#25252c', 'fl3': '#313139',
    'fl4': '#404049', 'fl5': '#52525c',
    'mo1': '#3e0a14', 'mo2': '#7a1224', 'mo3': '#c02a40',
}


def faces(w, every=6, start=3):
    d = {}
    marks = 'TcTx'
    for i, x in enumerate(range(start, w - 3, every)):
        d[x] = marks[i % len(marks)]
    return d


ROOMS = [None] * 8


def W(col, row):
    return (col * 32, row * 20)


def add(i, name, world, room, exits, spawns=(), pickups=()):
    ROOMS[i] = {'name': name, 'world': world, 'map': room.rows(), 'exits': list(exits),
                'spawns': list(spawns), 'pickups': list(pickups)}


# 0 The Winding Stair ------------------------------------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.put(5, 6, '@')
r.put(11, 4, 'A')
r.many('P', [(4, 3), (16, 3), (4, 9), (16, 9)])
r.many('q', [(8, 9), (14, 9)])
r.right(6)
add(0, 'The Winding Stair', W(0, 0), r, [((21, 6), 1, (2, 6), 'right')],
    pickups=[((18, 8), 'potion')])

# 1 Hall of Wards: the last of the knights, under the slits ------------------------------
r = Room(28, 14, faces(28, 6, 3))
r.left(6)
r.right(7)
r.bottom(6)
r.many('a', [(8, 1), (14, 1), (20, 1)])
r.many('P', [(11, 5), (17, 5), (11, 10), (17, 10)])
r.many('q', [(24, 3), (24, 11)])
add(1, 'Hall of Wards', W(1, 0), r,
    [((0, 6), 0, (19, 6), 'left'), ((27, 7), 2, (2, 6), 'right'), ((6, 13), 6, (6, 2), 'down')],
    spawns=[(13, 7, 'knight'), (19, 9, 'knight'), (22, 4, 'archer')], pickups=[((3, 11), 'arrows')])

# 6 The Kings' Hoard (optional): gold in a spike floor -----------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.top(6)
r.rect(9, 3, 16, 9, '^')
r.many('.', [(12, 5), (14, 7), (11, 8)])     # islands, with the gold on them
r.many('X', [(2, 10), (3, 10), (19, 3)])
r.many('q', [(19, 10), (3, 3)])
add(6, "The Kings' Hoard", W(1, 1), r, [((6, 1), 1, (6, 12), 'up')],
    spawns=[(5, 8, 'skel')],
    pickups=[((12, 5), 'gold'), ((14, 7), 'gold'), ((11, 8), 'gold'), ((18, 6), 'potion'), ((4, 6), 'mana')])

# 2 The Spike Bridge: three spike floors, and slits down the hall ------------------------------
r = Room(30, 13, faces(30, 6, 3))
r.left(6)
r.bottom(26)
r.rect(6, 2, 9, 11, '^')
r.rect(14, 2, 17, 11, '^')
r.rect(21, 2, 23, 11, '^')
r.many('a', [(28, 4), (28, 9)])             # in the far wall, shooting down the hall
r.many('P', [(12, 3), (12, 9), (19, 6)])
add(2, 'The Spike Bridge', W(2, 0), r, [((0, 6), 1, (25, 7), 'left'), ((26, 12), 3, (22, 2), 'down')],
    spawns=[(11, 6, 'archer'), (25, 4, 'archer')], pickups=[((26, 10), 'mana')])

# 3 The Shadow Gallery -----------------------------------------------------------------------
r = Room(28, 14, faces(28, 6, 3))
r.top(22)
r.bottom(6)
r.many('P', [(5, 4), (10, 4), (15, 4), (20, 4), (5, 10), (10, 10), (15, 10), (20, 10)])
r.many('q', [(24, 7), (2, 7)])
add(3, 'The Shadow Gallery', W(2, 1), r, [((22, 1), 2, (26, 11), 'up'), ((6, 13), 4, (6, 2), 'down')],
    spawns=[(12, 7, 'archer'), (18, 7, 'knight'), (8, 11, 'skel')], pickups=[((25, 12), 'potion')])

# 4 The Antechamber: the last shrine -------------------------------------------------------------
r = Room(24, 13, faces(24, 5, 2))
r.top(6)
r.left(7)
r.put(16, 4, 'A')
r.many('P', [(10, 3), (10, 10), (20, 10)])
r.many('q', [(13, 3), (19, 3)])
add(4, 'The Antechamber', W(2, 2), r, [((6, 1), 3, (6, 12), 'up'), ((0, 7), 5, (27, 9), 'left')],
    pickups=[((14, 8), 'potion'), ((17, 8), 'mana'), ((20, 7), 'mana'), ((7, 10), 'arrows')])

# 5 The Throne Room: the Shadow Sorcerer -----------------------------------------------------------
r = Room(30, 18, faces(30, 5, 6))
r.right(9)
r.rect(2, 2, 3, 16, '#')                    # behind his wall, the Way Up
r.put(2, 9, '.')
r.put(3, 9, 'Z')
r.left(9)
r.put(15, 3, 'n')
r.many('q', [(12, 3), (18, 3)])
r.many('m', [(15, y) for y in range(5, 16)])  # a crimson runner to the throne
r.many('P', [(8, 5), (22, 5), (8, 13), (22, 13)])
add(5, 'The Throne Room', W(1, 2), r, [((29, 9), 4, (2, 7), 'right'), ((0, 9), 7, (17, 5), 'left')],
    pickups=[((26, 3), 'mana'), ((26, 15), 'mana'), ((6, 15), 'potion')])

# 7 The Way Up: the stair to the surface --------------------------------------------------------------
r = Room(20, 11, faces(20, 5, 2))
r.right(5)
r.put(8, 5, 'v')
r.many('P', [(4, 3), (12, 3), (4, 8), (12, 8)])
add(7, 'The Way Up', W(0, 2), r, [((19, 5), 5, (2, 9), 'right')])

assert all(ROOMS), [i for i, r_ in enumerate(ROOMS) if not r_]

# the Shadow Sorcerer: hovers by his throne, behind a ward of one colour
BOSS_ROOM_I = 5
# he calls archers, and now and then a knight: the overlay takes the knight as
# the kind after the minion
BOSS = dict(room=BOSS_ROOM_I, pos=(15, 6), sprite='sorc', minion='archer', hp=240)
assert ENEMY_KINDS.index('knight') == ENEMY_KINDS.index(BOSS['minion']) + 1
