"""Builds assets/lottie/skin_wizard_express.json, the Wizard Express card skin.

The painted scene (wizard_express_scene.webp, next to this script: a castle
at sunset, a lake, and a red steam train on a stone viaduct) is embedded as
the backdrop, and Lottie shape layers bring it to life on top:

  * the sun breathes, stars twinkle and magic sparkles drift up
  * castle and carriage windows flicker on their own
  * the two headlamps pulse with a soft flare
  * steam swells out of the chimney and trails back over the train
  * the lake shimmers and mist rolls through the valley
  * a slow camera push in and back out, so the 8 second loop is seamless

Coordinates are in the 1200x675 image space.

Usage: python3 tool/lottie/make_wizard_express.py assets/lottie/skin_wizard_express.json
"""
import base64
import json
import os
import random
import sys

W, H, FR, OP = 1200, 675, 30, 240
random.seed(11)
HERE = os.path.dirname(os.path.abspath(__file__))


# ------------------------------------------------------------------ helpers

def rgb(hex_):
    hex_ = hex_.lstrip('#')
    return [round(int(hex_[i:i + 2], 16) / 255, 4) for i in (0, 2, 4)]


def static(v):
    return {'a': 0, 'k': v}


def anim(keys):
    out = []
    for i, (t, v) in enumerate(keys):
        k = {'t': t, 's': v if isinstance(v, list) else [v]}
        if i < len(keys) - 1:
            k['i'], k['o'] = {'x': [0.55], 'y': [1]}, {'x': [0.45], 'y': [0]}
        out.append(k)
    return {'a': 1, 'k': out}


def flicker(lo, hi, steps=9):
    """Uneven candle-like opacity that ends where it starts, so it loops."""
    times = sorted(random.sample(range(6, OP - 6), steps))
    start = random.uniform(lo, hi)
    return anim([(0, start)] + [(t, random.uniform(lo, hi)) for t in times] + [(OP, start)])


def twinkle(peak=100):
    """Mostly dim, with one or two bright peaks per loop."""
    keys = [(0, 10)]
    for c in sorted(random.sample(range(20, OP - 20), random.choice([1, 2]))):
        keys += [(c - 14, 10), (c, peak), (c + 18, 10)]
    keys.append((OP, 10))
    keys = sorted({t: v for t, v in keys}.items())
    return anim(keys)


def tr(p=(0, 0), s=(100, 100), o=100):
    return {'ty': 'tr', 'p': p if isinstance(p, dict) else static(list(p)), 'a': static([0, 0]),
            's': s if isinstance(s, dict) else static(list(s)), 'r': static(0),
            'o': o if isinstance(o, dict) else static(o), 'sk': static(0), 'sa': static(0)}


def fill(color, o=100):
    return {'ty': 'fl', 'c': static(rgb(color) + [1]), 'o': o if isinstance(o, dict) else static(o), 'r': 1}


def glow(color, radius, alphas=((0, 1), (0.45, 0.45), (1, 0))):
    """Radial gradient fading out from the centre."""
    c = rgb(color)
    stops = [0] + c + [1] + c + [v for pair in alphas for v in pair]
    return {'ty': 'gf', 'o': static(100), 'r': 1, 't': 2, 's': static([0, 0]),
            'e': static([radius, 0]), 'g': {'p': 2, 'k': static(stops)}}


def ellipse(w, h, cx=0, cy=0):
    return {'ty': 'el', 'd': 1, 'p': static([cx, cy]), 's': static([w, h])}


def blob(color, w, h=None, alphas=((0, 1), (0.45, 0.45), (1, 0)), **kw):
    h = h or w
    return {'ty': 'gr', 'it': [ellipse(w, h), glow(color, max(w, h) / 2, alphas), tr(**kw)]}


layers = []  # back to front


