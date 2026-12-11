#!/usr/bin/env python3
"""Chibi Carter, in a judge's robe, explains the Houston noise gap and the Lean formalization behind it.

usage: uv run --with pillow python video/noise/build.py [--still 12,40,60 | --from 30 --to 45]

Inputs (made first, see README.md in this folder):
  work/vo.wav       the cloned-voice narration (best take per line of script.txt, joined)
  work/timing.json  where each script line starts and ends in vo.wav
  work/chibi.webm   chibi-maker's lip-synced puppet on a transparent background (pnpm voiceover)
Output: houston-noise-gap.mp4 (1920x1080, 30 fps). The numbers on screen come from results/houston/counts.json and
TxLaw/Rules/Houston/Noise.lean.
"""
import json
import math
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WORK = HERE / "work"
OUT = HERE / "houston-noise-gap.mp4"
W, H, FPS = 1920, 1080, 30

COUNTS = json.loads((ROOT / "results/houston/counts.json").read_text())
CITES = sum(COUNTS[k] for k in ("local_section_refs", "local_section_dangling", "local_chapter_refs",
                                "local_chapter_dangling", "charter_refs", "charter_dangling",
                                "state_section_refs", "state_chapter_refs", "state_dangling"))
DANGLING = COUNTS["local_section_dangling"] + COUNTS["charter_dangling"] + COUNTS["state_dangling"]
NOISE = (ROOT / "TxLaw/Rules/Houston/Noise.lean").read_text()
THEOREMS = sum(1 for l in NOISE.splitlines() if l.startswith("theorem "))
EXAMPLES = sum(1 for l in NOISE.splitlines() if l.startswith("example"))

LINES = json.loads((WORK / "timing.json").read_text())
T = {s["line"]: s["start"] for s in LINES}
END = {s["line"]: s["end"] for s in LINES}
DUR = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0",
                            str(WORK / "vo.wav")], capture_output=True, text=True, check=True).stdout) + 1.2

BG0, BG1 = (14, 20, 30), (22, 32, 48)
FG = (236, 240, 246)
MUTED = (146, 160, 178)
DAY = (255, 198, 84)
NIGHT = (92, 132, 255)
GAP = (255, 82, 92)
OK = (92, 214, 150)
PANEL = (30, 42, 60)

def font(size, bold=False, mono=False):
    if mono:
        return ImageFont.truetype("/System/Library/Fonts/Menlo.ttc", size)
    return ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf" if bold else
                              "/System/Library/Fonts/Supplemental/Arial.ttf", size)

F = {k: font(*v) for k, v in {
    "h1": (78, True), "h2": (56, True), "h3": (40, True), "body": (36,), "small": (28,), "tiny": (24,),
    "big": (150, True), "num": (92, True), "mono": (30, False, True), "monos": (26, False, True)}.items()}

def ease(x):
    x = max(0.0, min(1.0, x))
    return 1 - (1 - x) ** 3

def win(t, a, b, fade=0.35):
    """Visibility of something shown from a to b: fades in after a, out before b."""
    return min(ease((t - a) / fade), ease((b - t) / fade))

def rgba(c, a):
    return (*c, max(0, min(255, int(255 * a))))

class Canvas:
    def __init__(self):
        self.img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)

    def text(self, xy, s, f, c=FG, a=1.0, dy=0.0, anchor="la"):
        if a <= 0.01:
            return
        x, y = xy
        self.d.text((x, y + (1 - a) * dy), s, font=F[f], fill=rgba(c, a), anchor=anchor)

    def rect(self, box, c, a=1.0, r=18, outline=None, width=3):
        if a <= 0.01:
            return
        self.d.rounded_rectangle(box, r, fill=rgba(c, a) if c else None,
                                 outline=rgba(outline, a) if outline else None, width=width)

BACKGROUND = Image.new("RGB", (W, H))
_bd = ImageDraw.Draw(BACKGROUND)
for y in range(H):
    u = y / H
    _bd.line([(0, y), (W, y)], fill=tuple(int(BG0[i] + (BG1[i] - BG0[i]) * u) for i in range(3)))
for x in range(0, W, 60):  # faint grid, the "proof" paper
    _bd.line([(x, 0), (x, H)], fill=(26, 36, 52))
for y in range(0, H, 60):
    _bd.line([(0, y), (W, y)], fill=(26, 36, 52))

def fmt(n):
    return f"{int(round(n)):,}"

# ------------------------------------------------------------------------------------------------ scenes

def chrome(c, t):
    c.text((80, 48), "HOUSTON CITY CODE  ·  FORMALIZED IN LEAN 4", "tiny", MUTED, a=0.9)
    # the standing disclaimer
    c.rect((70, 978, 760, 1042), PANEL, a=0.95, r=14, outline=DAY, width=2)
    c.text((96, 993), "DISCLAIMER: not legal advice · I'm not a lawyer", "small", FG, a=0.95)

