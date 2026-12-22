"""Lay out the scene once for both the canvas and the GIF."""

import random
from math import cos, sin

random.seed(24)
fixed = []


def put(x, y, s, c, size=16):
    fixed.append([x, y, s, c, size])


for x, y, n in [
    (34, 506, 4),
    (108, 510, 8),
    (182, 510, 4),
    (718, 510, 4),
    (792, 510, 8),
    (866, 510, 4),
]:
    for i in range(n):
        put(
            x,
            y - (n - i) * 12,
            "/" + ("01" * i)[: round(i * 1.35)] + "\\",
            "#22546a" if n < 8 else "#287886",
            12,
        )
    put(x, y, "||", "#387084", 12)
for i in range(96):
    x = 12 + i * 9.2
    y = 531 + 5 * sin(x / 44) + 4 * cos(x / 23)
    put(x, y, random.choice("___~=-_"), "#649db4", 15)
    if random.random() < 0.57:
        put(x, y + 12, random.choice("._-"), "#285174", 13)
for x, col in [(306, "#f57891"), (367, "#75bfff"), (540, "#bd91ff"), (600, "#ffb563")]:
    for i, s in enumerate(["<+>", "[=|=]", "[0|1]", "[=|=]"]):
        put(x, 478 + i * 13, s, col, 15)
for i, s in enumerate(["let x", "x = 1", "x <<= 1", "x <<= 1", "x <<= 1"]):
    put(450, 454 + i * 15, s, "#e5a56a", 17)
rows = [
    "λ",
    "<π>",
    "x + y",
    "2 ** 10",
    "sin(θ) × r",
    "const joy = 1",
    "[0,1,1]",
    "Σ(i²) + √25",
    "snow.map(fall)",
    "if (star) glow()",
    "for (let i of sky)",
    "{peace:true}",
    "a² + b² === c²",
    "lights.map(blink)",
    "Math.cos(t) * Math.PI",
    "while (snow) { wish() }",
    "<Tree lights />",
    "const love = () => ∞",
    "Array.from(stars).map(f)",
    "Promise.all([joy,hope,love])",
    "return { ...world, peace: true };",
]
lamps = []
for n, s in enumerate(rows):
    y = 111 + n * 16.3
    for k, c in enumerate(s):
        x = 450 + (k - (len(s) - 1) / 2) * 12.2
        if c != " " and (k + 2 * n) % 6 == 2:
            lamps.append((x, y, c))
        else:
            put(
                x,
                y,
                c,
                random.choice(["#51ebac", "#25c98b", "#7fffc1", "#38da9a", "#21b791"]),
                17,
            )
    if n in [2, 4, 5, 7, 9, 10, 12, 14, 15, 17, 18, 19, 20]:
        for side in [-1, 1]:
            lamps.append(
                (450 + side * (len(s) + 1) * 12.2 / 2, y, random.choice("πλΣ01#%&@$+"))
            )
for k, c in enumerate('console.log("Merry Christmas!");'):
    put(
        450 + (k - 15.5) * 12,
        577,
        c,
        "#8bd5ff" if k < 7 else "#ffc96c" if 12 <= k <= 29 else "#e8f4ff",
        19,
    )
snow = [
    (
        random.randrange(10, 890),
        random.randrange(510),
        random.choice("01+*.*×{};<>"),
        random.randrange(10, 17),
        random.random() * 6,
    )
    for _ in range(115)
]
colors = [
    (255, 87, 111),
    (255, 202, 52),
    (85, 185, 255),
    (254, 120, 255),
    (255, 151, 66),
]
star = ["*", "/+\\", "+++=+*+=+++", "<*0*1*>", "/1*0\\", "/*/ \\*\\", "*     *"]


def wide_scene():
    """Extend the snow and ground into the margins of widescreen displays."""
    fixed_wide = fixed.copy()
    snow_wide = snow.copy()
    rng = random.Random(25)
    for side in [-1, 1]:
        for i in range(16):
            snow_wide.append(
                (
                    450 + side * rng.randrange(451, 540),
                    rng.randrange(510),
                    rng.choice("10*+;"),
                    13,
                    rng.random() * 6,
                )
            )
        for i in range(10):
            fixed_wide.append(
                [450 + side * (446 + i * 9), 532 + 3 * sin(i / 3), "_", "#649db4", 15]
            )
    return fixed_wide, lamps, snow_wide, colors, star
