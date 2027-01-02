"""Draws the iPhone app's welcome and account animations as Lottie files.

    python3 tool/lottie/make_ios_scenes.py

Every movement is a function of the frame, sampled and thinned out to straight
keyframes, so springs and loops come out exactly as written. A scene plays its
first part once; the part named by the marker `loop` then repeats without a seam.
"""

import json
import math
import random
from pathlib import Path

OUT = Path(__file__).resolve().parents[2] / 'assets' / 'lottie'
FPS = 60

SAGE = '#A9C9B4'
CREAM = '#E9E7E0'
CARD = '#1E1E1D'
LINE = '#3A3A38'
GREY = '#6E6D68'
CORAL = '#FF5C7C'
GOLD = '#F4C65A'
VIOLET = '#9A86F2'
SKY = '#7DB9F0'
BLACK = '#0B0B0B'


# --- numbers over time ----------------------------------------------------

def spring(t, bounce=.22):
    if t <= 0:
        return 0
    if t >= 1:
        return 1
    damping = 1 - bounce
    speed = -math.log(.001) / damping
    turn = speed * math.sqrt(1 - damping * damping)
    return 1 - math.exp(-damping * speed * t) * (
        math.cos(turn * t) + damping * speed / turn * math.sin(turn * t))


def smooth(t):
    if t <= 0:
        return 0
    if t >= 1:
        return 1
    return 1 - math.exp(-9.2 * t) * (1 + 9.2 * t)


def go(start, length, a, b, curve=spring):
    """From a to b, `length` frames from `start` on."""
    return lambda f: a + (b - a) * curve((f - start) / length)


def wave(intro, length, size, times=1, phase=0):
    """0 when the loop starts, and a whole number of waves in it."""
    def at(f):
        if f < intro:
            return 0
        turn = 2 * math.pi * times * (f - intro) / length
        return size * (math.sin(turn + phase) - math.sin(phase))
    return at


def add(*parts):
    return lambda f: sum(part(f) if callable(part) else part for part in parts)


def rgb(color):
    return [round(int(color[i:i + 2], 16) / 255, 4) for i in (1, 3, 5)]


class Scene:
    def __init__(self, name, frames, intro=None, size=(390, 340), loose=1):
        self.name, self.frames, self.intro, self.size, self.loose = name, frames, intro, size, loose
        self.layers = []

    def value(self, v, loose=.12):
        """A number, a list of numbers, or functions of the frame."""
        parts = v if isinstance(v, (list, tuple)) else [v]
        if not any(callable(p) for p in parts):
            flat = [round(p, 3) for p in parts]
            return {'a': 0, 'k': flat if isinstance(v, (list, tuple)) else flat[0]}
        rows = [[p(f) if callable(p) else p for p in parts] for f in range(self.frames + 1)]
        kept = _thin(rows, loose * self.loose)
        if len(kept) == 1 or all(max(abs(a - b) for a, b in zip(rows[i], rows[0])) < 1e-6 for i in kept):
            flat = [round(p, 3) for p in rows[0]]
            return {'a': 0, 'k': flat if isinstance(v, (list, tuple)) else flat[0]}
        keys = []
        for i in kept:
            key = {'t': i, 's': [round(p, 1 if self.loose > 1 else 2) for p in rows[i]]}
            if i != kept[-1]:
                key.update(i={'x': 1, 'y': 1}, o={'x': 0, 'y': 0})
            keys.append(key)
        return {'a': 1, 'k': keys}

    def layer(self, name, shapes, x=0, y=0, scale=100, sx=None, rotate=0, opacity=100,
              anchor=(0, 0), clip=None):
        """Drawn over the ones before it."""
        layer = {
            'ddd': 0, 'ty': 4, 'nm': name, 'sr': 1, 'ao': 0, 'bm': 0,
            'ip': 0, 'op': self.frames, 'st': 0,
            'ks': {
                'o': self.value(opacity, .8),
                'r': self.value(rotate, .15),
                'p': self.value([x, y, 0]),
                'a': self.value([anchor[0], anchor[1], 0]),
                's': self.value([sx if sx is not None else scale, scale, 100], .3),
            },
            'shapes': shapes,
        }
        if clip:
            layer['hasMask'] = True
            layer['masksProperties'] = [{
                'inv': False, 'mode': 'a', 'nm': 'clip', 'x': {'a': 0, 'k': 0},
                'o': {'a': 0, 'k': 100}, 'pt': {'a': 0, 'k': clip},
            }]
        self.layers.append(layer)

    def group(self, *items, x=0, y=0, scale=100, rotate=0, opacity=100, anchor=(0, 0)):
        return {'ty': 'gr', 'nm': 'g', 'it': [*items, {
            'ty': 'tr',
            'p': self.value([x, y]), 'a': self.value(list(anchor)),
            's': self.value([scale, scale], .3), 'r': self.value(rotate, .15),
            'o': self.value(opacity, .8),
        }]}

    def trim(self, start, end):
        return {'ty': 'tm', 'nm': 'trim', 's': self.value(start, .4), 'e': self.value(end, .4),
                'o': {'a': 0, 'k': 0}, 'm': 1}

    def write(self):
        layers = [{**layer, 'ind': i + 1} for i, layer in enumerate(reversed(self.layers))]
        markers = [] if self.intro is None else [
            {'tm': self.intro, 'cm': 'loop', 'dr': self.frames - self.intro}]
        path = OUT / f'{self.name}.json'
        path.write_text(json.dumps({
            'v': '5.7.4', 'fr': FPS, 'ip': 0, 'op': self.frames, 'w': self.size[0], 'h': self.size[1],
            'nm': self.name, 'ddd': 0, 'assets': [], 'layers': layers, 'markers': markers,
        }, separators=(',', ':')) + '\n')
        print(f'{path.name:28} {path.stat().st_size / 1024:6.1f} KB  {self.frames / FPS:.1f} s')


