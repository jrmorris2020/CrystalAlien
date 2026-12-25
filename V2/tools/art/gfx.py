"""The five graphics settings from one original picture: 8-bit, 16-bit, 1x, 2x, 4x."""
import sys,io,numpy as np,cv2,torch,torch.nn as nn,torch.nn.functional as F
from PIL import Image
class Dense(nn.Module):
    def __init__(s):
        super().__init__()
        for n in range(4): setattr(s,f'conv{n+1}',nn.Conv2d(64+32*n,32,3,1,1))
        s.conv5=nn.Conv2d(192,64,3,1,1)
    def forward(s,x):
        l=[x]
        for n in range(4): l.append(F.leaky_relu(getattr(s,f'conv{n+1}')(torch.cat(l,1)),.2))
        return s.conv5(torch.cat(l,1))*.2+x
class Block(nn.Module):
    def __init__(s): super().__init__();s.rdb1,s.rdb2,s.rdb3=Dense(),Dense(),Dense()
    def forward(s,x): return s.rdb3(s.rdb2(s.rdb1(x)))*.2+x
class Net(nn.Module):
    def __init__(s):
        super().__init__();c=lambda a,o:nn.Conv2d(a,o,3,1,1);s.conv_first=c(3,64);s.body=nn.Sequential(*[Block() for _ in range(23)])
        s.conv_body,s.conv_up1,s.conv_up2,s.conv_hr,s.conv_last=c(64,64),c(64,64),c(64,64),c(64,64),c(64,3)
    def forward(s,x):
        l=lambda v:F.leaky_relu(v,.2);f=s.conv_first(x);f=f+s.conv_body(s.body(f))
        f=l(s.conv_up1(F.interpolate(f,scale_factor=2)));f=l(s.conv_up2(F.interpolate(f,scale_factor=2)));return s.conv_last(l(s.conv_hr(f)))
NET=[None]
def run4(x):
    if NET[0] is None:
        torch.set_grad_enabled(False);n=Net();w=torch.load(os.environ.get('ESRGAN','/home/claude/work/RealESRGAN_x4plus.pth'),map_location='cpu',weights_only=True);n.load_state_dict(w.get('params_ema',w));NET[0]=n.eval().to(memory_format=torch.channels_last)
    P=16;x=np.pad(x,((P,P),(P,P),(0,0)),mode='edge').astype(np.float32)
    with torch.autocast('cpu',dtype=torch.bfloat16): r=NET[0](torch.from_numpy(x).permute(2,0,1)[None].contiguous(memory_format=torch.channels_last))
    return np.clip(r.float()[0].permute(1,2,0).numpy()[P*4:-P*4,P*4:-P*4],0,1)
def solid(o):
    m=(o[...,3]<24).astype(np.uint8)
    if not m.any() or m.all(): return o[...,:3]
    l=cv2.distanceTransformWithLabels(m,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL)[1];y,x=np.where(m==0);n=np.zeros(l.max()+1,int);n[l[y,x]]=np.arange(len(y));n=n[l];return o[y[n],x[n],:3]
def up4(o):
    c=run4(solid(o)/255.);a=run4(np.repeat(o[...,3:]/255.,3,2)).mean(2) if o[...,3].min()<255 else np.ones(c.shape[:2],np.float32)
    return (np.dstack([c,a])*255+.5).astype(np.uint8)
