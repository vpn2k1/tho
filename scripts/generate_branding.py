from PIL import Image,ImageDraw
from pathlib import Path
p=Path(__file__).resolve().parents[1]/'assets'/'branding';p.mkdir(parents=True,exist_ok=True)
BASE='#0A0A0A';Y=(245,197,24,255);S=1024
fg=Image.new('RGBA',(S,S),(0,0,0,0));d=ImageDraw.Draw(fg)
# "T" mark with ruler ticks
d.rounded_rectangle((270,290,754,400),radius=14,fill=Y)
d.rounded_rectangle((455,290,569,760),radius=14,fill=Y)
for x in range(310,720,52):d.rectangle((x,400,x+14,448 if (x-310)//52%2==0 else 430),fill=Y)
fg.save(p/'app_icon_foreground.png')
icon=Image.new('RGBA',(S,S),BASE);icon.alpha_composite(fg);icon.convert('RGB').save(p/'app_icon.png')
splash=Image.new('RGBA',(S,S),(0,0,0,0));splash.alpha_composite(fg.resize((700,700),Image.Resampling.LANCZOS),(162,162));splash.save(p/'splash_logo.png')