def _thin(rows, loose):
    """The frames that matter: a straight line between them is close enough."""
    keep, todo = {0, len(rows) - 1}, [(0, len(rows) - 1)]
    while todo:
        a, b = todo.pop()
        worst, at = 0, None
        for i in range(a + 1, b):
            t = (i - a) / (b - a)
            off = max(abs(p + (q - p) * t - r) for p, q, r in zip(rows[a], rows[b], rows[i]))
            if off > worst:
                worst, at = off, i
        if worst > loose:
            keep.add(at)
            todo += [(a, at), (at, b)]
    return sorted(keep)


# --- shapes ---------------------------------------------------------------

def still(v):
    return {'a': 0, 'k': v}


def box(w, h, r=0, x=0, y=0):
    return {'ty': 'rc', 'nm': 'box', 'd': 1, 'p': still([x, y]), 's': still([w, h]), 'r': still(r)}


def oval(w, h=None, x=0, y=0):
    return {'ty': 'el', 'nm': 'oval', 'd': 1, 'p': still([x, y]), 's': still([w, h or w])}


def path(points, closed=True, bends=None):
    """Straight between points, or with (in, out) handles in `bends` by index."""
    bends = bends or {}
    zero = [0, 0]
    return {'ty': 'sh', 'nm': 'path', 'ks': still({
        'i': [bends.get(i, (zero, zero))[0] for i in range(len(points))],
        'o': [bends.get(i, (zero, zero))[1] for i in range(len(points))],
        'v': [list(p) for p in points], 'c': closed})}


def rounded(w, h, r):
    """A rounded box as a path, for clipping."""
    k, x, y = r * .5523, w / 2, h / 2
    points = [(-x + r, -y), (x - r, -y), (x, -y + r), (x, y - r), (x - r, y), (-x + r, y), (-x, y - r), (-x, -y + r)]
    ins = [[-k, 0], [0, 0], [0, -k], [0, 0], [k, 0], [0, 0], [0, k], [0, 0]]
    outs = [[0, 0], [k, 0], [0, 0], [0, k], [0, 0], [-k, 0], [0, 0], [0, -k]]
    return {'i': ins, 'o': outs, 'v': [list(p) for p in points], 'c': True}


def fill(color, opacity=100):
    return {'ty': 'fl', 'nm': 'fill', 'c': still([*rgb(color), 1]), 'o': still(opacity), 'r': 1}


def line(color, width, opacity=100):
    return {'ty': 'st', 'nm': 'line', 'c': still([*rgb(color), 1]), 'o': still(opacity),
            'w': still(width), 'lc': 2, 'lj': 2}