def layer(name, shapes, o=None, p=None, s=None, ip=0, op=OP):
    layers.append({'ddd': 0, 'ty': 4, 'nm': name, 'sr': 1, 'ao': 0, 'bm': 0, 'st': 0, 'ip': ip, 'op': op,
                   'ks': {'o': o or static(100), 'r': static(0), 'p': p or static([0, 0, 0]),
                          'a': static([0, 0, 0]), 's': s or static([100, 100, 100])},
                   'shapes': shapes})


WARM = '#FFD98A'
SUN = '#FFC27A'
STEAM = '#FFE6CC'
MIST = '#C9B8F0'

# ------------------------------------------------------------------ backdrop

with open(os.path.join(HERE, 'wizard_express_scene.webp'), 'rb') as f:
    scene = 'data:image/webp;base64,' + base64.b64encode(f.read()).decode()
assets = [{'id': 'scene', 'w': W, 'h': H, 'u': '', 'p': scene, 'e': 1}]
layers.append({'ddd': 0, 'ty': 2, 'nm': 'scene', 'refId': 'scene', 'sr': 1, 'ao': 0, 'bm': 0, 'st': 0,
               'ip': 0, 'op': OP, 'ks': {'o': static(100), 'r': static(0), 'p': static([0, 0, 0]),
                                         'a': static([0, 0, 0]), 's': static([100, 100, 100])}})

# ------------------------------------------------------------------ sky

layer('sun', [blob(SUN, 300, alphas=((0, 0.55), (0.5, 0.22), (1, 0)), p=(463, 318),
                   s=anim([(0, [92, 92]), (120, [110, 110]), (240, [92, 92])]))],
      o=anim([(0, 60), (120, 95), (240, 60)]))

stars = [(171, 36), (397, 45), (650, 48), (749, 50), (531, 126), (830, 27), (572, 104), (799, 68),
         (70, 60), (300, 20), (960, 30), (690, 150), (430, 140), (880, 110), (1120, 20)]
for i, (x, y) in enumerate(stars):
    size = random.choice([3, 4, 5])
    layer(f'star_{i}', [blob('#FFF4D8', size * 5, alphas=((0, 0.6), (1, 0)), p=(x, y)),
                        {'ty': 'gr', 'it': [ellipse(size, size), fill('#FFFBEF'), tr(p=(x, y))]}],
          o=twinkle())

# ------------------------------------------------------------------ castle

castle_windows = [(147, 304), (162, 304), (186, 302), (206, 303), (226, 304), (250, 306), (273, 240),
                  (276, 265), (278, 290), (287, 329), (329, 345), (354, 347), (300, 318), (240, 328),
                  (196, 318), (262, 220)]
layer('castle_glow', [blob(WARM, 26, alphas=((0, 0.8), (0.5, 0.3), (1, 0)), p=(x, y),
                           o=flicker(25, 90, 8)) for x, y in castle_windows])

# ------------------------------------------------------------------ train

carriage = []
for k in range(19):
    x = 596 + k * 13.5
    y = 414 - (x - 596) * 0.128
    carriage.append(blob(WARM, 16, 12, alphas=((0, 0.85), (0.5, 0.3), (1, 0)), p=(x, y), o=flicker(15, 80, 7)))
layer('carriage_glow', carriage)

for name, (x, y), r, flare in [('lamp_main', (1050, 335), 120, 260), ('lamp_low', (1078, 394), 80, 170)]:
    layer(name, [
        blob('#FF9A4A', r, alphas=((0, 0.75), (0.35, 0.35), (1, 0)), p=(x, y),
             s=anim([(0, [88, 88]), (60, [108, 108]), (120, [92, 92]), (180, [112, 112]), (240, [88, 88])])),
        blob('#FFE2A8', flare, 10, alphas=((0, 0.7), (1, 0)), p=(x, y),
             o=anim([(0, 50), (90, 95), (150, 60), (210, 100), (240, 50)])),
    ])

