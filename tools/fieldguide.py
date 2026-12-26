"""Generate a contact sheet from the actual in-game companion glyphs."""
import json
from PIL import Image,ImageDraw,ImageFont
art=json.load(open("build/art.json"))
im=Image.new("RGB",(1500,1770),"#0d1d2c")
d=ImageDraw.Draw(im)
def text(x,y,t,col="fff6e3",size=24,anchor="mm"):
    font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",size)
    d.text((x,y),t,fill="#"+col,font=font,anchor=anchor)
text(60,66,"STEAL A CREATURE!",size=52,anchor="lm")
text(1440,68,"A R K    0 7     /     FIELD GUIDE     01","a6e9d8",22,"rm")
for r,(title,color) in enumerate(zip(["Emerald Forest","Crystal Caverns","Forgotten Jungle","Frozen Kingdom  /  Inferno Valley  /  Sky Islands","The Void  /  Secret + Divine  /  DNA Lab","The three Watches"],["82F2AA","8DDBFF","FFC66A","FFA4CA","CEA6FF","FFF4BC"])):
    y=130+275*r
    text(60,y,str(r+1).zfill(2)+"     "+title.upper(),color,21,"lm")
    for x,index in enumerate([range(6),range(6,12),range(12,18),range(19,25),[25,26,27,28,18],range(29,32)][r]):
        info,rows=art[index]
        cx=175+230*x
        d.rounded_rectangle((cx-106,y+26,cx+106,y+233),radius=22,fill="#1b3646")
        coat,trim,cream=info[3:]
        shadow="".join("%02x"%int(int(coat[i:i+2],16)*.64) for i in [0,2,4])
        palette=dict(zip("astc#@",[coat,shadow,trim,cream,"111329","ffffff"]))
        for j,row in enumerate(rows):
            for i,c in enumerate(row):
                if c!=".":
                    px=cx-67+i*9
                    py=y+52+9*j
                    d.rectangle((px,py,px+8,py+8),fill="#"+palette[c])
        title=info[0] if info[0]!="Watch" else ["Briar Watch","Prism Watch","Sun Watch"][x]
        text(cx,y+200,title,size=18)
text(1140,1591,"FIELD PORTRAITS","a6e9d8",22)
text(1140,1630,"29 companions   /   3 guardians","fff6e3",19)
im.save("docs/FieldGuide.png")