def shade(top, bottom, h):
    return {'ty': 'gf', 'nm': 'shade', 'o': still(100), 'r': 1, 't': 1,
            's': still([0, -h / 2]), 'e': still([0, h / 2]),
            'g': {'p': 2, 'k': still([0, *rgb(top), 1, *rgb(bottom)])}}


HEART = path(
    [(0, 9.5), (-10.5, -2), (-5.2, -8.5), (0, -5), (5.2, -8.5), (10.5, -2)],
    bends={
        0: ([1.5, -1.2], [-1.5, -1.2]),
        1: ([0, 4.4], [0, -3.7]),
        2: ([-3, 0], [2.3, 0]),
        3: ([-1, -2.1], [1, -2.1]),
        4: ([-2.3, 0], [3, 0]),
        5: ([0, -3.7], [0, 4.4]),
    })


def star(size):
    return path([(size * (1 if i % 2 == 0 else .46) * math.sin(i * math.pi / 5),
                  -size * (1 if i % 2 == 0 else .46) * math.cos(i * math.pi / 5)) for i in range(10)])


def bee(scene, color, eyes):
    """The logo's bee, small."""
    return [
        scene.group(oval(4.6, 7, -5.2, 1), oval(4.6, 7, 5.2, 1), fill(eyes)),
        scene.group(oval(27, 22, 0, 1.5), fill(color)),
        scene.group(path([(-5, -8), (-10, -17)], False, {0: ([0, 0], [-1, -4]), 1: ([2, 2], [0, 0])}),
                    path([(5, -8), (10, -17)], False, {0: ([0, 0], [1, -4]), 1: ([-2, 2], [0, 0])}),
                    line(color, 2.4)),
    ]


def poster(scene, kind, w, h):
    """A little film poster of its own; top shape first."""
    u = w / 100
    if kind == 0:  # a moon over hills
        art = [
            scene.group(path([(-60 * u, h / 2), (-60 * u, 18 * u), (-10 * u, 34 * u), (60 * u, 6 * u), (60 * u, h / 2)],
                             bends={1: ([0, 0], [20 * u, -14 * u]), 2: ([-16 * u, 0], [24 * u, 0]), 3: ([-20 * u, -6 * u], [0, 0])}),
                        fill('#0D2226')),
            scene.group(oval(40 * u, None, 14 * u, -22 * u), fill('#F3EAD0')),
            scene.group(box(w, h), shade('#1F5A66', '#0F2F3A', h)),
        ]
    elif kind == 1:  # a low sun in stripes
        art = [
            scene.group(box(w, 5 * u, 0, 0, 12 * u), box(w, 6 * u, 0, 0, 24 * u), box(w, 8 * u, 0, 0, 37 * u), fill('#5B2A6E')),
            scene.group(oval(66 * u, None, 0, 6 * u), fill('#FFD98A')),
            scene.group(box(w, h), shade('#F0647C', '#5B2A6E', h)),
        ]
    elif kind == 2:  # a peak
        art = [
            scene.group(path([(-14 * u, -2 * u), (0, -22 * u), (14 * u, -2 * u), (6 * u, 4 * u), (0, -3 * u), (-7 * u, 5 * u)]), fill('#FFF6DF')),
            scene.group(path([(-52 * u, h / 2), (0, -22 * u), (52 * u, h / 2)]), fill('#7A3B1E')),
            scene.group(box(w, h), shade('#F7C766', '#E0803C', h)),
        ]
    elif kind == 3:  # a planet
        art = [
            scene.group(oval(84 * u, 20 * u), line('#CFE3FF', 4 * u), rotate=-18, y=-6 * u),
            scene.group(oval(46 * u, None, 0, -6 * u), fill('#8FB6FF')),
            scene.group(oval(4 * u, None, -30 * u, -48 * u), oval(3 * u, None, 28 * u, -40 * u), oval(4 * u, None, 22 * u, 44 * u),
                        oval(3 * u, None, -24 * u, 34 * u), fill('#FFFFFF', 80)),
            scene.group(box(w, h), shade('#3B2F86', '#141338', h)),
        ]
    else:  # someone at a lit door
        art = [
            scene.group(oval(9 * u, None, 0, 8 * u), box(10 * u, 24 * u, 4 * u, 0, 26 * u), fill('#12261B')),
            scene.group(box(34 * u, 62 * u, 2 * u, 0, 6 * u), fill('#F6F0D8')),
            scene.group(path([(-17 * u, 37 * u), (17 * u, 37 * u), (44 * u, h / 2), (-44 * u, h / 2)]), fill('#F6F0D8', 26)),
            scene.group(box(w, h), shade('#3E6F55', '#16301F', h)),
        ]
    return art


