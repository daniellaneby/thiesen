"""Cuts frames out of a video into one indexed PNG strip for amigeconv.

The frames are stacked top to bottom in one image and share one palette:
index 0 is black (the border colour, COLOR00) and the other 255 colours
are fitted to all the frames at once. No dithering, so a still background
does not shimmer from frame to frame.

Frame numbers count from 1, as in `ffmpeg -i video f%04d.png`.

Usage:
  python tools/mpg2strip.py <video> <first> <last> <step> <out.png>
  e.g. python tools/mpg2strip.py gfx/t1.mpg 241 259 2 gfx/t1wave.png

Needs Pillow and an ffmpeg executable: set FFMPEG to its path, or have
ffmpeg on PATH.
"""

import os
import subprocess
import sys
import tempfile

from PIL import Image


def main():
    if len(sys.argv) != 6:
        sys.exit(__doc__)
    video, first, last, step, out = sys.argv[1], *map(int, sys.argv[2:5]), sys.argv[5]
    ffmpeg = os.environ.get("FFMPEG", "ffmpeg")

    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run([ffmpeg, "-hide_banner", "-loglevel", "error", "-i", video,
                        "-frames:v", str(last), os.path.join(tmp, "f%04d.png")], check=True)
        frames = [Image.open(os.path.join(tmp, f"f{n:04d}.png")).convert("RGB")
                  for n in range(first, last + 1, step)]

    w, h = frames[0].size
    strip = Image.new("RGB", (w, h * len(frames)))
    for i, frame in enumerate(frames):
        strip.paste(frame, (0, i * h))

    fitted = strip.quantize(255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    palette = [0, 0, 0] + fitted.getpalette()[:255 * 3]
    palette_image = Image.new("P", (1, 1))
    palette_image.putpalette(palette)
    strip.quantize(palette=palette_image, dither=Image.Dither.NONE).save(out)

    print(f"{out}: {len(frames)} frames of {w}x{h}, strip {w}x{h * len(frames)}")


if __name__ == "__main__":
    main()
