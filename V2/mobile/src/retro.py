"""The 16-bit set: every picture of the game again as a console of the early nineties would have shown it. A dot covers two by two
points of the screen, everything one unit or building is drawn with has 15 colours out of the 32,768 of that time, edges are
darkened in their own colour, soft shades are chequered. The side panel, menus, keys and build icons follow the same rules; only
the labels in LABELS keep their finer dots, because they have to be read. build.py puts the set into the game beside the original
pictures and the upscaled ones."""
import os,collections,struct,zlib,art
from concurrent.futures import ProcessPoolExecutor
import numpy as np,cv2
LUM=np.array([.299,.587,.114],np.float32)
RGB2LMS=np.array([[.4122214708,.2119034982,.0883024619],[.5363325363,.6806995451,.2817188376],[.0514459929,.1073969566,.6299787005]],np.float32)
LMS2LAB=np.array([[.2104542553,1.9779984951,.0259040371],[.7936177850,-2.4285922050,.7827717662],[-.0040720468,.4505937099,-.8086757660]],np.float32)
CROSS=np.array([[0,1,0],[1,1,1],[0,1,0]],np.uint8)
def lab(c):
    c=np.asarray(c,np.float32)/255;c=np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4);return np.cbrt(c@RGB2LMS)@LMS2LAB
BAYER=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]],np.float32)/16
def bayer(h,w): return BAYER[np.arange(h)[:,None]%4,np.arange(w)%4]
def chequer(h,w): return (np.arange(h)[:,None]+np.arange(w))%2==1
# ---- how large a dot is ----
STEPS=[(1,8),(1,4),(1,3),(2,5),(1,2),(3,5),(5,7),(3,4),(1,1)]
FLAT=(4539,4541,4543,4547)   # belong to the side panel's clip, but are not drawn larger with it
def scale(symbol,i,sx,sy,T):
    """dots for each dot of the original, across and down, for a picture that a shape draws at sx by sy: so many that one covers two
    points of the screen. T is the build (target.py): the original's screens are drawn as wide as its stage, the side panel T.S larger"""
    K=T.W/600;big={4830:(K,1),4821:(K,1),4828:(K,1),4963:(1.2,1),4539:(1.2,1),4836:(1.43,1.43),60313:(1.43,1.43),60314:(1.43,1.43)}
    x,y=big.get(i,(T.S,T.S) if symbol in('hud','mugshots') and i not in FLAT else (1,1));return tuple(min(STEPS,key=lambda s:abs(s[0]/s[1]-v/2)) for v in(sx*x,sy*y))