def put_poster(scene, name, kind, w, h, r, **where):
    scene.layer(name, poster(scene, kind, w, h), clip=rounded(w, h, r), **where)


def sparks(scene, name, x, y, start, color, reach=34, dots=8):
    for i in range(dots):
        turn = math.radians(i * 360 / dots - 90)
        near, far = reach * .45, reach * (1 if i % 2 == 0 else .82)
        scene.layer(
            f'{name} spark', [scene.group(oval(5 if i % 2 == 0 else 3.4), fill(color))],
            x=go(start, 34, x + near * math.cos(turn), x + far * math.cos(turn), smooth),
            y=go(start, 34, y + near * math.sin(turn), y + far * math.sin(turn), smooth),
            opacity=lambda f, s=start: 0 if f < s else 100 * (1 - smooth((f - s - 14) / 24)))


# --- the welcome ----------------------------------------------------------

def hello():
    """What a film night has, thrown out from behind the bee and floating."""
    intro, loop = 90, 300
    s = Scene('ios_welcome_hello', intro + loop, intro)
    cx, cy = 195, 172
    for i, start in enumerate((0, 100, 200)):
        # Rings that never stop: each begins where the one before it was.
        def age(f, start=start):
            return ((f + start) % 300) / 300
        s.layer('ring', [s.group(oval(100), line(SAGE, .8))], x=cx, y=cy,
                scale=lambda f, age=age: 130 + 210 * age(f),
                opacity=lambda f, age=age: 34 * math.sin(math.pi * age(f)) * smooth(f / 60))

    def popcorn():
        return [
            s.group(oval(13, None, -9, -15), oval(15, None, 1, -19), oval(13, None, 11, -14), oval(11, None, -2, -11), fill('#FFF1C9')),
            s.group(path([(-5, -8), (-3.4, 20), (3.4, 20), (5, -8)]), fill(CORAL)),
            s.group(path([(-17, -8), (17, -8), (12, 20), (-12, 20)]), fill(CREAM)),
        ]

    def ticket():
        return [
            s.group(star(6), fill('#3D2F0A'), x=-6),
            s.group(path([(12, -11), (12, 11)], False), line('#3D2F0A', 1.6, 55)),
            s.group(box(48, 27, 6), fill(GOLD)),
        ]

    def clapper():
        return [
            s.group(path([(-14, -5), (-6, -5), (-11, 3), (-19, 3)]), path([(2, -5), (10, -5), (5, 3), (-3, 3)]), fill(BLACK), y=-13, x=4),
            s.group(box(40, 9, 2), fill(CREAM), y=-14, rotate=add(-10, wave(intro, loop, -7, 3))),
            s.group(box(40, 27, 5), fill(SAGE), y=7),
        ]

    def glasses():
        return [
            s.group(box(17, 13, 4, -11.5), fill(CORAL)), s.group(box(17, 13, 4, 11.5), fill(SKY)),
            s.group(box(48, 20, 6), fill(CREAM)),
        ]

    def reel():
        holes = [oval(8, None, 11 * math.cos(math.radians(a)), 11 * math.sin(math.radians(a))) for a in range(0, 360, 72)]
        return [s.group(*holes, oval(5), fill(BLACK)), s.group(oval(42), fill(VIOLET))]

    def favourite():
        return [s.group(star(16), fill(GOLD))]

    things = [
        (popcorn, -128, -62, -10, 118), (clapper, 128, -72, 10, 118), (ticket, -138, 52, -16, 112),
        (glasses, 134, 48, 12, 110), (reel, -62, -128, 0, 88), (favourite, 66, -126, 12, 96),
    ]
    for i, (draw, dx, dy, tilt, size) in enumerate(things):
        start = 10 + i * 5
        turning = wave(intro, loop, 5, 1, i) if draw is not reel else (lambda f: 360 * max(0, f - intro) / loop)
        s.layer(draw.__name__, draw(),
                x=go(start, 62, cx, cx + dx),
                y=add(go(start, 62, cy, cy + dy), wave(intro, loop, 6, 1 + i % 2, i * 1.1)),
                scale=go(start, 58, 0, size),
                rotate=add(go(start, 66, -70 if dx > 0 else 70, tilt), turning),
                opacity=go(start, 10, 0, 100, smooth))
    s.write()


