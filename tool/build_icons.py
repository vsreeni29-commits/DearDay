"""Draws the app icon once and writes every size Android, Windows and the browser need.

Run from the repository root:  python3 tool/build_icons.py   (needs Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

SKY, RINGS, SUN = '#FFB41F', ['#FFC64A', '#FFD978', '#FFECA8'], '#FF4B3A'
BACK, FRONT = '#FA8A2A', '#8C1F45'
CENTRE, RADII, SUN_R = (54, 53), [42, 32, 23], 14.5
# Hills on a 108 by 108 canvas: a start point and cubic curves, closed along the bottom.
BACK_HILL = ((0, 62), [((14, 52), (30, 54), (46, 61)), ((64, 69), (84, 66), (108, 56))])
FRONT_HILL = ((0, 74), [((20, 66), (38, 66), (56, 72)), ((76, 78), (92, 76), (108, 70))])
RES = Path('android/app/src/main/res')


def flat(hill, k):
    (x, y), curves = hill
    points = [(x, y)]
    for a, b, c in curves:
        for i in range(1, 41):
            t = i / 40
            points.append(tuple((1 - t) ** 3 * p + 3 * (1 - t) ** 2 * t * q + 3 * (1 - t) * t * t * r + t ** 3 * s
                                for p, q, r, s in zip((x, y), a, b, c)))
        x, y = c
    return [(px * k, py * k) for px, py in points + [(108, 108), (0, 108)]]


def picture(size, crop=18, shape='square'):
    """The icon in [size] pixels. [crop] cuts off the edge that Android keeps for its own masks."""
    big = size * 4
    k = big / (108 - 2 * crop)
    full = Image.new('RGB', (round(108 * k),) * 2, SKY)
    d = ImageDraw.Draw(full)
    cx, cy = CENTRE

    def disc(r, colour):
        d.ellipse([(cx - r) * k, (cy - r) * k, (cx + r) * k, (cy + r) * k], fill=colour)
    for r, colour in zip(RADII, RINGS):
        disc(r, colour)
    disc(SUN_R, SUN)
    d.polygon(flat(BACK_HILL, k), fill=BACK)
    d.polygon(flat(FRONT_HILL, k), fill=FRONT)
    o = round(crop * k)
    out = full.crop((o, o, o + big, o + big)).convert('RGBA')
    if shape != 'square':
        mask = Image.new('L', (big, big), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, big - 1, big - 1], radius=big * (.5 if shape == 'round' else .23), fill=255)
        out.putalpha(mask)
    return out.resize((size, size), Image.LANCZOS)


def path(hill):
    (x, y), curves = hill
    return f'M{x},{y}' + ''.join('C' + ' '.join(f'{a},{b}' for a, b in c) for c in curves) + 'L108,108L0,108Z'


def disc_path(r):
    x, y = CENTRE
    return f'M{x - r},{y}a{r},{r} 0 1,0 {2 * r},0a{r},{r} 0 1,0 {-2 * r},0Z'


def vector(name, shapes, size=108):
    body = ''.join(f'    <path android:fillColor="{colour}" android:pathData="{data}"/>\n' for colour, data in shapes)
    (RES / 'drawable' / f'{name}.xml').write_text(
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        f'    android:width="{size}dp" android:height="{size}dp" android:viewportWidth="{size}" android:viewportHeight="{size}">\n'
        f'{body}</vector>\n')


def main():
    everything = [(c, disc_path(r)) for r, c in zip(RADII, RINGS)] + [(SUN, disc_path(SUN_R)), (BACK, path(BACK_HILL)), (FRONT, path(FRONT_HILL))]
    vector('ic_launcher_background', [(SKY, 'M0,0h108v108h-108Z')] + everything[:3])
    vector('ic_launcher_foreground', everything[3:])
    # One colour, for themed icons: the sun above a hill.
    vector('ic_launcher_monochrome', [('#FFFFFFFF', disc_path(SUN_R)), ('#FFFFFFFF', path(FRONT_HILL))])
    # The small white picture beside a reminder: half a sun with rays, on the horizon.
    vector('ic_reminder', [('#FFFFFFFF', d) for d in (
        'M6,17a6,6 0 0,1 12,0Z', 'M2,19h20v2h-20Z', 'M11,4h2v4h-2Z',
        'M3.9,8.3l1.4,-1.4l2.6,2.6l-1.4,1.4Z', 'M20.1,8.3l-1.4,-1.4l-2.6,2.6l1.4,1.4Z')], size=24)
    folder = RES / 'mipmap-anydpi-v26'
    folder.mkdir(exist_ok=True)
    (folder / 'ic_launcher.xml').write_text(
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@drawable/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>\n'
        '</adaptive-icon>\n')
    for name, size in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
        picture(size, shape='rounded').save(RES / f'mipmap-{name}' / 'ic_launcher.png')
    sizes = [16, 24, 32, 48, 64, 128, 256]
    pictures = [picture(s, shape='rounded') for s in sizes]
    pictures[-1].save('windows/runner/resources/app_icon.ico', sizes=[(s, s) for s in sizes], append_images=pictures[:-1])
    for size in (192, 512):
        picture(size, shape='rounded').save(f'web/icons/Icon-{size}.png')
        picture(size, crop=10).save(f'web/icons/Icon-maskable-{size}.png')
    picture(32, shape='rounded').save('web/favicon.png')


if __name__ == '__main__':
    main()
