#!/usr/bin/env python3
"""Makes the moving picture and the stills on the landing page from the
patched cartridge, played by a script. Run from the top of the repo, after
`make` in patch/.
"""
import json
import subprocess
import tempfile
from PIL import Image

with tempfile.TemporaryDirectory() as d:
    subprocess.run(["node", "tools/record.mjs", d, "U", "120"], cwd="patch", check=True)
    m = json.load(open(d + "/raw.json"))
    raw = open(d + "/raw.bin", "rb").read()
size = m["W"] * m["H"] * 4
frames = [Image.frombytes("RGBA", (m["W"], m["H"]), raw[i * size:(i + 1) * size]).convert("RGB") for i in range(m["n"])]
colours = Image.new("RGB", (m["W"] * 24, m["H"]))
for i in range(24):
    colours.paste(frames[i * (len(frames) - 1) // 23], (i * m["W"], 0))
colours = colours.quantize(64)
big = [f.quantize(palette=colours, dither=0).resize((640, 424), Image.NEAREST) for f in frames]
big[0].save("site/assets/arcade.gif", save_all=True, append_images=big[1:], duration=[70] * (len(big) - 1) + [1500], loop=0, optimize=True)
frames[m["title"] + 2].resize((640, 424), Image.NEAREST).save("site/assets/room.png", optimize=True)
frames[30].resize((640, 424), Image.NEAREST).save("site/assets/title.png", optimize=True)
print(len(frames), "pictures")
sheet = Image.new("RGB", (6 * 324, 4 * 216))
for i in range(24):
    sheet.paste(frames[i * (len(frames) - 1) // 23].resize((320, 212)), (i % 6 * 324, i // 6 * 216))
sheet.save("patch/build/contact.png")
