"""A little canvas for drawing hand-built rooms (used by the mines; the ruins
keep their own copy)."""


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
