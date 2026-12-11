# Chibi explainer: the Houston noise gap

`houston-noise-gap.mp4` (1920x1080, about 110 s): chibi Carter in a judge's robe explains the § 30-1 day/night gap
proved in `TxLaw/Rules/Houston/Noise.lean`, first as the theory, then the caveats, with the formalization's numbers
from `results/houston/counts.json`. It ends "I'm wearing the robe, but I'm not a lawyer."

Rebuild (everything runs on this Mac; the voice clip never leaves it):

1. Voice: `script.txt` is copied to `~/Code/ai/chibi-maker/holiday/houston-noise.txt`, then with the local ComfyUI up
   at 127.0.0.1:8188, in chibi-maker: `pnpm exec tsx comfy/audio.ts voice --script holiday/houston-noise.txt --takes 2`
   and `uv run comfy/voice_check.py out/holiday/voice/houston-noise` (picks the best take per line).
2. Join the best takes into `work/vo.wav` and `work/timing.json` (0.45 s between lines, 0.5 s more before the caveats).
3. Puppet: in chibi-maker, `pnpm voiceover --audio <here>/work/vo.wav --script holiday/houston-noise.txt
   --character carter-judge --style anime --framing full --gestures auto --x 0.85 --bg transparent --out <here>/work/chibi.webm`
   (`carter-judge` is the robe costume in chibi-maker's `src/render/costume.ts`).
4. `uv run --with pillow python video/noise/build.py` (or `--still 12,40` for single frames).

Thumbnails: `uv run --with pillow python video/noise/thumb.py` writes `thumb-1920x1080.png` (LinkedIn video cover)
and `thumb-1200x627.png` (LinkedIn link card).
