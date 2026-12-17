"""Milestone 16 balance pass, applied to every level module before it is built.

- half the healing and mana potions (every other one in a level is left out)
- only two Hearts of Stone (Caverns room 8, Fortress room 12); the other heart
  rooms get gold, the Silver Sword (Mines room 10) or Scale Mail (Depths room 11)
- the poison crawlers of the Fungal Caverns live on every level, and rats and
  crawlers are seeded through the rooms (most of all the boss arenas)
- a room holding a reward has foes to clear first (rewards appear when it is won)

Milestone 17: journal pages placed in quiet rooms (story.JOURNAL), and ambush
rooms (AMBUSH: the way out seals until the room's foes are dead).
"""
import random

HEART_SWAP = {('The Fungal Caverns', 11): 'gold', ('The Fungal Caverns', 15): 'gold',
              ('The Sunken Ruins', 10): 'gold',
              ('The Abandoned Mines', 10): 'equip:7',          # the Silver Sword
              ('The Burning Depths', 11): 'equip:8'}           # Scale Mail
# rooms past a boss (the boss was their guard) and the last room of the game
NO_SEED = {('The Abandoned Mines', 15), ('The Burning Depths', 15), ('The Fungal Caverns', 15),
           ('The Obsidian Throne', 7)}
BOSS_CRAWLERS = 2                       # crawlers in a boss arena (fewer if it has foes)
BOSS_CRAWLERS_AT = {'The Obsidian Throne': 1}   # (the Sorcerer needs room to summon)

NO_CRAWLERS = {'The Forgotten Crypt'}

_done = set()


def _arrivals(mod, r):
    """tiles where she walks into room r (from other rooms' exits)"""
    pts = []
    for s in mod.ROOMS:
        for _, dest, (dx, dy), _ in s['exits']:
            if dest == r:
                pts.append((dx, dy))
    return pts


def _spots(mod, r, spec):
    """floor tiles fit for a creature, best (farthest from the doors) first"""
    m = spec['map']
    H, W = len(m), len(m[0])
    avoid = [ex[0] for ex in spec['exits']] + _arrivals(mod, r)
    avoid += [(x, y) for y, row in enumerate(m) for x, c in enumerate(row) if c in '@v']
    others = [(s[0], s[1]) for s in spec['spawns']] + [p for p, _ in spec['pickups']]
    out = []
    for y in range(3, H - 1):
        for x in range(2, W - 2):
            if m[y][x] != '.' or m[y - 1][x] != '.':
                continue
            if any(m[y + dy][x + dx] == '#' for dx, dy in ((-1, 0), (1, 0))):
                continue
            d = min([abs(x - ax) + abs(y - ay) for ax, ay in avoid] or [99])
            if d < 7:
                continue
            if any(abs(x - ox) + abs(y - oy) < 3 for ox, oy in others):
                continue
            out.append((d, x, y))
    out.sort(reverse=True)
    return [(x, y) for _, x, y in out]


def apply(mod):
    name = getattr(mod, 'NAME', '?')
    if name in _done:
        return
    _done.add(name)
    rnd = random.Random(name)
    kinds = list(getattr(mod, 'ENEMY_KINDS', ['skel', 'rat', 'archer']))
    crawl = name not in NO_CRAWLERS     # (the first level has rats only)
    if crawl and 'crawler' not in kinds:
        kinds.append('crawler')
    assert len(kinds) <= 8
    mod.ENEMY_KINDS = kinds
    boss = getattr(mod, 'BOSS', None)
    boss_room = boss['room'] if boss else -1
    # potions: every other one stays
    seen = {'potion': 0, 'mana': 0}
    for r, spec in enumerate(mod.ROOMS):
        keep = []
        for p, k in spec['pickups']:
            if k in seen:
                seen[k] += 1
                if seen[k] % 2 == 0:
                    continue
            if k == 'equip:3' and (name, r) in HEART_SWAP:
                k = HEART_SWAP[(name, r)]
            keep.append((p, k))
        spec['pickups'] = keep
    native = [k for k in kinds[3:] if k != 'crawler'] or ['skel']
    for r, spec in enumerate(mod.ROOMS):
        if r == mod.START_ROOM or (name, r) in NO_SEED:
            continue
        sp = spec['spawns']
        reward = any(k.startswith('equip') for _, k in spec['pickups'])
        adds = []
        if r == boss_room:
            adds = ['crawler'] * max(1, BOSS_CRAWLERS_AT.get(name, BOSS_CRAWLERS) - len(sp))
        elif reward and len(sp) < 2:
            adds = [native[i % len(native)] for i in range(2 - len(sp))]
        elif len(sp) < 3 and rnd.random() < 0.8:
            adds = [rnd.choice(['rat', 'crawler', 'rat' if len(sp) else 'crawler'])]
            if not crawl:
                adds = ['rat']
        for k in adds:
            if len(sp) >= 3:
                break
            spots = _spots(mod, r, spec)
            if not spots:
                break
            x, y = spots[rnd.randrange(min(4, len(spots)))]
            sp.append((x, y, k))
    # Milestone 17
    import story
    pages = story.JOURNAL.get(name, [])
    mod.NOTE_PAGES = pages
    if pages:
        place_notes(mod, len(pages))
    mod.AMBUSH = pick_ambushes(mod)