def take():
    """A take writes itself, then somebody likes it."""
    intro, loop = 150, 240
    s = Scene('ios_welcome_take', intro + loop, intro)
    x, y, w, h = 195, 172, 316, 176
    rise = add(go(0, 60, 60, 0), wave(intro, loop, 4))
    shown = go(0, 16, 0, 100, smooth)
    # Another one behind it.
    s.layer('behind', [s.group(box(w, h, 26), fill('#141413')), s.group(box(w, h, 26), line(LINE, 1))],
            x=x, y=add(y - 24, go(6, 60, 60, 0), wave(intro, loop, 3, 1, .8)), scale=88, opacity=go(6, 20, 0, 100, smooth))
    top = lambda dy: add(y + dy, rise)
    s.layer('card', [s.group(box(w, h, 26), line(LINE, 1.2)), s.group(box(w, h, 26), fill(CARD))], x=x, y=top(0), opacity=shown)
    put_poster(s, 'poster', 1, 92, 136, 12, x=x - w / 2 + 66, y=top(0), scale=go(12, 50, 80, 100), opacity=go(12, 14, 0, 100, smooth))
    left = x - w / 2 + 130
    s.layer('face', [s.group(oval(26), fill(SAGE))], x=left + 13, y=top(-52), scale=go(24, 40, 0, 100))
    for i, (dx, dy, long, color) in enumerate([
        (36, -52, 70, CREAM), (0, -20, 156, GREY), (0, -3, 164, GREY), (0, 14, 112, GREY),
    ]):
        # Written from the left.
        s.layer('words', [s.group(box(long, 8, 4, long / 2), fill(color, 100 if i == 0 else 78))],
                x=left + dx, y=top(dy), sx=go(30 + i * 11, 40, 0, 100, smooth), scale=100,
                opacity=go(30 + i * 11, 6, 0, 100, smooth))
    liked = 96
    beat = lambda f: 1 if f < liked else 1 + .35 * math.sin(min(1, (f - liked) / 26) * math.pi) * (1 - min(1, (f - liked) / 26))
    hx, hy = left + 22, 52
    s.layer('button', [s.group(box(44, 30, 15), fill('#2E2E2C'))], x=hx, y=top(hy), scale=go(70, 36, 0, 100))
    s.layer('button on', [s.group(box(44, 30, 15), fill(CORAL, 30))], x=hx, y=top(hy), opacity=go(liked, 10, 0, 100, smooth))
    s.layer('heart', [s.group(HEART, line(CREAM, 1.8))], x=hx, y=top(hy), scale=go(72, 36, 0, 74),
            opacity=go(liked, 5, 100, 0, smooth))
    s.layer('heart on', [s.group(HEART, fill(CORAL))], x=hx, y=top(hy),
            scale=lambda f: 0 if f < liked else 78 * spring((f - liked) / 34, .45) * (1 + (beat(f) - 1) * .3),
            opacity=lambda f: 100 if f >= liked else 0)
    sparks(s, 'like', hx, y + hy, liked + 2, CORAL)
    s.layer('answer', [s.group(HEART, fill(CORAL), scale=52, x=-1), s.group(oval(34), fill(CREAM))],
            x=x + w / 2 - 20, y=add(y - h / 2 + 6, rise, wave(intro, loop, 4, 2, 1)), scale=go(liked + 18, 44, 0, 100), rotate=go(liked + 18, 44, -40, 8))
    s.write()


