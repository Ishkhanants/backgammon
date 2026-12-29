"""Generates every texture, sound and icon the app ships. Usage:
    python tool/art/make_assets.py <textures|sounds|icons|graphics>
Everything is synthesised here, so there is nothing to license."""
import math, os, sys, wave
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter, map_coordinates

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
N = 768

def hexc(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)

def noise(rng, sx, sy=None, n=N):
    a = gaussian_filter(rng.standard_normal((n, n)), (sy or sx, sx), mode='wrap')
    return a / a.std()

def ramp(t, colors):
    t = np.clip(t, 0, 1)[..., None] * (len(colors) - 1)
    c = np.array([hexc(x) for x in colors])
    i = np.clip(t.astype(int), 0, len(colors) - 2)[..., 0]
    f = t - i[..., None]
    return c[i] * (1 - f) + c[i + 1] * f

def save(name, rgb, quality=86):
    img = Image.fromarray(np.clip(rgb, 0, 255).astype('uint8'))
    img.save(os.path.join(ROOT, 'assets', 'board', name + '.webp'), quality=quality, method=6)

def wood(seed, colors, rings=9):
    """Grain runs along x."""
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:N, 0:N] / N
    warp = noise(rng, 90, 26) * 0.035 + noise(rng, 200, 60) * 0.05
    r = (y + warp) * rings
    ring = 0.5 + 0.5 * np.sin(2 * np.pi * r + 1.2 * np.sin(2 * np.pi * r * 0.37))
    ring = ring ** 1.6
    fibre = noise(rng, 38, 0.7) * 0.075 + noise(rng, 90, 1.6) * 0.06
    t = 0.22 + 0.42 * ring + fibre
    rgb = ramp(t, colors)
    pores = noise(rng, 14, 0.55)
    rgb *= (1 - 0.30 * np.clip(pores - 1.7, 0, 1))[..., None]
    return rgb

def felt(seed, color):
    rng = np.random.default_rng(seed)
    t = noise(rng, 0.8) * 0.035 + noise(rng, 2.4, 1.1) * 0.03 + noise(rng, 60) * 0.02
    return hexc(color)[None, None] * (1 + t)[..., None]

def stone(seed, colors, pore=0.35):
    rng = np.random.default_rng(seed)
    t = 0.5 + noise(rng, 70) * 0.10 + noise(rng, 18) * 0.07 + noise(rng, 5) * 0.05 + noise(rng, 0.9) * 0.035
    rgb = ramp(t, colors)
    holes = np.clip(noise(rng, 2.0) - 2.0, 0, 1) + np.clip(noise(rng, 4.2) - 2.3, 0, 1)
    return rgb * (1 - pore * np.clip(holes, 0, 1))[..., None]

