#!/usr/bin/env python3
"""Cuts the two-wing headset pose into the ClapBird rig layers.

ClapBird (lib/trainer/ui/clap_bird.dart) claps by swinging two wing
layers over a body layer, so the bird always has exactly two wings (Masko's
clap videos turned the wings into hands). This script makes those layers
from the Masko pose "Headset singer" (assets/mascot/anim_src/clap_pose.png,
1024 px, transparent):

  * each wing is cut out along its seam with the body (hand-placed
    polygons for this one picture);
  * the body under the wings is filled in by smoothing the surrounding
    body colour into the hole, inside a body outline drawn behind the wings;
  * all layers are scaled like the mascot clips (bird 80% of the canvas
    tall, feet at 97%) onto a 512 px canvas; wings are cropped to their box.

It prints each wing's top-left corner and shoulder pivot on the 512 canvas;
copy those into clapWingLeft / clapWingRight if the picture changes.

Usage: python3 tool/mascot_clap_rig.py [SRC.png] [OUT_DIR]
Needs Pillow and numpy (a throwaway venv is fine). Then encode, e.g.
  cwebp -q 90 -alpha_q 100 -m 6 OUT/body.png -o assets/mascot/clap/body.webp
"""
import json, sys
import numpy as np
from PIL import Image, ImageDraw

src_path = sys.argv[1] if len(sys.argv) > 1 else 'assets/mascot/anim_src/clap_pose.png'
out = sys.argv[2] if len(sys.argv) > 2 else '.'
src = Image.open(src_path).convert('RGBA')
A=np.array(src).astype(np.float64); H,W=A.shape[:2]
alpha=A[:,:,3]/255
def poly(pts):
    m=Image.new('L',(W*4,H*4),0); ImageDraw.Draw(m).polygon([(x*4,y*4) for x,y in pts],fill=255)
    return np.array(m.resize((W,H),Image.LANCZOS))/255
L=[(110,550),(262,558),(292,578),(326,588),(346,597),(361,608),(365,625),(360,650),(352,675),(343,700),(334,725),(322,746),(305,760),(280,778),(110,778)]
R=[(746,748),(735,710),(733,690),(729,670),(722,650),(714,630),(705,610),(697,590),(693,570),(712,554),(735,546),(758,530),(800,508),(930,474),(930,748)]
mL,mR=poly(L),poly(R)
# Shoulders the wings swing around (source pixels).
PIVOT_L, PIVOT_R = (345, 655), (712, 615)
def edge(pts,y):
    ys,xs=zip(*pts); return np.interp(y,ys,xs)
yy,xx=np.mgrid[0:H,0:W]
eL=edge([(560,282),(590,292),(630,284),(680,282),(730,290),(760,306),(780,315)],yy)
eR=edge([(540,724),(560,712),(600,728),(650,738),(700,741),(740,737),(760,730)],yy)
inL=np.clip(xx-eL+0.5,0,1)*((yy>=560)&(yy<=780)); inR=np.clip(eR-xx+0.5,0,1)*((yy>=540)&(yy<=760))
bodyL=mL*inL; bodyR=mR*inR   # wing pixels that must become body
wing=lambda m: np.dstack([A[:,:,:3],A[:,:,3:]*m[:,:,None]])
Image.fromarray(wing(mL).astype(np.uint8)).save(out+"/full_wing_l.png")
Image.fromarray(wing(mR).astype(np.uint8)).save(out+"/full_wing_r.png")
# body: drop wings, keep body region opaque, inpaint colour there
hole=(bodyL+bodyR)>0.01
B=A.copy()
keep=1-np.clip(mL+mR,0,1)
B[:,:,3]=A[:,:,3]*keep + 255*(bodyL+bodyR)
known=(~hole)&(A[:,:,3]>250)&(keep>0.99)
C=A[:,:,:3].copy(); C[hole]=C[known].mean(0)
ys,xs=np.where(hole); y0,y1,x0,x1=ys.min()-3,ys.max()+4,xs.min()-3,xs.max()+4
c=C[y0:y1,x0:x1]; h=hole[y0:y1,x0:x1]; kn=known[y0:y1,x0:x1]; free=h
for it in range(4000):
    p=np.pad(c,((1,1),(1,1),(0,0)),mode='edge'); pk=np.pad(kn|h,((1,1),(1,1)),mode='constant')[:,:,None].astype(float)
    pp=p*pk
    s=pp[:-2,1:-1]+pp[2:,1:-1]+pp[1:-1,:-2]+pp[1:-1,2:]
    n=pk[:-2,1:-1]+pk[2:,1:-1]+pk[1:-1,:-2]+pk[1:-1,2:]
    c[free]=(s/np.maximum(n,1))[free]
C[y0:y1,x0:x1]=c
B[:,:,:3]=np.where(hole[:,:,None],C,A[:,:,:3])
# soften partially covered pixels: blend by body weight
w=np.clip(bodyL+bodyR,0,1)[:,:,None]
B[:,:,:3]=A[:,:,:3]*(1-w)+C*w
B[:,:,:3]=np.where((keep<0.99)[:,:,None]&(w<0.01),A[:,:,:3],B[:,:,:3])
Image.fromarray(np.clip(B,0,255).astype(np.uint8)).save(out+"/full_body.png")

# Scale onto the rig canvas like the mascot clips.
N = 512
x0, y0, x1, y1 = src.split()[-1].point(lambda v: 255 if v > 8 else 0).getbbox()
sc = 0.80 * N / (y1 - y0)
ox = N / 2 - sc * (x0 + x1) / 2
oy = 0.97 * N - sc * y1


def to_canvas(img):
    w, h = img.size
    im = img.resize((round(w * sc), round(h * sc)), Image.LANCZOS)
    c = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    c.alpha_composite(im, (round(ox), round(oy)))
    return c


meta = {'canvas': N}
to_canvas(Image.open(out + '/full_body.png')).save(out + '/body.png')
for k, piv in [('wing_l', PIVOT_L), ('wing_r', PIVOT_R)]:
    c = to_canvas(Image.open(out + f'/full_{k}.png'))
    bb = c.split()[-1].getbbox()
    c.crop(bb).save(out + f'/{k}.png')
    meta[k] = {'left': bb[0], 'top': bb[1],
               'pivot': [round(ox + sc * piv[0], 1), round(oy + sc * piv[1], 1)]}
print(json.dumps(meta))