def shelf():
    """Five favourites, dealt from a pile into a fan."""
    intro, loop = 110, 240
    s = Scene('ios_welcome_shelf', intro + loop, intro)
    cx, cy = 195, 340
    order = [0, 4, 1, 3, 2]  # the middle one lies on top
    for n in order:
        away = n - 2
        turn = add(go(18 + abs(away) * 4, 66, 0, away * 15), wave(intro, loop, away * 1.1))
        far = 186 - abs(away) * 4
        w, h = 104, 154
        kind = [3, 0, 1, 2, 4][n]
        # Turns about a point far below, like cards in a hand.
        place = dict(
            x=lambda f, turn=turn: cx + far * math.sin(math.radians(turn(f))),
            y=add(lambda f, turn=turn: cy - far * math.cos(math.radians(turn(f))), go(0, 54, 70, 0)),
            rotate=turn, opacity=go(abs(away) * 2, 14, 0, 100, smooth),
        )
        s.layer('edge', [s.group(box(w + 3, h + 3, 15), fill('#000000', 55))], **place)
        put_poster(s, 'film', kind, w, h, 13, **place)
    pop = 78
    bx, by = 195 + 44, 340 - 186 - 70
    s.layer('mark', [
        s.group(path([(-7, 0), (-2, 5.5), (8, -5.5)], False), line(BLACK, 3.4), s.trim(0, go(pop + 12, 24, 0, 100, smooth))),
        s.group(oval(36), fill(SAGE)),
    ], x=bx, y=add(by, wave(intro, loop, 1.5)), scale=go(pop, 44, 0, 100, lambda t: spring(t, .35)))
    sparks(s, 'mark', bx, by, pop + 6, SAGE, 38)
    s.write()


def race():
    """Two bees along a strip of film; its frames light up behind the first."""
    intro, loop = 190, 240
    s = Scene('ios_welcome_race', intro + loop, intro)
    y, frame, gap = 206, 58, 4
    strip = 5 * frame + 6 * gap
    s.layer('strip', [
        s.group(*[box(8, 5, 1.6, -strip / 2 + 13 + i * 18.4, dy) for i in range(16) for dy in (-41, 41)], fill(BLACK)),
        s.group(box(strip, 98, 14), fill('#2B2B29')),
    ], x=195, y=add(y, go(0, 54, 40, 0)), opacity=go(0, 16, 0, 100, smooth))
    xs = [195 - strip / 2 + gap + frame / 2 + i * (frame + gap) for i in range(5)]
    hops = [40, 66, 92, 118]  # when the first bee lands on 1, 2, 3, 4
    for i, fx in enumerate(xs):
        s.layer('frame', [s.group(box(frame, 58, 7), fill('#454542'))], x=fx, y=add(y, go(0, 54, 40, 0)), opacity=go(4, 16, 0, 100, smooth))
        if i < 4:
            s.layer('seen', [
                s.group(path([(-8, 0), (-2.5, 6), (9, -6)], False), line('#17301F', 3.6), s.trim(0, go(hops[i] + 10, 20, 0, 100, smooth))),
                s.group(box(frame, 58, 7), fill(SAGE)),
            ], x=fx, y=add(y, go(0, 54, 40, 0)), scale=go(hops[i], 34, 60, 100), opacity=go(hops[i], 8, 0, 100, smooth))

    def run(landings):
        """x and y of someone jumping from frame to frame."""
        def where(f):
            px, py = xs[0] - 62, y - 78
            for i, land in enumerate(landings):
                t = (f - (land - 20)) / 20
                goal = xs[i]
                if t >= 1:
                    px, py = goal, y - 78
                elif t > 0:
                    ease = t * t * (3 - 2 * t)
                    return px + (goal - px) * ease, y - 78 - 34 * math.sin(math.pi * t)
                else:
                    break
            return px, py
        return (lambda f: where(f)[0]), (lambda f: where(f)[1])

    for name, color, eyes, landings, bob in [
        ('second', GOLD, '#3D2F0A', [52, 84, 128], .9), ('leader', CREAM, BLACK, hops, 0),
    ]:
        px, py = run(landings)
        s.layer(name, [*bee(s, color, eyes)], x=px, y=add(py, wave(intro, loop, 3.5, 3, bob)), scale=go(14, 40, 0, 150),
                rotate=lambda f, px=px: max(-14, min(14, (px(min(f + 1, s.frames)) - px(max(f - 1, 0))) * 1.6)))
    win = 146
    fx, fy = xs[4], y - 92
    s.layer('cup', [
        s.group(star(7), fill('#8A6412'), y=-9),
        s.group(path([(-15, -22), (15, -22), (13, -4), (0, 6), (-13, -4)], bends={2: ([1, -8], [-2, 7]), 3: ([6, 0], [-6, 0]), 4: ([2, 7], [-1, -8])}), fill(GOLD)),
        s.group(oval(16, 15, -15, -13), oval(16, 15, 15, -13), line(GOLD, 3.4)),
        s.group(box(5, 12, 0, 0, 10), box(22, 6, 2.5, 0, 18), fill(GOLD)),
    ], x=fx, y=add(fy, wave(intro, loop, 3, 2, 1.4)), scale=go(win - 118, 46, 0, 108), rotate=add(lambda f: 9 * math.sin((f - win) / 5) * math.exp(-(f - win) / 16) if f > win else 0))
    sparks(s, 'cup', fx, fy - 6, win, GOLD, 46, 10)
    s.write()