# ---------------------------------------------------------------- Milestone 17
FLOOR = set('.@ikbrmgE!-vO')            # tiles she can walk (decorations included)
WET = set('w~|%Q_0J=')
SAFE_KINDS = {'skel', 'rat', 'archer', 'crawler', 'beast', 'bat', 'golem', 'imp', 'lbeast',
              'cguard', 'mage', 'knight'}      # (no lurkers, spirits, wisps, guardians)
AMBUSHES = 2                            # rooms a level (1 in the Crypt)


def _reach(mod, r, spec):
    """tiles reachable on foot from where she walks in"""
    m = spec['map']
    H, W = len(m), len(m[0])
    todo = [p for p in _arrivals(mod, r)]
    todo += [(x, y) for y, row in enumerate(m) for x, c in enumerate(row) if c == '@']
    seen = set()
    while todo:
        x, y = todo.pop()
        if (x, y) in seen or not (0 <= x < W and 0 <= y < H) or m[y][x] not in FLOOR:
            continue
        seen.add((x, y))
        todo += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    return seen


def place_notes(mod, pages):
    """put the level's journal pages in rooms off the main way, by a wall"""
    name = mod.NAME
    boss = getattr(mod, 'BOSS', None)
    bad = {mod.START_ROOM, boss['room'] if boss else -1} | {r for n, r in NO_SEED if n == name}
    cand = []
    for r, spec in enumerate(mod.ROOMS):
        if r in bad:
            continue
        m = spec['map']
        reach = _reach(mod, r, spec)
        used = {p for p, _ in spec['pickups']} | {(s[0], s[1]) for s in spec['spawns']}
        avoid = [e[0] for e in spec['exits']] + _arrivals(mod, r)
        spots = []
        for (x, y) in reach:
            if m[y][x] != '.' or (x, y) in used:
                continue
            if min(abs(x - ax) + abs(y - ay) for ax, ay in avoid) < 4:
                continue
            walls = sum(m[y + dy][x + dx] == '#' for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)))
            if walls:
                spots.append((walls, x, y))
        if spots:
            spots.sort(reverse=True)
            cand.append((len(spec['exits']), len(spec['pickups']), r, spots[0][1:]))
    cand.sort()
    rnd = random.Random(name + 'notes')
    # the quietest rooms, spread apart (not two neighbours in the list)
    pick = [cand[0]]
    for c in cand[1:]:
        if len(pick) == pages:
            break
        if abs(c[2] - pick[-1][2]) > 1:
            pick.append(c)
    assert len(pick) == pages, (name, cand)
    for i, (_, _, r, xy) in enumerate(pick):
        mod.ROOMS[r]['pickups'].append((xy, 'note:%d' % i))
    return [r for _, _, r, _ in pick]


def pick_ambushes(mod):
    name = mod.NAME
    boss = getattr(mod, 'BOSS', None)
    bad = {mod.START_ROOM, boss['room'] if boss else -1}
    cand = []
    for r, spec in enumerate(mod.ROOMS):
        if r in bad or len(spec['spawns']) < 2 or len(spec['exits']) > 6:
            continue
        if any(c in WET for row in spec['map'] for c in row):
            continue
        kinds = [s[2] if len(s) > 2 else 'skel' for s in spec['spawns']]
        if not set(kinds) <= SAFE_KINDS:
            continue
        reach = _reach(mod, r, spec)
        if not all((s[0], s[1]) in reach for s in spec['spawns']):
            continue
        cand.append((-len(spec['spawns']), r))
    cand.sort()
    rnd = random.Random(name + 'amb')
    top = [r for _, r in cand[:6]]
    rnd.shuffle(top)
    n = 1 if name in NO_CRAWLERS else AMBUSHES
    return sorted(top[:n]) + [255] * (2 - min(n, len(top)))
