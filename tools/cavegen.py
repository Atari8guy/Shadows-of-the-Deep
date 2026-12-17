"""Cave room generator: organic rooms on a world grid, joined where they touch.

A level is described by rooms on a 4 x 4 grid of cells (34 x 21 tiles each) and the
connections between neighbouring cells.  Each room is grown with a cellular
automaton, tunnels are carved from every exit towards the middle, unreachable
pockets are filled in, then decoration, spawns and pickups are placed on floor
tiles at sensible distances from the way in.  Output is the same room dictionary
the crypt uses (map strings, exits, spawns, pickups), so the game sees no
difference.  Everything is seeded, so a level always comes out the same.
"""
import random
from collections import deque

CELL_W, CELL_H = 34, 21


def _world(cell, size):
    (cx, cy), (w, h) = cell, size
    return cx * CELL_W + (CELL_W - w) // 2, cy * CELL_H + (CELL_H - h) // 2


def _bfs(g, start, w, h, passable):
    dist = {start: 0}
    q = deque([start])
    while q:
        x, y = q.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if 0 <= n[0] < w and 0 <= n[1] < h and n not in dist and passable(g[n[1]][n[0]]):
                dist[n] = dist[(x, y)] + 1
                q.append(n)
    return dist


def build(spec_rooms, connections, seed=7):
    """spec_rooms: list of dicts with name, cell, size, and optional:
         spawns  [(kind, count)]            kind in 'skel', 'rat', 'archer'
         pickups [kind, ...]                e.g. 'key', 'potion', 'tome:2'
         shrine  True                       a checkpoint shrine near the middle
         stairs  True                       the way down
         open    0..1                       how open the cave is (default 0.5)
       connections: (a, b, kind) with kind None, 'gate' / 'sealed' (on a's side) or 'secret'
         (b must be below a; the passage is a cracked wall in b's top edge)."""
    n = len(spec_rooms)
    worlds = [_world(r['cell'], r['size']) for r in spec_rooms]
    exits = [[] for _ in range(n)]          # (x, y, side, dest_room, kind, gate_side)
    links = []
    for (a, b, kind) in connections:
        (ax, ay), (bx, by) = spec_rooms[a]['cell'], spec_rooms[b]['cell']
        if ay == by and abs(ax - bx) == 1:
            if ax > bx:
                a, b = b, a
                (ax, ay), (bx, by) = (bx, by), (ax, ay)
            (wa, ha), (wb, hb) = spec_rooms[a]['size'], spec_rooms[b]['size']
            (xa, ya), (xb, yb) = worlds[a], worlds[b]
            lo, hi = max(ya, yb) + 3, min(ya + ha, yb + hb) - 3
            wy = (lo + hi) // 2
            links.append(('h', a, b, wy - ya, wy - yb, kind))
        elif ax == bx and abs(ay - by) == 1:
            if ay > by:
                assert kind != 'secret', 'secret: list the upper room first'
                a, b = b, a
            (wa, ha), (wb, hb) = spec_rooms[a]['size'], spec_rooms[b]['size']
            (xa, ya), (xb, yb) = worlds[a], worlds[b]
            lo, hi = max(xa, xb) + 3, min(xa + wa, xb + wb) - 3
            wx = (lo + hi) // 2
            links.append(('v', a, b, wx - xa, wx - xb, kind))
        else:
            raise ValueError('rooms %d and %d are not neighbours' % (a, b))

    rooms = []
    grids = []
    for i, r in enumerate(spec_rooms):
        w, h = r['size']
        rnd = random.Random(seed * 1000 + i * 17)
        openness = r.get('open', 0.5)
        g = [['#'] * w for _ in range(h)]
        for y in range(2, h - 2):
            for x in range(2, w - 2):
                g[y][x] = '#' if rnd.random() < 0.47 - openness * 0.15 else '.'
        for _ in range(5):
            ng = [row[:] for row in g]
            for y in range(2, h - 2):
                for x in range(2, w - 2):
                    walls = sum(1 for dy in (-1, 0, 1) for dx in (-1, 0, 1)
                                if (dx or dy) and g[y + dy][x + dx] == '#')
                    ng[y][x] = '#' if walls >= 5 else ('.' if walls <= 3 else g[y][x])
            g = ng
        # an open heart to the room
        cx, cy = w // 2, h // 2
        rx, ry = max(3, int(w * (0.18 + openness * 0.12))), max(2, int(h * (0.16 + openness * 0.1)))
        for y in range(2, h - 2):
            for x in range(2, w - 2):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 < 1:
                    g[y][x] = '.'
        grids.append(g)

    def carve(g, x0, y0, w, h, rnd):
        """meandering 2-wide tunnel from (x0, y0) to the middle"""
        x, y = x0, y0
        tx, ty = w // 2, h // 2
        for _ in range(400):
            for dx in (0, 1):
                for dy in (0, 1):
                    xx, yy = min(max(x + dx, 2), w - 3), min(max(y + dy, 2), h - 3)
                    g[yy][xx] = '.'
            if abs(x - tx) <= 1 and abs(y - ty) <= 1:
                break
            if rnd.random() < 0.35:
                x += rnd.choice((-1, 1)) if abs(x - tx) < 2 else (1 if tx > x else -1)
            else:
                if rnd.random() < 0.5 and x != tx:
                    x += 1 if tx > x else -1
                elif y != ty:
                    y += 1 if ty > y else -1
                else:
                    x += 1 if tx > x else -1
            x, y = min(max(x, 2), w - 3), min(max(y, 2), h - 3)

    for (orient, a, b, pa, pb, kind) in links:
        (wa, ha), (wb, hb) = spec_rooms[a]['size'], spec_rooms[b]['size']
        ga, gb = grids[a], grids[b]
        ra, rb = random.Random(seed + a * 31 + b), random.Random(seed + b * 31 + a)
        if orient == 'h':                      # a on the left, b on the right
            ga[pa][wa - 1] = 'E'
            ga[pa][wa - 2] = {'gate': 'G', 'sealed': 'Z'}.get(kind, '.')
            carve(ga, wa - 3, pa, wa, ha, ra)
            gb[pb][0] = 'E'
            gb[pb][1] = '.'
            carve(gb, 2, pb, wb, hb, rb)
            exits[a].append(((wa - 1, pa), b, (2, pb), 'right'))
            exits[b].append(((0, pb), a, (wa - 3, pa), 'left'))
        else:                                  # a above, b below
            ga[ha - 1][pa] = 'E'
            ga[ha - 2][pa] = {'gate': 'G', 'sealed': 'Z'}.get(kind, '.')
            carve(ga, pa, ha - 3, wa, ha, ra)
            if kind == 'secret':
                gb[0][pb] = '#'
                gb[1][pb] = 'H'
                carve(gb, pb, 2, wb, hb, rb)
                exits[b].append(((pb, 1), a, (pa, ha - 3), 'up'))
            else:
                gb[0][pb] = 'E'
                gb[1][pb] = '.'
                carve(gb, pb, 2, wb, hb, rb)
                exits[b].append(((pb, 0), a, (pa, ha - 3), 'up'))
            exits[a].append(((pa, ha - 1), b, (pb, 2), 'down'))

    for i, r in enumerate(spec_rooms):
        w, h = r['size']
        g = grids[i]
        rnd = random.Random(seed * 77 + i)
        start = exits[i][0][0] if exits[i] else (w // 2, h // 2)
        if exits[i] and g[start[1]][start[0]] == 'H':
            start = (start[0], start[1] + 1)
        # tidy the rock: no one-tile slivers or nubs of wall sticking into the
        # cave, and no one-tile dead-end pockets of floor (both read as stray
        # blocks once line of sight cuts them off from the rest)
        keep = set(t for (t, _, _, _) in exits[i])
        for j in range(n):
            for (_, dest, d, _) in exits[j]:
                if dest == i:
                    keep.add(d)
        for _ in range(4):
            changed = False
            for y in range(2, h - 2):
                for x in range(2, w - 2):
                    c = g[y][x]
                    if c == '#':
                        lr = g[y][x - 1] != '#' and g[y][x + 1] != '#'
                        ud = g[y - 1][x] != '#' and g[y + 1][x] != '#'
                        n4 = sum(1 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if g[y + dy][x + dx] != '#')
                        if lr or ud or n4 >= 3:
                            g[y][x] = '.'
                            changed = True
                    elif c == '.' and (x, y) not in keep:
                        n4 = sum(1 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if g[y + dy][x + dx] == '#')
                        if n4 >= 3:
                            g[y][x] = '#'
                            changed = True
            if not changed:
                break
        # walls left with no floor reachable are filled in
        passable = lambda c: c not in '#'
        dist = _bfs(g, start, w, h, passable)
        for y in range(h):
            for x in range(w):
                if g[y][x] == '.' and (x, y) not in dist:
                    g[y][x] = '#'
        # wall faces (floor below) may carry glowing fungus or roots
        for y in range(1, h - 1):
            for x in range(w):
                if g[y][x] == '#' and g[y + 1][x] in '.':
                    p = rnd.random()
                    if p < 0.09:
                        g[y][x] = 'T'
                    elif p < 0.15:
                        g[y][x] = 'c'
        floor = [(x, y) for (x, y) in dist if g[y][x] == '.' and 2 <= x < w - 2 and 2 <= y < h - 2]
        exit_tiles = set()
        for (t, _, d, _) in exits[i]:
            exit_tiles.add(t)
        def near_exit(x, y, k=3):
            for (ex, ey) in exit_tiles:
                if abs(ex - x) + abs(ey - y) <= k:
                    return True
            return False
        def free_around(x, y):
            return all(g[y + dy][x + dx] == '.' for dy in (-1, 0, 1) for dx in (-1, 0, 1))
        used = set()
        def take(cands):
            for p in cands:
                if p not in used and g[p[1]][p[0]] == '.':
                    used.add(p)
                    return p
            raise ValueError('%s: no room left' % r['name'])
        far = sorted(floor, key=lambda p: -dist[p])
        mid = sorted(floor, key=lambda p: abs(dist[p] - max(dist.values()) * 0.5))
        centre = sorted(floor, key=lambda p: abs(p[0] - w // 2) + abs(p[1] - h // 2))
        if r.get('shrine'):
            p = take([q for q in centre if free_around(*q) and not near_exit(*q)])
            g[p[1]][p[0]] = 'A'
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    used.add((p[0] + dx, p[1] + dy))
        if r.get('stairs'):
            p = take([q for q in far if free_around(*q)])
            g[p[1]][p[0]] = 'v'
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    used.add((p[0] + dx, p[1] + dy))
        def apart(q, others, k):
            return all(abs(q[0] - o[0]) + abs(q[1] - o[1]) >= k for o in others)
        pickups = []
        for kind in r.get('pickups', []):
            got = [p for p, _ in pickups]
            p = take([q for q in far if not near_exit(*q) and apart(q, got, 5)]
                     + [q for q in far if not near_exit(*q)])
            pickups.append((p, kind))
        spawns = []
        for kind, count in r.get('spawns', []):
            for _ in range(count):
                got = [s_[:2] for s_ in spawns]
                p = take([q for q in mid if not near_exit(*q, k=6) and apart(q, got, 6)]
                         + [q for q in mid if not near_exit(*q, k=6)])
                spawns.append((p[0], p[1]) if kind == 'skel' else (p[0], p[1], kind))
        # decoration that never blocks a path: mushrooms and boulders only where
        # the whole neighbourhood is open, then check nothing became unreachable
        must = [t for (t, _, _, _) in exits[i]] + [p for p, _ in pickups] + [s[:2] for s in spawns]
        must = [(x, y + 1) if g[y][x] == 'H' else (x, y) for (x, y) in must]
        for q in sorted(floor, key=lambda p: rnd.random()):
            if q in used or near_exit(*q, k=4) or not free_around(*q):
                continue
            pr = rnd.random()
            if pr < 0.05:
                c = 'U'
            elif pr < 0.08:
                c = 'r'
            else:
                continue
            g[q[1]][q[0]] = c
            d2 = _bfs(g, start, w, h, lambda ch: ch not in '#Ur')
            if not all(m in d2 for m in must):
                g[q[1]][q[0]] = '.'
            else:
                used.add(q)
        for q in floor:
            if g[q[1]][q[0]] == '.' and q not in used and q not in keep:
                pr = rnd.random()
                if pr < 0.07:
                    g[q[1]][q[0]] = 'm'
                elif pr < 0.085:
                    g[q[1]][q[0]] = 'b'
                elif pr < 0.09:
                    g[q[1]][q[0]] = 'k'
        rooms.append({
            'name': r['name'],
            'world': worlds[i],
            'map': [''.join(row) for row in g],
            'exits': exits[i],
            'spawns': spawns,
            'pickups': pickups,
        })
    return rooms