def chat():
    """A conversation, a film passed on in it, and somebody typing."""
    intro, loop = 170, 180
    s = Scene('ios_welcome_chat', intro + loop, intro)

    def bubble(name, x, y, w, h, color, mine, start, words, dark):
        side = x + w if mine else x  # grows out of its corner
        grow = go(start, 44, 0, 100)
        shapes = [s.group(box(long, 7, 3.5, (-w + 18 + long / 2) if mine else (18 + long / 2), -h + top), fill(BLACK if dark else CREAM, 62)) for long, top in words]
        s.layer(name, [*shapes, s.group(box(w, h, 21, -w / 2 if mine else w / 2, -h / 2), fill(color)),
                       s.group(box(24, 24, 6, -12 if mine else 12, -12), fill(color))],
                x=side, y=add(y + h, wave(intro, loop, 2, 1, start / 40)), scale=grow, opacity=go(start, 8, 0, 100, smooth))

    def face(y, start, color, eyes):
        s.layer('face', [s.group(*bee(s, color, eyes), scale=66, y=1.5), s.group(oval(32), fill('#2B2B29'))], x=36, y=y, scale=go(start, 40, 0, 100))

    face(66, 4, GOLD, '#3D2F0A')
    bubble('one', 62, 36, 190, 50, '#2B2B29', False, 8, [(146, 18), (96, 32)], False)
    bubble('two', 158, 98, 202, 50, SAGE, True, 40, [(158, 18), (118, 32)], True)
    # A film, sent as a card.
    face(252, 76, VIOLET, '#17123A')
    bubble('film', 62, 160, 216, 108, '#2B2B29', False, 78, [], False)
    lift = wave(intro, loop, 2, 1, 78 / 40)
    put_poster(s, 'poster', 3, 56, 82, 9, x=106, y=add(214, lift), scale=go(90, 44, 0, 100))
    for i, (long, dy, color) in enumerate([(96, -22, CREAM), (110, -4, GREY), (72, 12, GREY)]):
        s.layer('about', [s.group(box(long, 7, 3.5, long / 2), fill(color, 90))], x=148, y=add(214 + dy, lift),
                sx=go(98 + i * 7, 34, 0, 100, smooth), scale=100, opacity=go(98 + i * 7, 6, 0, 100, smooth))
    s.layer('love', [s.group(HEART, fill(CORAL), scale=70), s.group(oval(32), fill(CREAM))], x=274, y=add(166, lift), scale=go(118, 44, 0, 100, lambda t: spring(t, .4)))
    sparks(s, 'love', 274, 166, 122, CORAL, 34)
    # Typing, for as long as one looks.
    start = 140
    s.layer('typing', [
        *[s.group(oval(8), fill(BLACK, 70), x=-49 + i * 15,
                  y=lambda f, i=i: -21 - 5 * max(0, math.sin(2 * math.pi * ((max(f, intro) - intro) / 60 - i * .16))))
          for i in range(3)],
        s.group(box(68, 42, 21, -34, -21), fill(SAGE)), s.group(box(24, 24, 6, -12, -12), fill(SAGE)),
    ], x=360, y=322, scale=go(start, 44, 0, 100), opacity=go(start, 8, 0, 100, smooth))
    s.write()


# --- the account ----------------------------------------------------------

