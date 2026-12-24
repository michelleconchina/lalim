"""Draws the Lalim app icon: three fanned cards in the level colours.

Usage: python3 make_icon.py <out_dir>
Writes icon.png, icon_uat.png (opaque, full bleed) and
foreground.png, foreground_uat.png (transparent, Android adaptive safe zone),
splash.png and splash_android12.png (launch screen).
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SIZE = 1024
SS = 4  # supersampling
BG = (44, 44, 44)  # level 3 charcoal
CARDS = [
    # (fill, outline, angle)
    ((238, 237, 254), None, 16),   # level 2 lavender, back right
    ((250, 238, 218), None, -14),  # level 1 cream, back left
]
FRONT = (250, 250, 248)
FRONT_INK = (99, 56, 6)  # level 1 brown
UAT_BAND = (239, 159, 39)
SERIF = "/System/Library/Fonts/Supplemental/Georgia Bold.ttf"
SANS = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"


def card_layer(canvas, w, h, fill, angle, cx, cy, letter=None):
    pad = int(0.25 * max(w, h))
    layer = Image.new("RGBA", (w + 2 * pad, h + 2 * pad), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    r = int(w * 0.12)
    # soft shadow
    shadow = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (pad + w * 0.02, pad + h * 0.03, pad + w * 1.02, pad + h * 1.03),
        r, fill=(0, 0, 0, 90))
    layer = Image.alpha_composite(layer, shadow)
    d = ImageDraw.Draw(layer)
    d.rounded_rectangle((pad, pad, pad + w, pad + h), r, fill=fill)
    if letter:
        font = ImageFont.truetype(SERIF, int(h * 0.62))
        d.text((pad + w / 2, pad + h * 0.52), letter, font=font,
               fill=FRONT_INK, anchor="mm")
    layer = layer.rotate(angle, resample=Image.BICUBIC, expand=True)
    canvas.alpha_composite(
        layer, (int(cx - layer.width / 2), int(cy - layer.height / 2)))


def draw(scale, uat, opaque):
    S = SIZE * SS
    img = Image.new("RGBA", (S, S), BG + (255,) if opaque else (0, 0, 0, 0))
    cx, cy = S / 2, S * (0.47 if uat and opaque else 0.5)
    w, h = int(S * 0.40 * scale), int(S * 0.54 * scale)
    for fill, _, angle in CARDS:
        dx = S * 0.09 * scale * (1 if angle > 0 else -1)
        card_layer(img, w, h, fill, angle, cx + dx, cy - S * 0.06 * scale, None)
    card_layer(img, w, h, FRONT, 0, cx, cy + S * 0.01 * scale, "L")
    if uat:
        band_h = S * (0.17 if opaque else 0.12)
        top = S - band_h if opaque else cy + h * 0.38
        d = ImageDraw.Draw(img)
        if opaque:
            d.rectangle((0, top, S, S), fill=UAT_BAND)
            fy = top + band_h * 0.46
        else:
            bw = w * 1.25
            d.rounded_rectangle((cx - bw / 2, top, cx + bw / 2, top + band_h),
                                band_h * 0.3, fill=UAT_BAND)
            fy = top + band_h / 2
        font = ImageFont.truetype(SANS, int(band_h * 0.62))
        d.text((cx, fy), "UAT", font=font, fill=(40, 28, 10), anchor="mm")
    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    return img.convert("RGB") if opaque else img


out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
draw(1.0, False, True).save(out / "icon.png")
draw(1.0, True, True).save(out / "icon_uat.png")
# Adaptive foreground: keep everything inside the central ~60% safe zone.
draw(0.62, False, False).save(out / "foreground.png")
draw(0.62, True, False).save(out / "foreground_uat.png")


def splash():
    """Cards plus a 'lalim' wordmark, transparent, sized for 4x density."""
    cards = draw(1.0, False, False).crop(
        draw(1.0, False, False).getbbox())
    cards = cards.resize((480, int(480 * cards.height / cards.width)),
                         Image.LANCZOS)
    font = ImageFont.truetype(SERIF, 150)
    gap, text_h = 70, 150
    img = Image.new("RGBA", (640, cards.height + gap + text_h + 40),
                    (0, 0, 0, 0))
    img.alpha_composite(cards, ((640 - cards.width) // 2, 0))
    ImageDraw.Draw(img).text((320, cards.height + gap + text_h // 2), "lalim",
                             font=font, fill=(250, 250, 248), anchor="mm")
    return img


def splash_android12():
    """Android 12+: 1152px canvas, art inside the central 768px circle."""
    img = Image.new("RGBA", (1152, 1152), (0, 0, 0, 0))
    cards = draw(1.0, False, False)
    cards = cards.crop(cards.getbbox())
    cards.thumbnail((520, 520), Image.LANCZOS)
    img.alpha_composite(
        cards, ((1152 - cards.width) // 2, (1152 - cards.height) // 2))
    return img


splash().save(out / "splash.png")
splash_android12().save(out / "splash_android12.png")
print("ok")
