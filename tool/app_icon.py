"""Draws the app's icon for every platform from the one drawing in this file.

Usage: python tool/app_icon.py [--chrome PATH]

Chrome, Chromium or Edge turns the drawing into pictures; nothing else is
needed. Every picture it writes is listed in `pictures`.
"""
import base64
import json
import math
import pathlib
import re
import shutil
import struct
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent

# Ring and disc on white, then on a dark ground.
COLORS = {
    'blue': ('#3a5a98', '#22304d', '#6d92dc', '#31497a'),
    'red': ('#e30613', '#be1622', '#e30613', '#be1622'),
    'persimmon': ('#f0803e', '#e4552c', '#f0803e', '#d94f28'),
    'pine': ('#4a8c77', '#2c5a4d', '#62ab93', '#2f6656'),
}

# On a square of 1024: the gate, and the eyes and smile between its legs.
GATE = ('M256.750 275.500H767.150V360.200H708.300C708.850 482.300 734.150 587.900 777.050 673.150'
        'L717.100 749.050C660.450 649.500 625.800 509.800 624.150 360.200H401.950C400.300 509.800 '
        '364.550 649.500 308.450 749.050L248.500 673.150C290.850 587.900 316.150 482.300 316.700 360.200H256.750Z')
FACE = ('M448 529C473 529 475.500 573.400 470.500 586.350C463 606.700 433 606.700 425.500 584.500'
        'C420.500 562.300 423 529 448 529ZM576 529C601 529 603.500 573.400 598.500 586.350'
        'C591 606.700 561 606.700 553.500 584.500C548.500 562.300 551 529 576 529Z'
        'M469 650C474 645 478 648 486 655Q512 672.500 538 655C546 648 550 645 555 650'
        'C559 655 556 657 552 661Q512 701.700 472 661C468 657 465 655 469 650Z')

# Bigger, for a place of a few pixels.
SMALL = (f'<g transform="translate(512 512) scale(1.08) translate(-512 -512)"><path d="{GATE}"/>'
         f'<path d="{FACE}" transform="translate(512 600) scale(1.16) translate(-512 -600)"/></g>')


def ring(color, radius=452):
    """A disc shaded with a pencil, twice over along its two long edges."""
    seed = 5

    def rnd():
        nonlocal seed
        seed = seed * 16807 % 2147483647
        return seed / 2147483647

    lines = []

    def stroke(offset, degrees, width):
        angle = math.radians(degrees)
        ux, uy = math.cos(angle), math.sin(angle)
        half = math.sqrt(max(0, radius * radius - offset * offset))
        start, end = -half - rnd() * 7 + 3, half + rnd() * 7 - 3
        x, y = 512 - uy * offset, 512 + ux * offset
        lines.append(f'<path d="M{x + ux * start:.1f} {y + uy * start:.1f}L{x + ux * end:.1f} {y + uy * end:.1f}" '
                     f'stroke-width="{width:.2f}"/>')

    offset = -radius + 5
    while offset < radius - 4:
        stroke(offset, -30, 3.9 * (0.8 + rnd() * 0.5))
        offset += 5.4 * (0.84 + rnd() * 0.32)
    for side in (-1, 1):
        for _ in range(30):
            stroke(side * (radius - 8 - rnd() * 96), -30 + (rnd() - 0.5) * 7, 3.9 * (0.7 + rnd() * 0.5))
    return f'<g stroke="{color}" stroke-linecap="round">{"".join(lines)}</g>'


def drawing(ring_color, disc_color, paper='#fff', small=False):
    """Ring, disc, gate and face. Small ones have a plain ring and a bigger face."""
    if not small:
        return (f'{ring(ring_color)}<circle cx="512" cy="512" r="366" fill="{disc_color}"/>'
                f'<path d="{GATE}{FACE}" fill="{paper}"/>')
    return (f'<circle cx="512" cy="512" r="486" fill="{ring_color}"/><circle cx="512" cy="512" r="410" fill="{disc_color}"/>'
            f'<g fill="{paper}">{SMALL}</g>')


