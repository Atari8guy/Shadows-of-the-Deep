"""Level 2: The Fungal Caverns - damp, organic caves lit by glowing fungus.

Rooms are grown by cavegen.py from the plan below (grid cell, size, contents);
the generator is seeded, so the caves are the same on every build.
The Spore Queen waits in her lair (room 14); the way on to the Deep Stair stays
sealed until she falls.
"""
import cavegen

NAME = 'The Fungal Caverns'
MUSIC = 'caverns'                        # its tune (music.py)
STORY = 1                               # story page shown as the level begins (story.py)
THEME = 'cave'
MIN_W, MIN_H = 20, 11
ENEMY_KINDS = ['skel', 'rat', 'archer', 'crawler', 'beast']


def LEVEL_SPRITES():
    import m6_art
    return m6_art.sprites()


# tougher than the crypt: more health, harder hits, quicker attacks, faster return
ENEMY_STATS = {
    'skel':   dict(hp=18, dmg=10, spdw=0, spdf=0xE0, wind=17, strk=8, cool=26),
    'rat':    dict(hp=4, dmg=4, spdw=1, spdf=0xC0, wind=10, strk=6, cool=26),   # same as the crypt
    'archer': dict(hp=12, dmg=9, spdw=0, spdf=0xB0, wind=18, strk=1, cool=36),
}
RESPAWN = 420          # frames before a slain creature can return (crypt: 600)

PALETTE = {
    # rock: cold grey-green;  earth: dark umber
    'st0': '#0d110f', 'st1': '#192019', 'st2': '#262f26', 'st3': '#384336',
    'st4': '#4f5b4a', 'st5': '#6c7865', 'st6': '#8d9886',
    'fl0': '#120e0b', 'fl1': '#231c16', 'fl2': '#2f261e', 'fl3': '#3c3127',
    'fl4': '#4b3e31', 'fl5': '#5c4c3c',
    # moss under the glowing caps: deep teal
    'mo1': '#10251f', 'mo2': '#173a30', 'mo3': '#1f5242',
}

PLAN = [
    dict(name='Cavern Mouth', cell=(0, 0), size=(26, 16), shrine=True,
         spawns=[('crawler', 2)], pickups=['potion']),
    dict(name='Dripping Gallery', cell=(1, 0), size=(30, 15),
         spawns=[('crawler', 2), ('skel', 1)]),
    dict(name='Mushroom Grove', cell=(2, 0), size=(28, 18), open=0.7,
         spawns=[('beast', 1), ('crawler', 1), ('archer', 1)], pickups=['gold']),
    dict(name='Glowcap Hollow', cell=(3, 0), size=(24, 15),
         spawns=[('archer', 2), ('crawler', 1)], pickups=['tome:2']),
    dict(name='Root Tunnels', cell=(0, 1), size=(24, 17), open=0.3,
         spawns=[('rat', 3)], pickups=['arrows']),
    dict(name='Spore Pools', cell=(1, 1), size=(30, 18),
         spawns=[('beast', 1), ('skel', 1), ('archer', 1)], pickups=['mana']),
    dict(name='Crawler Nest', cell=(2, 1), size=(28, 17),
         spawns=[('crawler', 3)], pickups=['key']),
    dict(name='Fungal Shrine', cell=(3, 1), size=(24, 15), shrine=True,
         spawns=[('archer', 1)]),
    dict(name='Hidden Grotto', cell=(0, 2), size=(22, 14),
         spawns=[('skel', 2)], pickups=['equip:3', 'gold', 'mana']),
    dict(name='Rot Garden', cell=(1, 2), size=(30, 18),
         spawns=[('beast', 1), ('crawler', 2)], pickups=['potion']),
    dict(name='Mycelium Maze', cell=(2, 2), size=(30, 19), open=0.2,
         spawns=[('crawler', 2), ('archer', 1)], pickups=['gold']),
    dict(name='Bloomroot Hall', cell=(3, 2), size=(26, 17),
         spawns=[('beast', 1), ('skel', 1), ('archer', 1)], pickups=['equip:3', 'potion']),
    dict(name='Echoing Chasm', cell=(0, 3), size=(28, 17),
         spawns=[('archer', 2), ('skel', 1)], pickups=['key']),
    dict(name="Queen's Approach", cell=(1, 3), size=(26, 16), shrine=True,
         spawns=[('crawler', 2), ('beast', 1)]),
    dict(name="Spore Queen's Lair", cell=(2, 3), size=(30, 19), open=0.8),       # boss arena
    dict(name='The Deep Stair', cell=(3, 3), size=(22, 14), stairs=True,
         pickups=['equip:3', 'potion', 'gold']),
]
LINKS = [
    (0, 1, None), (1, 2, None), (2, 3, None),
    (0, 4, None), (1, 5, None), (3, 7, None),
    (4, 5, None), (5, 6, None), (6, 7, None),
    (5, 9, None), (6, 10, None),
    (9, 10, None), (10, 11, 'gate'),
    (9, 13, None), (12, 13, None), (8, 12, 'secret'),
    (13, 14, 'gate'), (14, 15, 'sealed'),
]

ROOMS = cavegen.build(PLAN, LINKS, seed=21)
START_ROOM = 0
# arrive from the stairs in the middle of the Cavern Mouth's west side
_m = ROOMS[0]['map']
for _y in range(len(_m) // 2, len(_m)):
    _row = _m[_y]
    _x = next((x for x in range(3, len(_row)) if _row[x] == '.'), None)
    if _x is not None and _row[_x + 1] == '.':
        _m[_y] = _row[:_x] + '@' + _row[_x + 1:]
        break

# the Spore Queen: rooted on the open floor nearest the middle of her lair
BOSS_ROOM_I = 14


def _boss_spot():
    m = ROOMS[BOSS_ROOM_I]['map']
    h, w = len(m), len(m[0])
    best = None
    for y in range(3, h - 2):
        for x in range(3, w - 3):
            if all(m[y + dy][x + dx] == '.' for dy in range(-2, 2) for dx in range(-2, 3)):
                d = (x - w / 2) ** 2 + (y - h / 2 + 1) ** 2
                if best is None or d < best[0]:
                    best = (d, x, y)
    assert best, 'no room for the queen'
    return best[1], best[2]


BOSS = dict(room=BOSS_ROOM_I, pos=_boss_spot(), sprite='queen', minion='crawler', hp=120,
            code='boss_queen.s')          # its code: an overlay loaded with the level
