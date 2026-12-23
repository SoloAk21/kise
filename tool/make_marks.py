"""Makes the faded card marks: assets/marks/<id>.webp from assets/providers/<id>.webp.

A bank card (lib/ui/bank_card.dart) shows the bank's logo large and faint, in one colour. That needs
the shape of the logo without the background it was published on, so each mark is a white picture
whose transparency is the shape. Every mark is centred in the same space, so all cards look alike.

Run after adding or replacing a logo (needs Python with Pillow and numpy):
    python tool/make_marks.py            every logo
    python tool/make_marks.py mpesa cbe  only these
Then look at the result: a logo on a coloured background needs a line in TILES below.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
LOGOS = ROOT / "assets" / "providers"
MARKS = ROOT / "assets" / "marks"

SIZE = 384  # the mark's canvas
INNER = 276  # the longest side of the shape in it (72 %, as the transparent logos have)
WORK = 768  # logos are enlarged to this first, which keeps the edges smooth

# Logos whose own transparency already is the shape.
SHAPES = {
    "abay", "ahadu", "awash", "awashins", "boa", "bunna", "cbe", "coop", "customs", "global",
    "hibret", "hijra", "nib", "nyala", "oromia", "siinqee", "zemen",
}  # fmt: skip

# Logos on a coloured tile. "white": the drawing is the white part of it. A colour: the drawing is
# whatever differs from that colour.
TILES = {
    "amhara": (2, 90, 163),
    "apollo": "white",
    "arifpay": (122, 208, 114),
    "binget": (247, 214, 7),
    "cbebirr": (163, 51, 156),
    "dashen": "white",
    "mpesa": (44, 179, 74),
    "neo": (81, 76, 160),
    "oromiains": (2, 104, 110),
    "starpay": "white",
    "tsehayins": (1, 161, 198),
    "vitabirr": "white",
    "wegagen": (243, 107, 35),
    "yaya": "white",
    "zamzam": (5, 128, 127),
}

# The part of a tile to keep (left, top, right, bottom, of 192), where the rest is not the logo.
CROPS = {
    "mpesa": (0, 0, 192, 129),  # without the strip of small names under it
    "oromiains": (50, 20, 149, 180),  # without the shading of the tile
}

# Decorated corners and small signs that are not the logo, as polygons (of 192).
CUTS = {
    "cbebirr": [[(110, 0), (192, 0), (192, 72)], [(0, 118), (0, 192), (74, 192)]],
    "oromiains": [[(143, 84), (192, 84), (192, 101), (143, 101)]],  # the ®
}


def ramp(x, low, high):
    """0 below [low], 1 above [high], smooth between."""
    t = np.clip((x - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)


def on_white(im):
    page = Image.new("RGBA", im.size, "white")
    page.alpha_composite(im)
    return np.asarray(page.convert("RGB"), dtype=np.float32) / 255


def shape_of(name, im):
    if name in SHAPES:
        return np.asarray(im.getchannel("A"), dtype=np.float32) / 255
    rgb = on_white(im)
    tile = TILES.get(name)
    if tile == "white":
        solid = np.asarray(im.getchannel("A"), dtype=np.float32) / 255  # not a rounded tile's corners
        return ramp(rgb.min(axis=2), 0.45, 0.85) * ramp(solid, 0.9, 1)
    if tile is not None:
        away = np.abs(rgb - np.array(tile, dtype=np.float32) / 255).max(axis=2)
        return ramp(away, 0.14, 0.42)
    # On white paper: the ink is the shape, and darker ink is a little stronger so that a seal keeps
    # its lettering instead of becoming a solid disc.
    ink = ramp(1 - rgb.min(axis=2), 0.10, 0.40)
    dark = 1 - rgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    seen = dark[ink > 0.5]
    low, high = np.percentile(seen, [5, 90])
    tone = np.clip((dark - low) / max(high - low, 0.25), 0, 1)
    return ink * (0.45 + 0.55 * tone)


def make(name):
    im = Image.open(LOGOS / f"{name}.webp").convert("RGBA")
    scale = WORK / im.width
    # Premultiplied, so that enlarging doesn't pull in the hidden colour of transparent pixels.
    im = im.convert("RGBa").resize((WORK, WORK), Image.Resampling.BICUBIC).convert("RGBA")
    keep = Image.new("L", im.size, 0)
    d = ImageDraw.Draw(keep)
    box = CROPS.get(name, (0, 0, WORK / scale, WORK / scale))
    d.rectangle([v * scale for v in box], fill=255)
    for poly in CUTS.get(name, []):
        d.polygon([(x * scale, y * scale) for x, y in poly], fill=0)
    alpha = shape_of(name, im) * (np.asarray(keep) > 0)

    ys, xs = np.where(alpha > 0.12)
    left, top, right, bottom = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
    part = Image.fromarray((alpha[top:bottom, left:right] * 255).round().astype(np.uint8))
    fit = INNER / max(part.size)
    part = part.resize([max(1, round(v * fit)) for v in part.size], Image.Resampling.LANCZOS)
    mask = Image.new("L", (SIZE, SIZE), 0)
    mask.paste(part, ((SIZE - part.width) // 2, (SIZE - part.height) // 2))
    out = Image.new("RGBA", (SIZE, SIZE), "white")
    out.putalpha(mask)
    out.save(MARKS / f"{name}.webp", quality=60, alpha_quality=70, method=6)


def main():
    MARKS.mkdir(exist_ok=True)
    for name in sys.argv[1:] or sorted(p.stem for p in LOGOS.glob("*.webp")):
        make(name)
        print(name)


if __name__ == "__main__":
    main()