def svg(body, width=1024, height=1024, left=0, top=0):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{left} {top} {width} {height}">{body}</svg>'


def scaled(body, k):
    return f'<g transform="translate(512 512) scale({k}) translate(-512 -512)">{body}</g>'


def square(body):
    return svg(f'<rect width="1024" height="1024" fill="#fff"/>{body}')


def coin(body):
    """The drawing by itself, white between the pencil's strokes."""
    return svg(f'<circle cx="512" cy="512" r="450" fill="#fff"/>{body}')


def tile(body):
    """macOS's icon grid: a rounded square of 824 with the system's soft shadow."""
    return svg('<defs><filter id="s" x="-10%" y="-10%" width="120%" height="125%"><feDropShadow dx="0" dy="10" '
               'stdDeviation="10" flood-opacity=".3"/></filter></defs>'
               '<rect x="100" y="92" width="824" height="824" rx="185.4" fill="#fff" filter="url(#s)"/>'
               f'<g transform="translate(0 -8)">{scaled(body, 0.8)}</g>')


def stencil():
    """One color, the gate and the face cut out of the disc: Android's themed icons."""
    disc = '<circle cx="512" cy="512" r="366"'
    return ('<mask id="d"><path d="M0 0H1024V1024H0Z" fill="#fff"/>' + disc + '/></mask>'
            '<mask id="g"><path d="M0 0H1024V1024H0Z" fill="#fff"/><path d="' + GATE + FACE + '"/></mask>'
            f'<g mask="url(#d)">{ring("#fff")}</g>' + disc + ' fill="#fff" mask="url(#g)"/>')


def status():
    """Android's notifications: the same cut out of a plain disc."""
    return (f'<mask id="m"><path d="M0 0H1024V1024H0Z" fill="#fff"/>{SMALL}</mask>'
            '<circle cx="512" cy="512" r="486" fill="#fff" mask="url(#m)"/>')


def banner(body):
    """Android TV's: the icon and the app's name, 320 by 180."""
    font = base64.b64encode((ROOT / 'packages/shiori/assets/fonts/Figtree/Figtree-Variable.ttf').read_bytes()).decode()
    return svg(f'<style>@font-face{{font-family:F;font-weight:300 900;src:url(data:font/ttf;base64,{font})}}</style>'
               '<rect width="320" height="180" fill="#fff"/>'
               f'<g transform="translate(14 26) scale(.125)">{body}</g>'
               f'<text x="146" y="102" font-family="F" font-weight="700" font-size="36" fill="{COLORS["blue"][1]}">Tabiyomi</text>',
               320, 180)


def pictures():
    """Every picture: its path, width, height and drawing."""
    android = 'android/app/src/main/res'
    for color, (on_white, disc, on_dark, dark_disc) in COLORS.items():
        art, small = drawing(on_white, disc), drawing(on_white, disc, small=True)
        catalog = 'AppIcon' if color == 'blue' else f'AppIcon-{color}'
        base = f'ios/Runner/Assets.xcassets/{catalog}.appiconset/Icon-App-1024x1024@1x'
        yield f'{base}.png', 1024, 1024, square(art)
        # iOS puts its own ground under these two, and colors the gray one.
        yield f'{base}-dark.png', 1024, 1024, svg(drawing(on_dark, dark_disc))
        yield f'{base}-tinted.png', 1024, 1024, svg(drawing('#b8b8b8', '#4a4a4a'))
        yield f'assets/app_icons/tabiyomi-{color}.png', 512, 512, coin(art)
        suffix = '' if color == 'blue' else f'_{color}'
        for density, size in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
            folder, layer = f'{android}/mipmap-{density}', size * 9 // 4
            yield f'{folder}/launcher_icon{suffix}.png', size, size, coin(art)
            # A layer is 108 dp wide, of which a circle of 66 is always seen.
            yield f'{folder}/launcher_foreground{suffix}.png', layer, layer, svg(scaled(art, 0.68))
            if color == 'blue':
                yield f'{folder}/launcher_monochrome.png', layer, layer, svg(scaled(stencil(), 0.68))
                yield f'{android}/drawable-{density}/notification.png', size // 2, size // 2, svg(status())
        if color == 'blue':
            for size in (16, 32, 64, 128, 256, 512, 1024):
                yield (f'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{size}.png', size, size,
                       tile(small if size <= 32 else art))
            for size in (16, 20, 24, 32, 40, 48, 64, 96, 128, 256):
                yield f'windows/runner/resources/app_icon.ico#{size}', size, size, coin(art) if size > 32 else svg(small)
            for size in (16, 32, 64, 128, 256, 512):
                yield (f'linux/packaging/icons/hicolor/{size}x{size}/apps/tabiyomi.png', size, size,
                       coin(art) if size > 32 else svg(small))
            yield f'{android}/drawable-xhdpi/tv_banner.png', 320, 180, banner(art)
            yield 'assets/app_icons/mark.png', 535, 480, svg(f'<path d="{GATE}{FACE}"/>', 529.2, 474.8, 248.2, 274.9)


