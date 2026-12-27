"""The 16-bit set: every picture of the game again as a console of the early nineties would have shown it. One dot for two by two of
the original's, 15 colours for everything one unit or building is drawn with, out of the 32,768 of that time, edges darkened in
their own colour, see-through in four steps. Films get 63 colours and a dither. What has to be read, the side panel, the build icons
and the keys, keeps its dots and only loses colours. web.py makes the set from the original pictures; the game itself does not change."""
import numpy as np,cv2
LUM=np.array([.299,.587,.114],np.float32)
RGB2LMS=np.array([[.4122214708,.2119034982,.0883024619],[.5363325363,.6806995451,.2817188376],[.0514459929,.1073969566,.6299787005]],np.float32)
LMS2LAB=np.array([[.2104542553,1.9779984951,.0259040371],[.7936177850,-2.4285922050,.7827717662],[-.0040720468,.4505937099,-.8086757660]],np.float32)
CROSS=np.array([[0,1,0],[1,1,1],[0,1,0]],np.uint8)
def lab(c):
    c=np.asarray(c,np.float32)/255;c=np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4);return np.cbrt(c@RGB2LMS)@LMS2LAB
def small(o):
    """one dot for every two by two; those that stand out or are blue count more, so thin details survive"""
    h,w=o.shape[:2];o=np.pad(o,((0,h%2),(0,w%2),(0,0)),mode='edge');h,w=o.shape[0]//2,o.shape[1]//2
    b=o.reshape(h,2,w,2,4).transpose(0,2,1,3,4).reshape(h,w,4,4).astype(np.float32);a=b[...,3:]/255;q=b[...,:3]
    m=(q*a).sum(2,keepdims=True)/np.maximum(a.sum(2,keepdims=True),1e-6);blue=np.clip((q[...,2:]-np.maximum(q[...,:1],q[...,1:2]))/255,0,1)
    k=(np.abs(q-m).sum(-1,keepdims=True)/255+.12+6*blue)*a+1e-6;return (q*k).sum(2)/k.sum(2),a.mean((2,3))
KINDS={'unit':(15,1),'building':(15,1),'movie':(63,2),'kingIntro':(63,2)}
KINDS.update({k:(31,3) for k in('hud','panel','mugshots','cursor','scorePopup','indicator','pulse')})
def kind(symbol):
    """how many colours, and 1: a figure with a dark edge, 2: a painting, 3: something to read, 0: the rest"""
    return KINDS.get(symbol,(31,3) if symbol.startswith('cc_') and symbol not in('cc_tiles','cc_snow','cc_scorch','cc_scorch2','cc_fog') else (15,0))
BAYER=(np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]],np.float32)-7.5)/16
def dots(o,what):
    """colours and see-through steps of a picture at half the dots, not yet reduced to a palette"""
    if what==3: return o[...,:3].astype(np.float32),o[...,3]
    c,a=small(o);c=255*(np.clip(c,0,255)/255)**.9;g=(c@LUM)[...,None];c=np.clip((g+(c-g)*1.15-128)*1.1+128,0,255)
    c=np.clip(cv2.addWeighted(c,1.35,cv2.GaussianBlur(c,(0,0),.9),-.35,0),0,255);hard=((o[...,3]>8)&(o[...,3]<247)).mean()<.12
    if o[...,3].min()==255: return c,np.full(a.shape,255,np.uint8)
    if not hard: return c,(np.floor(a*4+.5)*63.75).astype(np.uint8)
    M=a>=.5
    if what==1 and min(M.shape)>5: c[M&~cv2.erode(M.astype(np.uint8),CROSS,borderValue=0).astype(bool)]*=.42
    return c,M.astype(np.uint8)*255
def palette(P,n,it=14):
    """n colours for these dots, by k-means in a space that goes by the eye; bright colours count more, so that a red lamp stays red"""
    r=np.random.RandomState(2)
    if len(P)>6000: P=P[r.choice(len(P),6000,False)]
    L=lab(P);C=[lab(np.array([8,8,10]))];W=.35+6*np.hypot(L[:,1],L[:,2])
    d=((L-C[0])**2).sum(1)
    while len(C)<n and d.max()>1e-5: q=d*W;C.append(L[r.choice(len(L),p=q/q.sum())]);d=np.minimum(d,((L-C[-1])**2).sum(1))
    C=np.array(C)
    for _ in range(it):
        k=((L[:,None]-C[None])**2).sum(-1).argmin(1)
        for j in range(1,len(C)):
            if (k==j).any(): C[j]=np.average(L[k==j],0,W[k==j])
    k=((L[:,None]-C[None])**2).sum(-1).argmin(1);o=np.array([np.average(P[k==j],0,W[k==j]) if (k==j).any() else [8,8,10] for j in range(len(C))])
    return np.unique(np.rint(np.rint(o/255*31)*255/31).astype(np.uint8),axis=0)
def nearest(c,pal):
    L=lab(c.reshape(-1,3));N=lab(pal);o=np.empty(len(L),np.uint8)
    for i in range(0,len(L),65536): o[i:i+65536]=((L[i:i+65536,None]-N[None])**2).sum(-1).argmin(1)
    return o.reshape(c.shape[:2])
def tidy(ix,M):
    """a lone dot joins its neighbours"""
    p=np.pad(ix.astype(np.int16),1,constant_values=-1);m=np.pad(M,1);p[~m]=-1;N=np.stack([p[:-2,1:-1],p[2:,1:-1],p[1:-1,:-2],p[1:-1,2:]]);alone=M&((N>=0).sum(0)>=3)&~(N==ix).any(0)
    best=ix.copy();done=np.zeros(ix.shape,bool)
    for a in range(4):
        for b in range(a+1,4): s=(N[a]==N[b])&(N[a]>=0)&~done;best[s]=N[a][s];done|=s
    return np.where(alone&done,best,ix).astype(np.uint8)
def retro(group,symbol):
    """group: {number: picture} with one palette for all, symbol: the clip they belong to; returns the same at half the dots"""
    if symbol in('cc_tiles','cc_snow'):   # the crystals are the last row of the sheet and have colours of their own
        (i,o),=group.items();return {i:np.vstack([retro({0:p},'tiles')[0] for p in(o[:240],o[240:])])}
    many,what=kind(symbol);D={i:dots(o,what) for i,o in group.items()};P=[c[a>=128] for c,a in D.values()];P=np.concatenate(P)
    pal=palette(P,many) if len(P) else np.zeros((1,3),np.uint8);out={}
    for i,(c,a) in D.items():
        h,w=a.shape;grain=18 if what==2 else 9 if what==3 and max(h,w)>150 else 0
        if grain: c=np.clip(c+grain*np.tile(BAYER,(h//4+1,w//4+1))[:h,:w,None],0,255)
        ix=nearest(c,pal);ix=ix if what>1 else tidy(ix,a>0);out[i]=np.dstack([pal[ix],a]);out[i][a==0]=0
    return out
