"""Lay six pictures from pictures.mjs side by side.  python3 sheet.py TOP-PREFIX BOTTOM-PREFIX OUT.png"""
import sys
from PIL import Image, ImageDraw, ImageFont
im=[[Image.open(f'{r}{i}.png').convert('RGB') for i in (1,2,3)] for r in sys.argv[1:3]]
w,h=im[0][0].size; w//=2; h//=2; g=14; L=26
out=Image.new('RGB',(3*w+4*g,2*(h+L)+3*g),(24,24,28)); d=ImageDraw.Draw(out)
try: f=ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc',16)
except OSError: f=ImageFont.load_default()
lab=[['The 1982 cartridge: a room','Out to the right','Back to the left: another room'],['Patched: a room','Out to the right','Back to the left: the same room']]
for r in (0,1):
  for c in range(3):
    x=g+c*(w+g); y=g+r*(h+L+g); d.text((x,y),lab[r][c],fill=(235,235,225),font=f); out.paste(im[r][c].resize((w,h),0),(x,y+L-4))
out.save(sys.argv[3])