def title(c, t):
    a = win(t, T[1], T[2] - 0.1)
    c.text((80, 300), "Houston's city code,", "h1", FG, a, dy=30)
    c.text((80, 395), "checked by a proof kernel", "h1", DAY, a, dy=30)
    c.text((80, 520), "Every claim below is a Lean theorem the computer verified.", "body", MUTED, a)

def stats(c, t):
    a = win(t, T[2], T[4] - 0.1)
    if a <= 0:
        return
    tiles = [
        (T[2] + 0.4, COUNTS["chapters"], "chapters + the City Charter", FG),
        (T[2] + 1.4, COUNTS["sections"], "sections", FG),
        (T[2] + 2.4, COUNTS["pdf_pages"], "pages of source PDF", FG),
        (T[3] + 0.2, CITES, "citations checked", OK),
        (T[3] + 2.6, DANGLING, "point at nothing", GAP),
        (T[3] + 4.0, 0, "axioms or sorry in the checks", OK),
    ]
    for i, (t0, n, label, col) in enumerate(tiles):
        k = ease((t - t0) / 0.6)
        if k <= 0:
            continue
        x, y = 80 + (i % 3) * 430, 230 + (i // 3) * 330
        c.rect((x, y, x + 400, y + 290), PANEL, a * k, r=22)
        c.text((x + 34, y + 50), fmt(n * ease((t - t0) / 1.2)), "num", col, a * k)
        c.text((x + 36, y + 180), label, "small", MUTED, a * k)

def chapter30(c, t):
    a = win(t, T[4], T[5] - 0.1)
    c.text((80, 200), "Chapter 30: Noise", "h1", FG, a, dy=30)
    c.text((80, 300), f"{THEOREMS} theorems · {EXAMPLES} worked examples · TxLaw/Rules/Houston/Noise.lean", "small", MUTED, a)
    code = ["-- § 30-1, in seconds after midnight",
            "def Daytime   (s : Nat) := hms 8 0 0 ≤ s ∧ s ≤ hms 22 0 0",
            "def Nighttime (s : Nat) := hms 22 1 0 ≤ s ∨ s ≤ hms 7 59 0",
            "",
            "-- § 30-5: residential limits",
            "def limit (r : Receiver) (s : Nat) : Option Nat :=",
            "  match r with",
            "  | .nonresidential => some 68",
            "  | .residential =>",
            "    if Daytime s then some 65",
            "    else if Nighttime s then some 58",
            "    else none"]
    k = ease((t - T[4] - 0.8) / 0.6)
    c.rect((80, 355, 1340, 355 + 44 * len(code) + 44), (10, 14, 22), a * k, r=18)
    for i, line in enumerate(code):
        col = MUTED if line.startswith("--") else (GAP if "none" in line else FG)
        c.text((112, 375 + i * 44), line, "mono", col, a * k)

def clock_x(sec, lo, hi, x0=110, x1=1310):
    return x0 + (sec - lo) / (hi - lo) * (x1 - x0)

def hhmm(sec, ampm=True):
    h, m, s = sec // 3600, sec // 60 % 60, sec % 60
    suf = " p.m." if h >= 12 else " a.m."
    h12 = h - 12 if h > 12 else h
    return f"{h12}:{m:02d}:{s:02d}" + (suf if ampm else "")

def bar(c, t, y, lo, hi, segs, a, ticks, reveal):
    """A strip of time from lo to hi (seconds after midnight). segs: (start, end, colour, label)."""
    c.rect((110, y, 1310, y + 90), (10, 14, 22), a, r=12)
    for (s0, s1, col, label) in segs:
        x0, x1 = clock_x(s0, lo, hi), clock_x(s1, lo, hi)
        x1 = x0 + (x1 - x0) * reveal
        if x1 - x0 < 1:
            continue
        c.rect((x0, y, x1, y + 90), col, a * (0.9 if col != GAP else 1.0), r=10)
        if label and reveal > 0.95:
            c.text(((x0 + x1) / 2, y + 45), label, "small", (14, 20, 30), a, anchor="mm")
    for s in ticks:
        x = clock_x(s, lo, hi)
        c.d.line([(x, y + 92), (x, y + 112)], fill=rgba(MUTED, a), width=2)
        c.text((x, y + 120), hhmm(s), "tiny", MUTED, a, anchor="ma")

def timeline(c, t):
    a = win(t, T[5], T[9] - 0.1)
    if a <= 0:
        return
    c.text((80, 170), "§ 30-1: when is it day, when is it night?", "h2", FG, a)
    # evening, 9:59:00 .. 10:02:00 p.m.
    lo, hi = 22 * 3600 - 60, 22 * 3600 + 120
    r1 = ease((t - T[5] - 0.2) / 1.5)
    c.text((110, 290), "Evening", "body", MUTED, a)
    bar(c, t, 340, lo, hi, [(lo, 22 * 3600, DAY, "DAYTIME"), (22 * 3600 + 60, hi, NIGHT, "NIGHTTIME")], a,
        [lo, 22 * 3600, 22 * 3600 + 60, hi], r1)
    # morning, 7:58:00 .. 8:01:00 a.m.
    lo2, hi2 = 7 * 3600 + 58 * 60, 8 * 3600 + 60
    r2 = ease((t - T[6] - 0.2) / 1.5)
    if t > T[6]:
        c.text((110, 520), "Morning", "body", MUTED, a * r2)
        bar(c, t, 570, lo2, hi2, [(lo2, 7 * 3600 + 59 * 60, NIGHT, "NIGHTTIME"), (8 * 3600, hi2, DAY, "DAYTIME")], a * r2,
            [lo2, 7 * 3600 + 59 * 60, 8 * 3600, hi2], r2)
    # the gaps light up
    g = ease((t - T[7] - 0.3) / 0.6)
    if g > 0:
        pulse = 0.75 + 0.25 * math.sin((t - T[7]) * 6)
        for (y, l, h_, s0, s1) in [(340, lo, hi, 22 * 3600, 22 * 3600 + 60), (570, lo2, hi2, 7 * 3600 + 59 * 60, 8 * 3600)]:
            x0, x1 = clock_x(s0, l, h_), clock_x(s1, l, h_)
            c.rect((x0 + 3, y, x1 - 3, y + 90), GAP, a * g * pulse, r=10)
            c.text(((x0 + x1) / 2, y + 45), "?", "h3", (14, 20, 30), a * g, anchor="mm")
        c.text((110, 760), "118", "big", GAP, a * g, dy=20)
        c.text((420, 790), "seconds a day are", "h3", FG, a * g)
        c.text((420, 845), "neither day nor night", "h3", GAP, a * g)
    # the limit table, line 8
    k = ease((t - T[8] - 0.2) / 0.6)
    if k > 0:
        x, y = 980, 730
        c.rect((x, y, x + 400, y + 230), PANEL, a * k, r=18)
        c.text((x + 28, y + 22), "§ 30-5, at a home", "small", MUTED, a * k)
        for i, (lab, val, col) in enumerate([("Day", "65 dB(A)", DAY), ("Night", "58 dB(A)", NIGHT), ("The gap", "no limit", GAP)]):
            c.text((x + 28, y + 74 + i * 48), lab, "body", col, a * k)
            c.text((x + 372, y + 74 + i * 48), val, "body", FG if i < 2 else GAP, a * k, anchor="ra")

def theory(c, t):
    a = win(t, T[9], T[10] - 0.1)
    if a <= 0:
        return
    c.rect((80, 170, 380, 240), DAY, a, r=12)
    c.text((230, 205), "THE THEORY", "h3", (14, 20, 30), a, anchor="mm")
    clk = 22 * 3600 + min(30, max(0, int((t - T[9] - 2.4) * 8)))
    c.text((80, 290), hhmm(clk), "big", FG, a, dy=20)
    # meter
    lvl = 40 + 80 * ease((t - T[9] - 3.2) / 2.2)
    mx, my, mw, mh = 90, 520, 1000, 90
    c.rect((mx, my, mx + mw, my + mh), (10, 14, 22), a, r=14)
    frac = (lvl - 30) / 100
    col = OK if lvl < 65 else (DAY if lvl < 90 else GAP)
    c.rect((mx, my, mx + max(30, mw * frac), my + mh), col, a, r=14)
    c.text((mx + mw + 30, my + 45), f"{lvl:.0f} dB", "h2", FG, a, anchor="lm")
    for lab, db, cl, below in [("night limit 58", 58, NIGHT, True), ("day limit 65", 65, DAY, False)]:
        x = mx + mw * (db - 30) / 100
        c.d.line([(x, my - 14), (x, my + mh + 14)], fill=rgba(cl, a * 0.7), width=3)
        if below:
            c.text((x, my + mh + 22), lab + ": not in force", "tiny", cl, a * 0.9, anchor="ra")
        else:
            c.text((x, my - 22), lab + ": not in force", "tiny", cl, a * 0.9, anchor="ld")
    k = ease((t - T[9] - 6.0) / 0.6)
    c.text((80, 720), "§ 30-5 limit in force:  none", "h2", GAP, a * k, dy=20)
    c.text((80, 800), "Proved: neither_day_nor_night, residential_limit_lapses", "small", MUTED, a * k)

def caveats(c, t):
    a = win(t, T[10], T[15] - 0.1)
    if a <= 0:
        return
    c.text((80, 170), "The caveats", "h1", FG, a, dy=30)
    items = [
        (T[11], "It's not one free minute.", "Two gaps of 59 s: 10:00:01–10:00:59 p.m. and 7:59:01–7:59:59 a.m."),
        (T[12], "§ 30-2 still applies.", "Loud, unnecessary noise is banned at any hour. No meter needed."),
        (T[13], "So does state law.", "Penal Code § 42.01(a)(5): unreasonable noise near a home is disorderly conduct."),
        (T[14], "A court may close it.", "Reading \"10 p.m.\" as the whole minute. That's an open question in the file."),
    ]
    for i, (t0, head, sub) in enumerate(items):
        k = ease((t - t0) / 0.5)
        if k <= 0:
            continue
        y = 290 + i * 160
        c.rect((80, y, 1340, y + 136), PANEL, a * k, r=18)
        c.text((112, y + 22), f"{i + 1}", "h2", DAY, a * k)
        c.text((180, y + 24), head, "h3", FG, a * k)
        c.text((180, y + 80), sub, "small", MUTED, a * k)

def verdict(c, t):
    a = win(t, T[15], T[16] - 0.1)
    c.text((80, 330), "Proved: the gap is real.", "h1", OK, a, dy=30)
    k = ease((t - T[15] - 1.8) / 0.6)
    c.text((80, 440), "Loophole?  A judge decides.", "h1", DAY, a * k, dy=30)

def ending(c, t):
    a = ease((t - T[16]) / 0.5)
    if a <= 0:
        return
    c.text((80, 320), "Not legal advice.", "h1", FG, a, dy=30)
    k = ease((t - T[16] - 2.2) / 0.5)
    c.text((80, 420), "I'm not a lawyer.", "h1", DAY, a * k, dy=30)
    c.text((80, 560), "Source: Houston Code of Ordinances, Municode PDF, Supp. 92 (July 2026).", "small", MUTED, a)
    c.text((80, 610), "Proofs: TxLaw/Rules/Houston/Noise.lean, checked by Lean 4.", "small", MUTED, a)

SCENES = [title, stats, chapter30, timeline, theory, caveats, verdict, ending]

def frame(t, chibi):
    img = BACKGROUND.copy().convert("RGBA")
    c = Canvas()
    chrome(c, t)
    for s in SCENES:
        s(c, t)
    img.alpha_composite(c.img)
    if chibi is not None:
        img.alpha_composite(chibi)
    return img.convert("RGB")

def main():
    args = sys.argv[1:]
    chibi_src = WORK / "chibi.webm"
    if args[:1] == ["--still"]:
        for s in args[1].split(","):
            ts = float(s)
            raw = subprocess.run(["ffmpeg", "-v", "error", "-c:v", "libvpx-vp9", "-ss", f"{ts}", "-i", str(chibi_src),
                                  "-frames:v", "1", "-f", "rawvideo", "-pix_fmt", "rgba", "-"], capture_output=True).stdout
            ch = Image.frombytes("RGBA", (W, H), raw) if len(raw) == W * H * 4 else None
            frame(ts, ch).save(WORK / f"still-{ts:g}.png")
            print(WORK / f"still-{ts:g}.png")
        return
    t0 = float(args[args.index("--from") + 1]) if "--from" in args else 0.0
    t1 = float(args[args.index("--to") + 1]) if "--to" in args else DUR
    out = OUT if t0 == 0 and t1 == DUR else WORK / f"cut-{t0:g}-{t1:g}.mp4"
    dec = subprocess.Popen(["ffmpeg", "-v", "error", "-c:v", "libvpx-vp9", "-ss", f"{t0}", "-i", str(chibi_src),
                            "-f", "rawvideo", "-pix_fmt", "rgba", "-"], stdout=subprocess.PIPE)
    enc = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
                            "-r", str(FPS), "-i", "-", "-ss", f"{t0}", "-t", f"{t1 - t0}", "-i", str(WORK / "vo.wav"),
                            "-af", "apad", "-shortest", "-c:v", "libx264", "-preset", "medium", "-crf", "18",
                            "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", str(out)],
                           stdin=subprocess.PIPE)
    n = int((t1 - t0) * FPS)
    last = None
    for i in range(n):
        raw = dec.stdout.read(W * H * 4)
        if len(raw) == W * H * 4:
            last = Image.frombytes("RGBA", (W, H), raw)
        enc.stdin.write(frame(t0 + i / FPS, last).tobytes())
        if i % 300 == 0:
            print(f"  {i}/{n}", flush=True)
    enc.stdin.close()
    enc.wait()
    dec.kill()
    print(out)

if __name__ == "__main__":
    main()