def weave(seed, color):
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:N, 0:N]
    p = 6
    over = ((x // p + y // p) % 2).astype(float)
    a = np.sin(np.pi * ((x % p) + .5) / p); b = np.sin(np.pi * ((y % p) + .5) / p)
    t = (over * a + (1 - over) * b) * 0.17 - 0.10
    t += noise(rng, 90, 0.8) * 0.025 + noise(rng, 0.8, 90) * 0.025 + noise(rng, 50) * 0.03
    return hexc(color)[None, None] * (1 + t)[..., None]

def textures():
    os.makedirs(os.path.join(ROOT, 'assets', 'board'), exist_ok=True)
    save('walnut_frame', wood(1, ['#2a1710', '#4a2a1a', '#6d4128', '#8a5836']))
    save('walnut_field', wood(2, ['#a97b4c', '#c0935f', '#d2a873', '#dfbb8a'], 7))
    save('emerald_frame', wood(3, ['#2b0f0a', '#4d1c12', '#6f2c1b', '#8a3f27']))
    save('emerald_field', felt(4, '#1f5a43'))
    save('carpet_frame', wood(5, ['#1a100c', '#2f1d15', '#452c1f', '#5a3b2a']))
    save('carpet_field', weave(6, '#8e2f27'))
    save('tuff_frame', stone(7, ['#2b2a2c', '#3d3b3e', '#524f52'], .25))
    save('tuff_field', stone(8, ['#b5745f', '#cd8e77', '#dea58d', '#e9b9a2'], .38))
    save('midnight_frame', wood(9, ['#0c1018', '#151c29', '#202a3b', '#2c394d']))
    save('midnight_field', felt(10, '#22324d'))

# --------------------------------------------------------------------- sound
SR = 22050

def write(name, x, peak=0.8):
    x = x / np.max(np.abs(x)) * peak
    os.makedirs(os.path.join(ROOT, 'assets', 'sfx'), exist_ok=True)
    with wave.open(os.path.join(ROOT, 'assets', 'sfx', name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())

def knock(rng, modes, dur, bright=0.5):
    t = np.arange(int(SR * dur)) / SR
    x = sum(a * np.sin(2 * np.pi * f * t + rng.uniform(0, 6)) * np.exp(-t / d) for f, a, d in modes)
    n = rng.standard_normal(t.size) * np.exp(-t / 0.004) * bright
    return x + n

def put(buf, x, at, gain=1.0):
    i = int(at * SR); buf[i:i + x.size] += x[:max(0, buf.size - i)] * gain

def pluck(f, dur, rng, damp=0.996):
    p = int(SR / f); buf = gaussian_filter(rng.uniform(-1, 1, p), 1.2, mode='wrap')
    out = np.empty(int(SR * dur))
    for i in range(out.size):
        out[i] = buf[i % p]
        buf[i % p] = damp * 0.5 * (buf[i % p] + buf[(i + 1) % p])
    return out

def sounds():
    rng = np.random.default_rng(3)
    checker = lambda s=1.0: knock(rng, [(780 * s, 1, .022), (1510 * s, .6, .014), (2690 * s, .35, .008)], .16, .6)
    write('move', checker(), .7)
    hit = np.zeros(int(SR * .34)); put(hit, checker(.8), 0, 1.2); put(hit, checker(1.25), .055, .7)
    put(hit, knock(rng, [(190, 1, .05), (310, .5, .03)], .25, .2), 0, 1.0); write('hit', hit, .9)
    off = np.zeros(int(SR * .5)); put(off, checker(1.1), 0, .8)
    put(off, knock(rng, [(1568, .5, .12), (3136, .2, .06)], .45, 0), .03, .7); write('bearOff', off, .6)
    dice = np.zeros(int(SR * .85)); at = 0.0; gap = .035
    while at < .62:
        s = rng.uniform(.85, 1.3)
        put(dice, knock(rng, [(2100 * s, .8, .007), (3300 * s, .7, .005), (900 * s, .5, .012)], .06, .9), at, (1 - at) * rng.uniform(.5, 1))
        at += gap * rng.uniform(.6, 1.4); gap *= 1.09
    write('dice', dice, .75)
    cube = np.zeros(int(SR * .4)); put(cube, knock(rng, [(420, 1, .05), (655, .6, .035), (1240, .3, .02)], .35, .5), 0)
    write('cube', cube, .8)
    win = np.zeros(int(SR * 1.9))
    for k, f in enumerate([293.7, 370.0, 440.0, 587.3, 740.0]):
        put(win, pluck(f, 1.9 - k * .12, rng), k * .12, .8)
    write('win', win, .7)
    lose = np.zeros(int(SR * 1.5))
    for k, f in enumerate([293.7, 261.6, 220.0]):
        put(lose, pluck(f, 1.0, rng, .993), k * .2, .8)
    write('lose', lose, .55)

# --------------------------------------------------------------------- icons
def disc(size, base, edge):
    """A turned wooden checker, lit from the top left."""
    y, x = np.mgrid[0:size, 0:size] / (size - 1) * 2 - 1
    r = np.hypot(x, y)
    light = 1.06 - 0.20 * (x + y) / 1.4
    groove = np.exp(-((r - .62) / .035) ** 2) * .22 - np.exp(-((r - .67) / .03) ** 2) * .10
    rim = np.clip((r - .86) / .14, 0, 1)
    rgb = hexc(base)[None, None] * (light - groove)[..., None]
    rgb = rgb * (1 - rim[..., None] * .8) + hexc(edge)[None, None] * (rim * .8)[..., None]
    a = np.clip((1 - r) * size / 2, 0, 1) * 255
    return Image.fromarray(np.dstack([np.clip(rgb, 0, 255), a]).astype('uint8'), 'RGBA')

def die(size, pips, face='#fbf3e4', pip='#7a1f1a', angle=0):
    s = size * 2
    im = Image.new('RGBA', (s, s)); d = ImageDraw.Draw(im); m = int(s * .15)
    d.rounded_rectangle((m, m, s - m, s - m), int(s * .15), fill='#cdbb9d')
    d.rounded_rectangle((m, m, s - m, s - m - int(s * .025)), int(s * .15), fill=face)
    g = {'c': (0, 0), 'a': (-1, -1), 'b': (1, 1), 'd': (1, -1), 'e': (-1, 1), 'f': (-1, 0), 'g': (1, 0)}
    sets = {1: 'c', 2: 'ab', 3: 'abc', 4: 'abde', 5: 'abcde', 6: 'abdefg'}
    for k in sets[pips]:
        cx, cy = (s / 2 + g[k][0] * s * .18, s / 2 - s * .012 + g[k][1] * s * .18); r = s * .062
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=pip)
    return im.rotate(angle, Image.BICUBIC).resize((size, size), Image.LANCZOS)

def shadow(layer, blur, dy, alpha=.5):
    a = layer.split()[3].filter(ImageFilter.GaussianBlur(blur)).point(lambda v: int(v * alpha))
    s = Image.new('RGBA', layer.size, (20, 6, 4, 0)); s.putalpha(a)
    out = Image.new('RGBA', layer.size); out.alpha_composite(s, (0, dy)); return out

def backdrop(w, h, pts, seed=6):
    """Rug-red field with points rising from the bottom and falling from the top."""
    rug = np.tile(weave(seed, '#9c3228'), (math.ceil(h / N), math.ceil(w / N), 1))[:h, :w]
    im = Image.fromarray(np.clip(rug, 0, 255).astype('uint8')).convert('RGBA')
    ov = Image.new('RGBA', (w * 2, h * 2)); d = ImageDraw.Draw(ov); pw = w * 2 / pts
    for i in range(pts):
        c1, c2 = ('#f0dfc0', '#22324f') if i % 2 else ('#22324f', '#f0dfc0')
        x = i * pw
        d.polygon([(x + pw * .05, h * 2), (x + pw * .95, h * 2), (x + pw / 2, h * 2 * .57)], fill=c1)
        d.polygon([(x + pw * .05, 0), (x + pw * .95, 0), (x + pw / 2, h * 2 * .43)], fill=c2)
    im.alpha_composite(ov.resize((w, h), Image.LANCZOS)); return im

def subject(size):
    """Two dice and a checker: the part of the icon that must survive masking."""
    im = Image.new('RGBA', (size, size))
    def add(layer, x, y):
        l = Image.new('RGBA', im.size); l.alpha_composite(layer, (int(x), int(y)))
        im.alpha_composite(shadow(l, size * .02, int(size * .018), .55)); im.alpha_composite(l)
    u = size
    add(disc(int(u * .36), '#2b3d61', '#16223a'), u * .46, u * .43)
    add(die(int(u * .50), 5, angle=14), u * .16, u * .17)
    add(die(int(u * .36), 6, angle=-16), u * .33, u * .52)
    return im

def icons():
    out = os.path.join(ROOT, 'assets', 'icon'); os.makedirs(out, exist_ok=True)
    store = os.path.join(ROOT, 'store', 'graphics'); os.makedirs(store, exist_ok=True)
    bg = backdrop(1024, 1024, 4)
    fg = subject(1024)
    bg.convert('RGB').save(os.path.join(out, 'background.png'))
    fg.save(os.path.join(out, 'foreground.png'))
    mono = Image.new('RGBA', fg.size, (255, 255, 255, 0))
    rgba = np.asarray(fg).astype(float); r, b, a = rgba[..., 0], rgba[..., 2], rgba[..., 3]
    # Dice are bright in red, pips are red but dark in blue, the rest is the checker.
    m = np.where(r > 150, 1.0, np.where(r - b > 40, 0.0, 0.5)) * a; m[a < 200] = 0
    mono.putalpha(Image.fromarray(m.astype('uint8'))); mono.save(os.path.join(out, 'monochrome.png'))
    big = subject(1400).crop((170, 170, 1230, 1230)).resize((1024, 1024), Image.LANCZOS)
    full = bg.copy(); full.alpha_composite(big); full = full.convert('RGB')
    full.save(os.path.join(out, 'icon.png'))
    full.resize((512, 512), Image.LANCZOS).save(os.path.join(store, 'icon-512.png'))

def graphics():
    """Drops the alpha channel, which Play refuses, from what store_shots.dart drew."""
    folder = os.path.join(ROOT, 'store', 'graphics')
    for name in os.listdir(folder):
        if name.startswith(('phone_', 'feature')):
            path = os.path.join(folder, name)
            Image.open(path).convert('RGB').save(path, optimize=True)

if __name__ == '__main__':
    {'textures': textures, 'sounds': sounds, 'icons': icons, 'graphics': graphics}[sys.argv[1]]()