def render(chrome, wanted):
    """The pictures as PNG files, in the order of [wanted]."""
    tags = ''.join(
        f'<img width="{w}" height="{h}" src="data:image/svg+xml;base64,'
        + base64.b64encode(body.replace('<svg ', f'<svg width="{w}" height="{h}" ', 1).encode()).decode() + '">'
        for _, w, h, body in wanted)
    page = f'''<!DOCTYPE html><body>{tags}<script>onload = () => {{
      document.body.textContent = JSON.stringify([...document.images].map(i => {{
        const canvas = document.createElement('canvas');
        canvas.width = i.width; canvas.height = i.height;
        canvas.getContext('2d').drawImage(i, 0, 0, i.width, i.height);
        return canvas.toDataURL('image/png').split(',')[1];
      }}));
    }}</script>'''
    folder = pathlib.Path(tempfile.mkdtemp(prefix='app-icon-'))
    try:
        (folder / 'page.html').write_text(page, encoding='utf-8')
        out = subprocess.run(
            [chrome, '--headless=new', '--disable-gpu', '--no-first-run', f'--user-data-dir={folder / "profile"}',
             '--dump-dom', (folder / 'page.html').as_uri()],
            capture_output=True, encoding='utf-8', timeout=120, check=True,
            creationflags=getattr(subprocess, 'CREATE_NO_WINDOW', 0)).stdout
    finally:
        shutil.rmtree(folder, ignore_errors=True)
    return [base64.b64decode(p) for p in json.loads(re.search(r'<body>(.*?)</body>', out, re.DOTALL)[1])]


def ico(frames):
    """A Windows icon of PNG [frames], (size, bytes) each."""
    head, body = struct.pack('<HHH', 0, 1, len(frames)), b''
    for size, png in frames:
        head += struct.pack('<BBBBHHII', size % 256, size % 256, 0, 0, 1, 32, len(png), 6 + 16 * len(frames) + len(body))
        body += png
    return head + body


def main(argv):
    if argv and argv[0] != '--chrome':
        print(__doc__)
        return 0 if argv[0] in ('-h', '--help') else 2
    chrome = argv[1] if argv else next((p for p in (
        shutil.which('google-chrome'), shutil.which('chromium'), shutil.which('msedge'),
        r'C:\Program Files\Google\Chrome\Application\chrome.exe',
        r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
        '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    ) if p and pathlib.Path(p).exists()), None)
    if not chrome:
        print('No Chrome found: pass --chrome PATH')
        return 1
    wanted = list(pictures())
    icons = {}
    for (path, size, _, _), png in zip(wanted, render(chrome, wanted), strict=True):
        name, _, frame = path.partition('#')
        if frame:
            icons.setdefault(name, []).append((size, png))
            continue
        (ROOT / name).parent.mkdir(parents=True, exist_ok=True)
        (ROOT / name).write_bytes(png)
    for name, frames in icons.items():
        (ROOT / name).write_bytes(ico(frames))
    print(f'{len(wanted)} pictures drawn')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
