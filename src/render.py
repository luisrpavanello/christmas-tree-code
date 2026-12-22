import os
from functools import lru_cache
from math import cos, pi, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

from scene import colors, fixed, lamps, snow, star

dest = Path(__file__).resolve().parents[1] / "assets" / "christmas.gif"
font_path = os.getenv("TREE_FONT", "/System/Library/Fonts/Menlo.ttc")

W, H = 900, 610
bg = (6, 14, 30)
base = Image.new("RGB", (W, H), bg)
d = ImageDraw.Draw(base)


@lru_cache(None)
def font(size):
    return ImageFont.truetype(
        font_path, size, index=1 if font_path.endswith(".ttc") else 0
    )


def put(x, y, s, c, size=16):
    d.text((round(x), round(y)), s, c, font=font(size), anchor="mm")


def mix(a, b, v):
    return tuple(round(i + (j - i) * v) for i, j in zip(a, b))


for glyph in fixed:
    put(*glyph)
frames = []
for frame in range(48):
    t = frame / 48 * 2 * pi
    im = base.copy()
    d = ImageDraw.Draw(im)
    for x, y, c, r, p in snow:
        h = (y + frame * 510 / 48) % 510
        w = x + 10 * sin(t + p)
        v = min(
            1,
            h / 22,
            (510 - h) / 35,
            max(0, (abs(w - 450) - min(222, 55 + h * 0.4)) / 30),
        )
        if h > 359 and abs(w - 450) > 265:
            v *= max(0, (407 - h) / 48)
        if v > 0:
            put(
                w,
                h,
                c,
                mix(
                    bg,
                    (156, 205, 252),
                    v * (0.25 + 0.65 * (0.5 + 0.5 * cos(p + 2 * t))),
                ),
                r,
            )
    light = Image.new("RGB", im.size)
    ld = ImageDraw.Draw(light)
    for k, (x, y, c) in enumerate(lamps):
        v = (0.5 + 0.5 * cos(t * (2 + k % 3) + k * 2.39)) ** 1.65
        col = colors[k % 5]
        ld.text(
            (round(x), round(y)),
            c,
            mix((0, 0, 0), col, v),
            font=font(19),
            anchor="mm",
            stroke_width=1,
        )
        put(
            x,
            y,
            c,
            mix((19, 90, 78), mix(col, (255, 255, 255), v**4 * 0.62), min(1, 1.9 * v)),
            19,
        )
    pulse = (0.5 + 0.5 * cos(2 * t)) ** 1.6
    for i, s in enumerate(star):
        for j, c in enumerate(s):
            x, y = round(450 + (j - (len(s) - 1) / 2) * 8.5), 18 + i * 12
            v = 0.08 + 0.82 * pulse + 0.10 * (0.5 + 0.5 * sin(t * 3 + i + j))
            ld.text(
                (x, y),
                c,
                mix((0, 0, 0), (183, 92, 10), v),
                font=font(15),
                anchor="mm",
                stroke_width=1,
            )
            put(x, y, c, mix((211, 123, 14), (255, 255, 219), v), 15)
    for radius, strength in [(12, 1.25), (5, 1.3), (2, 0.6)]:
        halo = light.filter(ImageFilter.GaussianBlur(radius)).point(
            lambda x, strength=strength: min(255, round(x * strength))
        )
        im = ImageChops.add(im, halo)
    frames.append(im)
samples = Image.new("RGB", (W * 3, H * 4))
for i in range(12):
    samples.paste(frames[i * 3], (i % 3 * W, i // 3 * H))
pal = samples.quantize(256)
frames = [im.quantize(palette=pal, dither=0) for im in frames]
frames[0].save(
    dest, save_all=True, append_images=frames[1:], loop=0, duration=100, optimize=False
)
