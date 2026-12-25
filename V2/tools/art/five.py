import sys,os;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
from gfx import *;from swfart import draw;from dirs import allframes,U
from PIL import ImageDraw,ImageFont
K,D=(sys.argv[1] if len(sys.argv)>1 else 'UF_good'),int(sys.argv[2]) if len(sys.argv)>2 else 6
p,ox,oy=allframes(K,'unit')[D];s,sx,sy=allframes(K,'shadow')[D]
import swfart;ps=[q for q in [None]]
bb=p.getbbox();sb=s.getbbox();print(K,D,'sprite',p.size,'box',bb)
W,H=190,132   # the piece of ground shown, in 1x dots (multiples of 2)
G=np.array(Image.open(HERE+'/ref/ground.png').convert('RGBA'))[180:180+H,60:60+W]
cx,cy=W//2-6,H//2+8;px=((cx-(bb[0]+bb[2])//2)//2)*2;py=((cy-(bb[1]+bb[3])//2)//2)*2;S=np.zeros((H,W,4),np.uint8);A=np.zeros((H,W,4),np.uint8)
def put(dst,im,x,y): t=Image.fromarray(dst);t.alpha_composite(im,(x,y));return np.array(t)
A=put(A,p,px,py);S=put(S,s,px+sx-ox,py+sy-oy)
np.save('/tmp/five_A.npy',A)
A4=up4(A);G4=up4(G);S4=cv2.resize(S[...,3],(W*4,H*4),interpolation=cv2.INTER_CUBIC);S4=np.clip((cv2.GaussianBlur(S4.astype(np.float32),(0,0),2.2)-90)*4,0,255)
np.save('/tmp/five_A4.npy',A4);np.save('/tmp/five_G4.npy',G4);np.save('/tmp/five_S4.npy',S4)
