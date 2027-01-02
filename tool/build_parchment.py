"""Draws the parchment of the Reflections page from noise. Nothing is copied from anywhere.

Pictures that fit together at any size of page, at two pixels to a unit:
paper.webp  the middle, repeats without a seam
stains.webp  light and dark places over it. They repeat at another distance, so no pattern shows
edge_a.webp, edge_b.webp  the torn top edge, in two versions that join in any order
short_a.webp, short_b.webp  the same, a quarter as long, for small pieces of paper
corner_0.webp  the top left corner, corner_1.webp the top right one (also bottom left), corner_2.webp the bottom right one
All are drawn as if they were at the top left. The app turns them over for the other sides.

Run from the repository root: python3 tool/build_parchment.py. Needs numpy and Pillow.
"""
from pathlib import Path

import numpy as np
from PIL import Image

P, D, C, INNER = 1280, 200, 320, 84  # the repeat, the depth of an edge, the side of a corner, how far in an edge hides the middle
BASE, LIGHT, STAIN, EDGE, BURN = (232, 200, 140), (247, 224, 172), (196, 150, 88), (150, 98, 48), (74, 42, 20)


def noise(seed, beta, ax=1.0, ay=1.0, lo=0.0):
    r = np.random.default_rng(seed)
    f = np.fft.rfft2(r.standard_normal((P, P)))
    fy, fx = np.fft.fftfreq(P)[:, None] * P * ay, np.fft.rfftfreq(P)[None, :] * P * ax
    k = np.hypot(fx, fy)
    k[0, 0] = 1
    g = np.where(k >= lo, k**-beta, 0)
    g[0, 0] = 0
    n = np.fft.irfft2(f * g, s=(P, P))
    return n / n.std()


def step(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    return a * (1 - t[..., None]) + np.array(b, float) * t[..., None]


def paper():
    img = np.ones((P, P, 1)) * np.array(BASE, float)
    mid = noise(8, 1.3, lo=6)
    img = mix(img, STAIN, step(mid, 1.1, 3.2) * 0.3)
    img = mix(img, LIGHT, step(-mid, 0.6, 3) * 0.35)
    # Long fibres, mostly sideways, some down.
    fibres = noise(9, 0.55, ax=6, lo=30) + 0.6 * noise(10, 0.55, ay=5, lo=30)
    img += (fibres * 3.4)[..., None] * np.array([1, 0.95, 0.8])
    img += (noise(11, 0) * 1.6)[..., None]
    return mix(img, BURN, step(noise(12, 0.35, lo=45), 3.5, 4.4) * 0.25)


def stains():
    """Soft, so a small picture is enough."""
    big, small = noise(7, 2.1), noise(13, 1.5, lo=4)
    light = np.maximum(step(big, 0, 2.2) * 0.75, step(-small, 1.4, 3) * 0.3)
    dark = np.maximum(step(-big, 0.1, 2.6) * 0.5, step(small, 1.2, 3) * 0.42)
    total = 1 - (1 - light) * (1 - dark)
    share = (light / np.maximum(light + dark, 1e-6))[..., None]
    img = np.array(LIGHT, float) * share + np.array(STAIN, float) * (1 - share)
    return np.dstack([img, total * 255])


def torn(texture, d, rough, whole):
    """The paper browned towards its torn edge, [d] pixels away, with a soft shadow outside.

    Where [whole] is 1 it is the paper itself, where it is 0 it only browns the paper under it.
    """
    edge = (1 - step(d, 0, 140)) ** 1.6 * 0.85
    burn = (1 - step(d, 0, 32 + 8 * np.clip(rough + 1, 0, 3))) ** 1.5 * 0.9
    brown = 1 - (1 - edge) * (1 - burn)
    tint = np.array(EDGE, float) * (edge * (1 - burn))[..., None] + np.array(BURN, float) * burn[..., None]
    img = mix(mix(texture, EDGE, edge), BURN, burn)
    alpha = whole + (1 - whole) * brown
    img = (img * whole[..., None] + tint * (1 - whole)[..., None]) / np.maximum(alpha, 1e-6)[..., None]
    inside = step(d, 0, 3)
    img = np.array((34, 10, 24.0)) * (1 - inside[..., None]) + img * inside[..., None]
    alpha = np.maximum(inside * alpha, (1 - inside) * 0.5 * np.exp(np.minimum(d, 0) / 9))
    return Image.fromarray(np.dstack([np.clip(img, 0, 255), alpha * 255]).round().astype(np.uint8), "RGBA")


def save(image, name, quality):
    out = Path("assets/parchment") / name
    image.save(out, "WEBP", quality=quality, alpha_quality=90, method=6)
    print(out, image.size, out.stat().st_size // 1024, "KB")


tile = paper()
save(Image.fromarray(np.clip(tile, 0, 255).round().astype(np.uint8), "RGB"), "paper.webp", 76)
save(Image.fromarray(np.clip(stains(), 0, 255).round().astype(np.uint8), "RGBA").resize((512, 512), Image.LANCZOS), "stains.webp", 80)

y, x = np.mgrid[0:P, 0:P].astype(float)
wave_a, rough_a = noise(15, 2.0, lo=2), noise(16, 1.7, lo=14)
near = np.minimum(x, P - 1 - x)
own = step(near, 0, 260)  # Both versions are the same at their ends.
for name, wave, rough in (
    ("edge_a.webp", wave_a, rough_a),
    ("edge_b.webp", wave_a * (1 - own) + noise(17, 2.0, lo=2) * own, rough_a * (1 - own) + noise(18, 1.7, lo=14) * own),
):
    d = y - 20 - (wave * 0.8 + rough * 0.18) * 24
    save(torn(tile[:D], d[:D], rough[:D], 1 - step(y[:D], INNER, INNER + 50)), name, 72)

# The short ones begin as the long ones begin and end as they end.
from_end = step(x[:D, :C], 40, C - 40)
for name, seeds in (("short_a.webp", (19, 20)), ("short_b.webp", (21, 22))):
    ends = [f[:D, :C] * (1 - from_end) + f[:D, -C:] * from_end for f in (wave_a, rough_a)]
    own = 4 * from_end * (1 - from_end)
    wave, rough = (e + own * noise(s, b, lo=lo)[:D, :C] * 0.8 for e, s, b, lo in zip(ends, seeds, (2.0, 1.7), (6, 14)))
    texture = tile[:D, :C] * (1 - from_end[..., None]) + tile[:D, -C:] * from_end[..., None]
    d = y[:D, :C] - 20 - (wave * 0.8 + rough * 0.18) * 24
    save(torn(texture, d, rough, 1 - step(y[:D, :C], INNER, INNER + 50)), name, 74)

# A corner carries on where an edge starts or ends, on both of its sides.
v, u = np.mgrid[0:C, 0:C]


def corner(name, top_first, side_first):
    def side(along, down, first):
        i, j = (along - C if first else C - along) % P, down
        return down - 20 - (wave_a[j, i] * 0.8 + rough_a[j, i] * 0.18) * 24, rough_a[j, i], tile[j, i]

    (top, rough_t, paper_t), (left, rough_l, paper_l) = side(u, v, top_first), side(v, u, side_first)
    w = step(u - v, -120, 120)[..., None]
    whole = np.maximum(1 - step(v, INNER, INNER + 50), 1 - step(u, INNER, INNER + 50))
    save(torn(paper_t * w + paper_l * (1 - w), np.minimum(top, left), np.where(top < left, rough_t, rough_l), whole), name, 74)


corner("corner_0.webp", True, True)
corner("corner_1.webp", False, True)
corner("corner_2.webp", False, False)
