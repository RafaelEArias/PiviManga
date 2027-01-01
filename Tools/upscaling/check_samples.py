"""make: draw synthetic test pages. check: validate harness output and build a comparison."""
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 600, 700


def make():
    big = Image.new("L", (W * 4, H * 4), 255)
    d = ImageDraw.Draw(big)
    for y in range(0, H * 4, 16):  # halftone that gets larger towards the bottom
        for x in range(0, W * 2, 16):
            r = 2 + 6 * y / (H * 4)
            d.ellipse((x + 8 - r, y + 8 - r, x + 8 + r, y + 8 + r), fill=0)
    d.rectangle((40, 40, W * 4 - 40, H * 4 - 40), outline=0, width=14)
    d.ellipse((1300, 300, 2250, 1100), fill=255, outline=0, width=12)
    font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 130)
    d.text((1430, 540), "PiviManga\nlectura 2x", font=font, fill=0)
    for i in range(40):
        d.line((1300, 2700, 2350, 1300 + i * 35), fill=0, width=3 + i % 5)
    page = big.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.4))
    page.convert("RGB").save("page.jpg", quality=55)
    Image.open("page.jpg").save("page.png")
    color = Image.new("RGB", (W, H), (40, 90, 200))
    ImageDraw.Draw(color).ellipse((100, 100, 500, 600), fill=(240, 120, 40))
    color.save("color.png")


def check():
    base = Image.open("page.png").convert("RGB")
    bicubic = base.resize((W * 2, H * 2), Image.BICUBIC)
    outs = [Image.open(f"page-{q}.png").convert("RGB") for q in ("fast", "best")]
    for image in outs:
        assert image.size == (W * 2, H * 2), image.size
        a = np.asarray(image).astype(int)
        assert (a.max(2) - a.min(2)).max() <= 3, "output is not gray"
        small = np.asarray(image.resize((W // 4, H // 4), Image.BOX).convert("L")).astype(float)
        ref = np.asarray(base.resize((W // 4, H // 4), Image.BOX).convert("L")).astype(float)
        print("mean tone difference", np.abs(small - ref).mean())
        assert np.abs(small - ref).mean() < 12, "output does not match the page"
    assert np.array_equal(np.asarray(Image.open("color.png").convert("RGB")),
                          np.asarray(Image.open("color-best.png").convert("RGB"))) , "color page was changed"
    sheet = Image.new("RGB", (1500, 1000))
    for row, box in enumerate([(620, 120, 1120, 620), (100, 800, 600, 1300)]):
        for col, image in enumerate([bicubic, *outs]):
            sheet.paste(image.crop(box), (col * 500, row * 500))
    sheet.save("comparison.png")


{"make": make, "check": check}[sys.argv[1]]()