def blocks(o,kx,ky):
    """kx=(3,5): three dots for every five. The points of the original that each of the new dots stands for, in the third dimension"""
    h,w=o.shape[:2];H,W=(-(-n*k[0]//k[1]) for n,k in((h,ky),(w,kx)));o=o.repeat(ky[0],0).repeat(kx[0],1);o=np.pad(o,((0,H*ky[1]-o.shape[0]),(0,W*kx[1]-o.shape[1]),(0,0)),mode='edge')
    return o.reshape(H,ky[1],W,kx[1],-1).transpose(0,2,1,3,4).reshape(H,W,ky[1]*kx[1],-1).astype(np.float32)
def small(o,kx,ky,even=False):
    """the mean of those points; the ones that stand out or are blue count more, so thin details survive"""
    b=blocks(o,kx,ky);a=b[...,3:]/255;q=b[...,:3];m=(q*a).sum(2,keepdims=True)/np.maximum(a.sum(2,keepdims=True),1e-6)
    if even: return m[:,:,0],a.mean((2,3))
    blue=np.clip((q[...,2:]-np.maximum(q[...,:1],q[...,1:2]))/255,0,1)
    k=(np.abs(q-m).sum(-1,keepdims=True)/255+.12+6*blue)*a+1e-6;return (q*k).sum(2)/k.sum(2),a.mean((2,3))
# ---- how each kind is painted ----
# n: colours. edge: outlines that much darker. line: what is black in the original, and at least that solid, stays whole. mix: where
# two colours of the palette together come closer than one, they are chequered; the larger the number, the less often. grey: no
# colour at all. punch: stronger colours. vote: a dot takes the colour most of its points have, which keeps drawings crisp. mean: no
# detail counts more than another, for fine lines in grey. soft: a shade that fades out, in so many steps, chequered in between.
# haze: the same over half the screen, where chequered steps would show as rings
UNIT=dict(n=15,edge=.42,punch=1);FILM=dict(n=63,mix=.06,punch=1);REST=dict(n=15,punch=1);SHADE=dict(n=6,soft=8);HAZE=dict(n=6,haze=16);PANEL=dict(n=15,mix=.12,line=128);METAL=dict(PANEL,grey=1);STRIP=dict(n=31,mix=.02,grey=1,line=128);SIGN=dict(n=15,vote=1);DRAWN=dict(n=15,vote=1);FACE=dict(n=31,vote=1);LINES=dict(n=12,mean=1)
KINDS={'unit':UNIT,'building':UNIT,'movie':FILM,'mugshots':dict(n=24,vote=1),'hud':PANEL,'panel':SIGN}
PICS={169:dict(FILM,haze=16),214:dict(n=15,haze=16),4830:dict(n=31,mix=.03,punch=1),4821:HAZE,4828:HAZE,4846:SHADE,4501:SHADE,966:SHADE,4499:FACE,4511:dict(n=31,mix=.12,line=255,haze=16),4840:FACE,4843:FACE,4857:FACE,4860:FACE,4864:FACE,4824:FACE,4848:DRAWN,4851:DRAWN,4889:LINES,4912:LINES,4872:DRAWN,4874:DRAWN}
METALS=(4963,4539,4541,4543,4547);PICS.update({i:METAL for i in METALS})   # the panels and buttons have one palette together
PLAIN=('cc_tiles','cc_snow','cc_scorch','cc_scorch2')
LABELS={'cc_clear':[(0,44,99,20)],'cc_bin':[(0,44,99,20)],'cc_army':[(0,44,99,20)],4511:[(3,3,14,13),(88,2,16,24),(105,6,44,18)]}   # to be read: x, y, width and height in the picture
def kind(symbol,i): return STRIP if symbol=='strip' else PICS.get(i) or KINDS.get(symbol) or (SIGN if symbol.startswith('cc_') and symbol not in PLAIN else REST)
def dots(o,K,kx,ky):
    """colours and see-through steps of a picture at fewer dots, not yet reduced to a palette"""
    c,a=small(o,kx,ky,'mean' in K);h,w=a.shape
    if 'punch' in K: c=255*(np.clip(c,0,255)/255)**.9;g=(c@LUM)[...,None];c=np.clip((g+(c-g)*1.15-128)*1.1+128,0,255)
    b=a[...,None]+1e-4;c=np.clip(1.35*c-.35*cv2.GaussianBlur(c*b,(0,0),.9)/cv2.GaussianBlur(b,(0,0),.9)[...,None],0,255) # sharper
    if 'grey' in K: c=np.repeat((c@LUM)[...,None],3,2)
    if 'line' in K: b=blocks(o,kx,ky);d=(b[...,3]>=K['line'])&(b[...,:3]@LUM<64);on=d.mean(-1)>=.3;c[on]=((b[...,:3]*d[...,None]).sum(2)/np.maximum(d.sum(2),1)[...,None])[on];a=np.where(on,1,a)
    return c,see(o,a,K,c)
def see(o,a,K,c=None):
    """how solid each dot is, 0 to 255; outlines get darker on the way"""
    h,w=a.shape
    if o[...,3].min()==255: return np.full((h,w),255,np.uint8)
    if 'soft' in K: n=K['soft'];return np.uint8(np.clip(np.floor(a*n+.25+.5*chequer(h,w)),0,n)/n*255)
    if 'haze' in K: n=K['haze'];return np.uint8(np.clip(np.floor(a*n+bayer(h,w)),0,n)/n*255)
    if ((o[...,3]>8)&(o[...,3]<247)).mean()>=.12: return np.uint8(np.clip(np.floor(a*4+(.25+.5*chequer(h,w) if min(h,w)>24 else .5)),0,4)*63.75)
    M=a>=.5
    if 'edge' in K and min(h,w)>5: c[M&~cv2.erode(M.astype(np.uint8),CROSS,borderValue=0).astype(bool)]*=K['edge']
    return M.astype(np.uint8)*255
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
def mixed(c,pal,cost,near=.1):
    """the number of a colour for every dot, or of two that take turns like the squares of a chessboard"""
    h,w=c.shape[:2];N=lab(pal);k=np.argsort(N[:,0]);I,J=np.triu_indices(len(pal));d=((N[k[I]]-N[k[J]])**2).sum(1);I,J,d=(x[d<near*near] for x in(I,J,d));M=(N[k[I]]+N[k[J]])/2;L=lab(c.reshape(-1,3));o=np.empty(len(L),int)
    for i in range(0,len(L),16384): o[i:i+16384]=(((L[i:i+16384,None]-M[None])**2).sum(-1)+cost*d).argmin(1)
    o=o.reshape(h,w);return k[np.where(chequer(h,w),J[o],I[o])].astype(np.uint8)
def vote(o,K,kx,ky,pal):
    b=blocks(o,kx,ky);h,w,n,_=b.shape;ix=nearest(b[...,:3].reshape(h*w,n,3),pal).reshape(h,w,n);a=b[...,3]/255;V=np.stack([((ix==j)*a).sum(-1) for j in range(len(pal))],-1);return pal[(V-1e-4*np.arange(len(pal))).argmax(-1)],see(o,a.mean(-1),K)
def tidy(ix,M):
    """a lone dot joins its neighbours"""
    p=np.pad(ix.astype(np.int16),1,constant_values=-1);m=np.pad(M,1);p[~m]=-1;N=np.stack([p[:-2,1:-1],p[2:,1:-1],p[1:-1,:-2],p[1:-1,2:]]);alone=M&((N>=0).sum(0)>=3)&~(N==ix).any(0)
    best=ix.copy();done=np.zeros(ix.shape,bool)
    for a in range(4):
        for b in range(a+1,4): s=(N[a]==N[b])&(N[a]>=0)&~done;best[s]=N[a][s];done|=s
    return np.where(alone&done,best,ix).astype(np.uint8)
# the arrow of the menus' buttons is too small to be made smaller, so it is drawn by hand: where, and in what colour
SHAPE=['.####....','#oooo#...','#oooo#...','.#oooo#..','..#oooo#.','...#oooo#','..#oooo#.','.#oooo#..','#oooo#...','#oooo#...','.####....']
ORANGE=(231,115,0);WHITE=(255,255,255);ARROWS={4872:(4,5,WHITE),4874:(0,0,ORANGE),4541:(85,7,WHITE),4543:(85,7,ORANGE),4547:(85,7,WHITE)}
def arrow(r,x,y,colour):
    for v,line in enumerate(SHAPE):
        for u,z in enumerate(line):
            if z!='.': r[y+v,x+u]=(*(colour if z=='o' else (24,24,24)),255)
def group(job):
    """(symbol, [(number, picture, across, down), ...]): one palette for all of them; returns the same pictures at fewer dots"""
    symbol,l=job;K=kind(symbol,l[0][0]);R=[]
    if 'vote' in K:
        pal=palette(np.concatenate([o[o[...,3]>=128][:,:3] for _,o,*_ in l]).astype(np.float32),K['n']);R=[np.dstack(vote(o,K,kx,ky,pal)) for i,o,kx,ky in l]
    else:
        D=[dots(o,kind(symbol,i),kx,ky) for i,o,kx,ky in l];P=np.concatenate([c[a>=128] for c,a in D]);pal=palette(P,K['n']) if len(P) else np.zeros((1,3),np.uint8)
        for (c,a),(i,o,kx,ky) in zip(D,l): ix=mixed(c,pal,K['mix']) if 'mix' in K and (K is STRIP or min(a.shape)>12 and (1,1) not in(kx,ky)) else nearest(c,pal) if 'mean' in K else tidy(nearest(c,pal),a>0);R.append(np.dstack([pal[ix],a]))
    for n,(i,o,kx,ky) in enumerate(l):
        r=R[n];r[r[...,3]==0]=0
        if i in ARROWS and kx==ky==(1,2): arrow(r,*ARROWS[i])
        for name,boxes in LABELS.items():
            if kx==ky==(1,2) and (i==name or symbol.startswith(str(name))): # all of the original's dots, but only the label's own are small
                r=r.repeat(2,0).repeat(2,1)[:o.shape[0],:o.shape[1]];R[n]=r
                for x,y,b,t in boxes:
                    p=o[y:y+t,x:x+b];m=p[...,3]>=0
                    if i==name: m=cv2.dilate(np.uint8(p[...,:3].min(-1)>140),CROSS)>0   # in the panel what is white, and its outline
                    r[y:y+t,x:x+b][m]=np.dstack([pal[nearest(p[...,:3].astype(np.float32),pal)],np.where(p[...,3]>=128,255,0)])[m]
    return R
def make(jobs):
    """a list of such groups, side by side on all processors"""
    with ProcessPoolExecutor(os.cpu_count()) as e: return list(e.map(group,jobs,chunksize=4))
# ---- into the game's file ----
def store(o):
    """a picture with few colours as the file stores it: (tag type, body without its number)"""
    u,ix=np.unique(o.reshape(-1,4),axis=0,return_inverse=True);n=len(u);h,w=o.shape[:2]
    if n>256: a=o[...,3:].astype(np.uint16);return 36,struct.pack('<BHH',5,w,h)+zlib.compress(np.dstack([o[...,3:],((o[...,:3]*a+127)//255).astype(np.uint8)]).tobytes(),9)
    full=u[:,3].min()==255;p=(u[:,:3] if full else np.hstack([(u[:,:3]*u[:,3:].astype(np.uint16)+127)//255,u[:,3:]])).astype(np.uint8).tobytes()
    return 20 if full else 36,art.store(0,0,ix.reshape(h,w).astype(np.uint8),(p,n))[2:]
class Old:
    """the 16-bit versions of all pictures that belong to some of the game's symbols"""
    def __init__(s,L,symbols,T,tables=b''):
        s.T=T
        # the films share some of their pictures with a scene that is also there by itself, though nothing shows it by that name
        own=art.owners(L);s.sym=sym=lambda i: {'kingIntro':'movie'}.get(n:=art.family(own[i][1])[0],n);name=lambda i: METALS if i in METALS else i if i in PICS else art.family(own[i][1])
        D={art.H(q,0):(t,q) for t,q in L if t in art.PIC};J=collections.OrderedDict();s.P={};s.new={}
        def want(i,kx,ky):
            # a column of these two fills the space beside the panels, where chequers would become stripes: all shades of grey instead
            if (i,kx,ky) not in s.P: s.P[i,kx,ky]=None;J.setdefault(('strip',i) if i==4886 or i==4511 and (1,1) in(kx,ky) else name(i),[]).append((i,kx,ky))
        for t,q in L:
            if t in art.VER:
                for _,_,ty,i,m in art.fills(t,q):
                    if i in own and sym(i) in symbols: want(i,*s.scale(i,m))
            if t in art.PIC and own.get(art.H(q,0),(0,0))[1] in PLAIN: want(art.H(q,0),(1,2),(1,2))
        R={i:art.read(*D[i],tables) for i in {k[0] for k in s.P}};jobs=[];back=[]
        for n,l in J.items():
            symbol='strip' if isinstance(n,tuple) and n[0]=='strip' else sym(l[0][0])
            # in the sheets of ground tiles the crystals are the last row and have colours of their own
            for part in((slice(0,240),slice(240,None)) if symbol in PLAIN[:2] else (slice(None),)): jobs.append((symbol,[(i,R[i][part],kx,ky) for i,kx,ky in l]));back.append(l)
        for l,r in zip(back,make(jobs)):
            for k,o in zip(l,r): s.P[k]=o if s.P[k] is None else np.vstack([s.P[k],o])
        s.size={i:o.shape[:2] for i,o in R.items()};print('16-bit pictures:',len(s.P),'%.1f million dots'%(sum(o.shape[0]*o.shape[1] for o in s.P.values())/1e6))
    def scale(s,i,m): a,d,b,c=(v/65536/20 for v in m[:4]);return scale(s.sym(i),i,np.hypot(a,b),np.hypot(c,d),s.T)
    def fill(s,ty,i,m,new):
        """how the 16-bit version fills a shape instead of picture i: never smoothed, each dot as large as those it stands for"""
        k=(i,*s.scale(i,m))
        if k not in s.P: return None
        if k not in s.new: s.new[k]=new(*store(s.P[k]))
        (H,W),(h,w)=s.size[i],s.P[k].shape[:2];x,y=(W/w,H/h) if ty in(64,66) else (1,1) if (h,w)==(H,W) else (k[1][1]/k[1][0],k[2][1]/k[2][0]);a,d,b,c,tx,ty_=m
        return {64:66,65:67}.get(ty,ty),s.new[k],(round(a*x),round(d*y),round(b*x),round(c*y),tx,ty_)
    def sheet(s,i): return s.P[i,(1,2),(1,2)]
