#!/usr/bin/env python3
"""LinkedIn thumbnail cards for houston-noise-gap.mp4.

usage: uv run --with pillow python video/noise/thumb.py
Writes thumb-1920x1080.png (video cover) and thumb-1200x627.png (link card) next to this file. The puppet is the
pointing frame of work/chibi.webm (46 s), pulled by build.py's inputs; run build.py's steps first.
"""
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
WORK = HERE / "work"
BG0, BG1, GRID = (14, 20, 30), (24, 34, 52), (28, 40, 58)
FG, MUTED = (236, 240, 246), (150, 164, 182)
DAY, NIGHT, GAP, PANEL = (255, 198, 84), (92, 132, 255), (255, 82, 92), (30, 42, 60)
INK = (14, 20, 30)
BOLD = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
REG = "/System/Library/Fonts/Supplemental/Arial.ttf"


def chibi():
    f = WORK / "chibi-46.png"
    if not f.exists():
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-c:v", "libvpx-vp9", "-ss", "46", "-i", str(WORK / "chibi.webm"),
                        "-frames:v", "1", str(f)], check=True)
    im = Image.open(f).convert("RGBA")
    return im.crop(im.getbbox())


def card(w, h):
    s = h / 1080  # everything is laid out at 1080 high and scaled
    S = lambda v: int(round(v * s))
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        u = y / h
        d.line([(0, y), (w, y)], fill=tuple(int(BG0[i] + (BG1[i] - BG0[i]) * u) for i in range(3)))
    for x in range(0, w, S(60)):
        d.line([(x, 0), (x, h)], fill=GRID)
    for y in range(0, h, S(60)):
        d.line([(0, y), (w, y)], fill=GRID)
    img = img.convert("RGBA")
    d = ImageDraw.Draw(img)
    F = lambda size, bold=True: ImageFont.truetype(BOLD if bold else REG, S(size))

    # the puppet, left, standing on the bottom edge with a soft spotlight behind it
    pup = chibi()
    ph = S(1000)
    pup = pup.resize((int(pup.width * ph / pup.height), ph), Image.LANCZOS)
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    cx, cy = S(330), S(560)
    for r in range(S(460), 0, -S(12)):
        gd.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(255, 198, 84, int(26 * (1 - r / S(460)))))
    img.alpha_composite(glow)
    img.alpha_composite(pup, (max(S(20), cx - pup.width // 2 + S(40)), h - ph - S(10)))

    x0 = int(w * 0.4) if w / h > 1.7 else int(w * 0.43)
    right = w - S(70)
    d = ImageDraw.Draw(img)
    d.text((x0, S(120)), "I FORMALIZED HOUSTON'S CITY CODE IN LEAN.", font=F(34), fill=DAY)
    d.text((x0, S(165)), "THE PROOF FOUND THIS:", font=F(34), fill=MUTED)
    d.text((x0 - S(8), S(225)), "118 seconds", font=F(170), fill=GAP)
    d.text((x0, S(425)), "a day with no decibel", font=F(78), fill=FG)
    d.text((x0, S(515)), "limit for homes", font=F(78), fill=FG)

    # the evening strip: daytime | ? | nighttime
    by, bh = S(660), S(110)
    bw = right - x0
    cuts = [x0, x0 + int(bw * 0.38), x0 + int(bw * 0.62), right]
    for (a, b, col, lab) in [(0, 1, DAY, "DAY ends 10:00 p.m."), (1, 2, GAP, "?"), (2, 3, NIGHT, "NIGHT starts 10:01")]:
        d.rounded_rectangle((cuts[a] + (S(4) if a else 0), by, cuts[b] - (S(4) if b < 3 else 0), by + bh), S(14), fill=col)
        d.text(((cuts[a] + cuts[b]) / 2, by + bh / 2), lab, font=F(48 if lab == "?" else 30), fill=INK, anchor="mm")
    d.text((x0, by + bh + S(26)), "Houston Code § 30-1 and § 30-5  ·  checked in Lean 4", font=F(30, False), fill=MUTED)

    # disclaimer pill
    t = "Not legal advice · I'm not a lawyer · caveats in the video"
    f = F(30, False)
    tw = d.textlength(t, font=f)
    py = h - S(110)
    d.rounded_rectangle((x0, py, x0 + tw + S(56), py + S(64)), S(32), fill=PANEL, outline=DAY, width=max(2, S(3)))
    d.text((x0 + S(28), py + S(32)), t, font=f, fill=FG, anchor="lm")
    return img.convert("RGB")


if __name__ == "__main__":
    for w, h in [(1920, 1080), (1200, 627)]:
        out = HERE / f"thumb-{w}x{h}.png"
        card(w, h).save(out, optimize=True)
        print(out)