def mail():
    """An envelope opens and holds up the code."""
    intro, loop = 120, 180
    s = Scene('ios_mail', intro + loop, intro, (240, 180))
    cx, cy = 120, 112
    lift = add(go(0, 54, 34, 0), wave(intro, loop, 3))
    seen = go(0, 12, 0, 100, smooth)
    opened = 30
    s.layer('back', [s.group(box(132, 88, 14), fill('#7FA68D'))], x=cx, y=add(cy, lift), opacity=seen)
    s.layer('letter', [
        *[s.group(oval(8), fill(BLACK), x=-37.5 + i * 15, y=-24, scale=go(74 + i * 5, 26, 0, 100, lambda t: spring(t, .4))) for i in range(6)],
        s.group(box(108, 92, 10), fill('#F4F2EB')),
    ], x=cx, y=add(cy + 6, go(opened + 8, 58, 0, -40), lift), opacity=lambda f: 100 if f > opened else 0)
    s.layer('front', [
        s.group(path([(-66, -38), (0, 12), (66, -38), (66, 34), (56, 44), (-56, 44), (-66, 34)],
                     bends={1: ([-8, -5], [8, -5]), 3: ([0, 0], [0, 6]), 4: ([6, 0], [0, 0]), 5: ([0, 0], [-6, 0]), 6: ([0, 6], [0, 0])}), fill(SAGE)),
    ], x=cx, y=add(cy, lift), opacity=seen)
    # Closed at first; it folds away as it opens.
    fold = lambda f: 100 * (1 - smooth((f - opened) / 22))
    flap = [s.group(path([(-64, 0), (0, 52), (64, 0)], bends={1: ([-9, -6], [9, -6])}), fill('#C2DBC9'))]
    s.layer('flap', flap, x=cx, y=add(cy - 41, lift), opacity=lambda f: seen(f) if fold(f) > 3 else 0)
    s.layers[-1]['ks']['s'] = s.value([100, fold, 100], .4)
    sparks(s, 'mail', cx, cy - 34, 62, SAGE, 92, 10)
    s.write()


def done():
    """A ring closes and a tick is drawn."""
    s = Scene('ios_done', 80, None, (160, 160))
    s.layer('ring', [s.group(oval(96), line(SAGE, 5), s.trim(0, go(0, 34, 0, 100, smooth)), rotate=-90)], x=80, y=80,
            opacity=go(26, 12, 100, 0, smooth))
    s.layer('disc', [s.group(oval(100), fill(SAGE))], x=80, y=80, scale=go(24, 40, 0, 100, lambda t: spring(t, .3)))
    s.layer('tick', [s.group(path([(-20, 1), (-6, 15), (22, -14)], False), line('#17301F', 8), s.trim(0, go(36, 26, 0, 100, smooth)))], x=80, y=80,
            opacity=lambda f: 100 if f >= 36 else 0)
    sparks(s, 'done', 80, 80, 34, SAGE, 76, 12)
    s.write()


def confetti():
    """Paper from both lower corners, then it falls."""
    s = Scene('ios_confetti', 210, None, (390, 700), loose=9)
    dice = random.Random(7)
    colors = [SAGE, CREAM, CORAL, GOLD, VIOLET, SKY]
    for i in range(44):
        side = 1 if i % 2 else -1
        x0, y0 = (400 if side == 1 else -10), 560 + dice.uniform(-30, 30)
        vx, vy = -side * dice.uniform(70, 330), -dice.uniform(470, 900)
        start = dice.uniform(0, 14)
        spin, sway, turn = dice.uniform(-420, 420), dice.uniform(8, 22), dice.uniform(0, 6)
        drag = 1.5

        def x(f, x0=x0, vx=vx, start=start, sway=sway, turn=turn):
            t = max(0, f - start) / FPS
            return x0 + vx * (1 - math.exp(-drag * t)) / drag * 1.5 + sway * math.sin(3 * t + turn) * min(1, t)

        def y(f, y0=y0, vy=vy, start=start):
            t = max(0, f - start) / FPS
            fall = 250  # paper reaches its speed soon
            return y0 + (vy + -fall) * (1 - math.exp(-drag * t)) / drag * 1.15 + fall * t

        w, h = dice.choice([(9, 13), (7, 15), (10, 10)])
        shape = oval(w, w) if i % 5 == 0 else box(w, h, 2)
        s.layer('paper', [s.group(shape, fill(colors[i % len(colors)]))], x=x, y=y,
                rotate=lambda f, spin=spin, turn=turn: turn * 57 + spin * f / FPS,
                sx=lambda f, turn=turn: 100 * math.cos(f / 9 + turn), scale=100,
                opacity=lambda f, start=start: 0 if f < start else 100 * (1 - smooth((f - 130 - start) / 60)))
    s.write()


for draw in (hello, take, shelf, race, chat, mail, done, confetti):
    draw()
