import sys,os;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
from gfx import *;from swfart import pics,bitmap,frames,AT,L as TAGS,mat;from dirs import U
from PIL import ImageDraw,ImageFont
K,D=sys.argv[1],int(sys.argv[2]);A,A4,G4,S4=(np.load(f'/tmp/five_{n}.npy') for n in('A','A4','G4','S4'))
G=np.array(Image.open(HERE+'/ref/ground.png').convert('RGBA'))[180:180+A.shape[0],60:60+A.shape[1]]
H,W=A.shape[:2]
def over(b,o): a=o[...,3:]/255.;return (b*(1-a)+o[...,:3]*a)
def big(x): k=H*4//x.shape[0];return np.repeat(np.repeat(np.clip(x,0,255).round().astype(np.uint8),k,0),k,1)
sh=lambda n: cv2.resize(S4,(W*4//n,H*4//n),interpolation=cv2.INTER_AREA)
# 8-bit: ground in four browns, shadow as a chequered pattern
g,_=small(G4,8);g=tone(g,1.25,1.2);l=(cv2.GaussianBlur(g,(0,0),.7)-cv2.GaussianBlur(g,(0,0),3))@np.array([.299,.587,.114]);B=np.array([[0x73,0x0B,0x00],[0x9D,0x54,0x00],[0xC7,0x2E,0x00],[0xFF,0x77,0x57]],float)
base=np.zeros(g.shape);base[:]=[170,85,0]
def lumps(m,n):
    k,lb,st,_=cv2.connectedComponentsWithStats(m.astype(np.uint8),connectivity=8);return np.isin(lb,[i for i in range(1,k) if st[i,4]>=n])
g8=np.where(lumps(l<-6.5,4)[...,None],np.array([85,0,0]),np.where(lumps(l>7.5,4)[...,None],np.array([255,170,85]),base))
yy,xx=np.mgrid[:g.shape[0],:g.shape[1]];s8=(sh(8)>110)
ix8,p8,m8=bit8(A4,must=ALIEN8 if 'evil' in K else HUMAN8);v8=rgba(ix8,p8,m8);d=(v8.shape[0]-g8.shape[0])//2;v8=v8[d:d+g8.shape[0],d:d+g8.shape[1]]
f8=g8.copy();f8[s8&((xx+yy)%2==0)]=[0,0,0];f8=over(f8,v8)
# 16-bit: ground in 15 colours, shadow at half brightness
gg,_=small(G4,8);gg=tone(gg,1.1,1.15);n,C=kmeans(gg.reshape(-1,3),15);C=np.round(C/255*31)*255/31;g16=C[n].reshape(gg.shape);s16=sh(8)>110
ix16,p16,m16=bit16(A4);f16=g16.copy();f16[s16]*=.5;f16=over(f16,rgba(ix16,p16,m16))
# 1x, 2x, 4x
f1=G[...,:3].astype(float);s1=sh(4)>110;f1[s1]*=.5;f1=over(f1,A)
soft=lambda n: (1-.5*sh(n)[...,None]/255)
f2=over(cv2.resize(G4,(W*2,H*2),interpolation=cv2.INTER_AREA)[...,:3]*soft(2),halve(A4));f4=over(G4[...,:3]*soft(1),A4)
F=[('8-BIT',f8),('16-BIT',f16),('1X',f1),('2X',f2),('4X',f4)]
x0,y0,w,h=130,44,500,440;O=Image.new('RGB',(w*3+20,h*2+10),(24,24,28));dr=ImageDraw.Draw(O);ft=lambda s: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',s)
for i,(n,f) in enumerate(F):
    X,Y=(i%3)*(w+10),(i//3)*(h+10);O.paste(Image.fromarray(big(f)[y0:y0+h,x0:x0+w]),(X,Y));dr.text((X+14,Y+10),n,font=ft(30),fill=(255,255,255),stroke_width=3,stroke_fill=(0,0,0))
    print(n,f.shape)
cr=lambda m: (lambda ys,xs:(slice(ys[0],ys[-1]+1),slice(xs[0],xs[-1]+1)))(np.flatnonzero(m.any(1)),np.flatnonzero(m.any(0)))
b8,b16=len(png(ix8[cr(m8)],p8,1)),len(png(ix16[cr(m16)],p16,1))
u=[v for v in U[K].values() if v[2]=='unit'][0];c=u[0];F0=frames(c)[0][1];cc=[v[0] for v in F0.values() if v[0] in AT and TAGS[AT[v[0]]][0]==39][0];ids={q[0] for q in pics(cc,0,0,D)};orig=sum(bitmap(i)[1] for i in ids)
print('bytes: 8-bit',b8,'16-bit',b16,'original',orig,'colours 8-bit',len(np.unique(ix8[m8])),'16-bit',len(np.unique(ix16[m16])))
X,Y=2*(w+10)+24,h+10+30
for t,s,cx in(('File size of this picture',22,(255,214,120)),(f'8-bit      {b8:>6,} bytes',22,(255,255,255)),(f'16-bit    {b16:>6,} bytes',22,(255,255,255)),(f'original  {orig:>6,} bytes',22,(255,255,255))): dr.text((X,Y),t,font=ft(s),fill=cx);Y+=42
O.save('/tmp/five.png');print(O.size)