# Steam out of the chimney, swelling as it trails back over the carriages.
CHIMNEY = (1016, 244)
for k in range(OP // 12):
    born, life = k * 12, 96
    end = [CHIMNEY[0] - random.uniform(110, 170), CHIMNEY[1] - random.uniform(110, 150), 0]
    size = random.uniform(46, 62)
    puff = [blob(STEAM, size, alphas=((0, 0.95), (0.5, 0.5), (1, 0)))]
    for shift in (0, -OP):
        a, b = born + shift, born + shift + life
        if b <= 0:
            continue
        layer(f'steam_{k}', puff, ip=max(0, a), op=min(OP, b),
              p=anim([(a, [CHIMNEY[0], CHIMNEY[1], 0]), (b, end)]),
              s=anim([(a, [35, 35, 100]), (b, [300, 300, 100])]),
              o=anim([(a, 0), (a + 10, 80), (b, 0)]))

# ------------------------------------------------------------------ lake and mist

shimmer = []
for _ in range(22):
    x, y = random.uniform(250, 455), random.uniform(556, 632)
    w = random.uniform(18, 60) * (1 - (y - 556) / 160)
    dx = random.uniform(8, 16)
    shimmer.append({'ty': 'gr', 'it': [ellipse(w, 2.6), fill(random.choice(['#FFD9A0', '#FFB866', '#FFF0C8'])),
                                       tr(p=anim([(0, [x, y]), (random.randint(100, 170), [x + dx, y]), (240, [x, y])]),
                                          o=flicker(10, 75, 8))]})
layer('lake_shimmer', shimmer)

for i, (x, y, w, dx) in enumerate([(150, 470, 320, 50), (420, 500, 280, -40), (620, 640, 360, 45),
                                    (900, 655, 340, -50), (80, 610, 280, 35), (1150, 600, 260, -30)]):
    layer(f'mist_{i}', [blob(MIST, w, w * 0.4, alphas=((0, 0.5), (0.55, 0.15), (1, 0)))],
          p=anim([(0, [x, y, 0]), (120, [x + dx, y - 6, 0]), (240, [x, y, 0])]),
          o=anim([(0, 40), (120, 80), (240, 40)]))

# ------------------------------------------------------------------ magic

for i in range(16):
    x, y = random.uniform(40, 1160), random.uniform(120, 560)
    start, life = random.randint(0, OP - 1), 100
    core = random.choice([3, 4, 5])
    spark = [blob('#FFE3A0', core * 6, alphas=((0, 0.45), (1, 0))),
             {'ty': 'gr', 'it': [ellipse(core, core), fill('#FFF6DD'), tr()]}]
    drift = [x + random.uniform(-16, 16), y - random.uniform(30, 55), 0]
    for shift in (0, -OP):
        a, b = start + shift, start + shift + life
        if b <= 0:
            continue
        layer(f'spark_{i}', spark, ip=max(0, a), op=min(OP, b),
              p=anim([(a, [x, y, 0]), (b, drift)]), o=anim([(a, 0), (a + 30, 100), (b, 0)]))

# ------------------------------------------------------------------ camera

CENTRE = [820, 400, 0]
camera = {'ddd': 0, 'ty': 3, 'nm': 'camera', 'sr': 1, 'ao': 0, 'ip': 0, 'op': OP, 'st': 0, 'bm': 0,
          'ks': {'o': static(100), 'r': static(0), 'a': static(CENTRE), 'p': static(CENTRE),
                 's': anim([(0, [100, 100, 100]), (120, [105, 105, 100]), (240, [100, 100, 100])])}}

ordered = list(reversed(layers))  # Lottie draws the first layer on top
camera['ind'] = len(ordered) + 1
for i, lay in enumerate(ordered, start=1):
    lay['ind'] = i
    lay['parent'] = camera['ind']

doc = {'v': '5.7.4', 'fr': FR, 'ip': 0, 'op': OP, 'w': W, 'h': H, 'nm': 'skin_wizard_express',
       'ddd': 0, 'assets': assets, 'layers': ordered + [camera]}
with open(sys.argv[1], 'w') as f:
    json.dump(doc, f, separators=(',', ':'))
print(len(doc['layers']), 'layers')