def halve(o):
    a=o[...,3:].astype(np.float32);p=np.dstack([o[...,:3]*a/255,a]);p=cv2.resize(p,(o.shape[1]//2,o.shape[0]//2),interpolation=cv2.INTER_AREA);return np.dstack([np.clip(p[...,:3]*255/np.maximum(p[...,3:],1),0,255),p[...,3]]).round().astype(np.uint8)
# ---- colour helpers (OKLab) ----
def lin(c): c=c/255.;return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def lab(c):
    r=lin(np.asarray(c,np.float64));m=r@np.array([[.4122214708,.2119034982,.0883024619],[.5363325363,.6806995451,.2817188376],[.0514459929,.1073969566,.6299787005]]);m=np.cbrt(m)
    return m@np.array([[.2104542553,1.9779984951,.0259040371],[.7936177850,-2.4285922050,.7827717662],[-.0040720468,.4505937099,-.8086757660]])
NES=np.array([[int(h[i:i+2],16) for i in(0,2,4)] for h in '626262 001FB2 2404C8 5200B2 730076 800024 730B00 522800 244400 005700 005C00 005324 003C76 000000 ABABAB 0D57FF 4B30FF 8A13FF BC08D6 D21269 C72E00 9D5400 607B00 209800 00A300 009942 007DB4 FFFFFF 53AEFF 9085FF D365FF FF57FF FF5DCF FF7757 FA9E00 BDC700 7AE700 43F611 26EF7E 2CD5F6 4E4E4E B6E1FF CED1FF E9C3FF FFBCFF FFBDF4 FFC6C3 FFD59A E9E681 CEF481 B6FB9A A9FAC3 A9F0F4 B8B8B8'.split()],np.float64)
SMS=np.array([[r,g,b] for r in(0,85,170,255) for g in(0,85,170,255) for b in(0,85,170,255)],np.float64)
def small(o4,cell,accent=0):
    """one dot for every cell x cell dots of the 4x picture; dots that stand out count more, so thin details survive"""
    h,w=o4.shape[0]//cell,o4.shape[1]//cell;b=o4[:h*cell,:w*cell].astype(np.float64).reshape(h,cell,w,cell,4).transpose(0,2,1,3,4).reshape(h,w,cell*cell,4)
    a=b[...,3:]/255;m=(b[...,:3]*a).sum(2,keepdims=True)/np.maximum(a.sum(2,keepdims=True),1e-6);q=b[...,:3];blue=np.clip((q[...,2:3]-np.maximum(q[...,0:1],q[...,1:2]))/255,0,1);k=(np.abs(q-m).sum(-1,keepdims=True)/255+.12+accent*blue)*a
    return (b[...,:3]*k).sum(2)/np.maximum(k.sum(2),1e-6),a.mean((2,3))
def tone(c,con,sat):
    g=c@np.array([.299,.587,.114]);c=g[...,None]+(c-g[...,None])*sat;return np.clip((c-128)*con+128,0,255)
def kmeans(P,k,seed=2,it=30,fixed=None):
    r=np.random.RandomState(seed);L=lab(P);C=[L[r.randint(len(L))]] if fixed is None else list(lab(np.array(fixed)))
    while len(C)<k: d=((L[:,None]-np.array(C)[None])**2).sum(-1).min(1);C.append(L[r.choice(len(L),p=d/d.sum())] if d.sum()>0 else L[0])
    C=np.array(C);nf=0 if fixed is None else len(fixed)
    for _ in range(it):
        n=((L[:,None]-C[None])**2).sum(-1).argmin(1)
        for j in range(nf,k):
            if (n==j).any(): C[j]=L[n==j].mean(0)
    n=((L[:,None]-C[None])**2).sum(-1).argmin(1);return n,np.array([P[n==j].mean(0) if (n==j).any() else [0,0,0] for j in range(k)])
def tidy(ix,M,times=1):
    """lone dots join their neighbours"""
    for _ in range(times):
        o=ix.copy()
        for y in range(ix.shape[0]):
            for x in range(ix.shape[1]):
                if not M[y,x]: continue
                nb=[ix[j,i] for j,i in((y-1,x),(y+1,x),(y,x-1),(y,x+1)) if 0<=j<ix.shape[0] and 0<=i<ix.shape[1] and M[j,i]]
                if len(nb)>=3 and ix[y,x] not in nb:
                    v,c=np.unique(nb,return_counts=True)
                    if c.max()>=2: o[y,x]=v[c.argmax()]
        ix=o
    return ix
def png(ix,pal,alpha):
    """indexed picture, colour 0 see-through; the bytes a file of it takes"""
    im=Image.fromarray(ix.astype(np.uint8),'P');im.putpalette(np.asarray(pal,np.uint8).reshape(-1).tolist());f=io.BytesIO();im.save(f,'PNG',optimize=True,bits=4 if len(pal)<=16 else 8,**({'transparency':0} if alpha else {}));return f.getvalue()
def bit16(o4,colours=15,outline=True):
    """half the dots, 15 colours from the 32768 of the time, edges darkened in their own colour"""
    c,a=small(o4,8,6);M=a>=.5;c=255*(np.clip(c,0,255)/255)**.9;c=tone(c,1.1,1.15);c=cv2.addWeighted(c,1.35,cv2.GaussianBlur(c,(0,0),.9),-.35,0)
    if outline and not M.all():
        E=M&~cv2.erode(M.astype(np.uint8),np.array([[0,1,0],[1,1,1],[0,1,0]],np.uint8),borderValue=0).astype(bool);c[E]*=.42
    c=np.clip(c,0,255);P=c[M];n,C=kmeans(P,colours,fixed=[[8,8,10]] if outline else None);C=np.round(C/255*31)*255/31;ix=np.zeros(M.shape,int);ix[M]=n+1;ix=tidy(ix,M);pal=np.vstack([[0,0,0],C]).round();return ix,pal,M
def sms(*c): return [int(np.flatnonzero((SMS==np.array(v)).all(1))[0]) for v in c]
# one fixed set per side, so nothing flickers as a unit turns
HUMAN8=sms((0,0,0),(255,255,255),(170,170,170),(85,85,85),(255,170,0),(255,85,0),(170,85,0),(0,85,255))
ALIEN8=sms((0,0,0),(170,170,170),(85,85,85),(170,255,0),(85,170,0),(0,85,0),(255,255,85),(255,0,0))
def bit8(o4,colours=8,outline=True,con=1.2,sat=1.45,gamma=.8,must=()):
    """half the dots, a handful of flat colours from the 64 of an 8-bit console, black outline"""
    c,a=small(o4,8,6);M=a>=.45;c=255*(np.clip(c,0,255)/255)**gamma;c=tone(c,con,sat);P=c[M];L=lab(P);N=lab(SMS);ch=np.hypot(L[:,1],L[:,2]);W=.35+6*ch
    D=((L[:,None]-N[None])**2*np.array([1.0,3.0,3.0])).sum(-1);pick=list(must) or ([0] if outline else [])
    while len(pick)<colours:
        best=np.full(len(P),9.) if not pick else D[:,pick].min(1);s=[(W*np.minimum(best,D[:,j])).sum() if j not in pick else 1e9 for j in range(len(N))];pick.append(int(np.argmin(s)))
    ix=np.zeros(M.shape,int);ix[M]=D[:,pick].argmin(1)+1;ix=tidy(ix,M,1);pal=np.vstack([[0,0,0],SMS[pick]])
    if outline:
        p=np.pad(M,1);ix=np.pad(ix,1);E=cv2.dilate(p.astype(np.uint8),np.array([[0,1,0],[1,1,1],[0,1,0]],np.uint8)).astype(bool)&~p;ix[E]=1;M=p|E
    return ix,pal,M
def rgba(ix,pal,M): o=np.zeros(ix.shape+(4,),np.uint8);o[...,:3]=np.asarray(pal,np.uint8)[ix];o[...,3]=M*255;return o
