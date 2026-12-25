"""The game's pictures: trim() cuts away the empty space around them, finer() adds a second set at twice the size to switch to.
Both work on the finished list of tags [(type, body), ...] of the SWF."""
import struct,zlib,io,json,zipfile,re
import numpy as np
H=lambda q,k:struct.unpack('<H',q[k:k+2])[0]
class Bits:
    def __init__(s,b,k=0): s.b=b;s.p=k*8
    def u(s,n):
        if not n: return 0
        a=s.p>>3;e=(s.p+n+7)>>3;v=int.from_bytes(s.b[a:e],'big')>>(e*8-s.p-n)&((1<<n)-1);s.p+=n;return v
    def s(s,n):
        v=s.u(n);return v-(1<<n) if n and v>>(n-1) else v
    def end(s): return (s.p+7)//8
def bits(v,n): return format(v&((1<<n)-1),f'0{n}b') if n else ''
def need(vs,mn=0):
    n=mn
    for v in vs:
        k=1
        while not -(1<<(k-1))<=v<(1<<(k-1)): k+=1
        n=max(n,k)
    return n
def pack(s): s+='0'*(-len(s)%8);return int(s,2).to_bytes(len(s)//8,'big') if s else b''
def readmat(q,k):
    """a, d, b, c as 16.16 numbers and the shift in twips; and where the matrix ends"""
    x=Bits(q,k);a=d=65536;b=c=0
    if x.u(1): n=x.u(5);a=x.s(n);d=x.s(n)
    if x.u(1): n=x.u(5);b=x.s(n);c=x.s(n)
    n=x.u(5);return (a,d,b,c,x.s(n),x.s(n)),x.end()
def writemat(m):
    a,d,b,c,tx,ty=m;n=need([a,d]);s='1'+bits(n,5)+bits(a,n)+bits(d,n)
    if b or c: n=need([b,c]);s+='1'+bits(n,5)+bits(b,n)+bits(c,n)
    else: s+='0'
    n=need([tx,ty]);return pack(s+bits(n,5)+bits(tx,n)+bits(ty,n))
def rect(q,k): n=q[k]>>3;return k+(5+4*n+7)//8
VER={2:1,22:2,32:3,83:4}
def shape(t,q):
    """the fills of a shape: where each one starts and ends, its kind, picture and matrix; and where the edges start"""
    v=VER[t];k=rect(q,2)
    if v==4: k=rect(q,k)+1
    s=k;n=q[k];k+=1
    if n==255 and v>1: n=H(q,k);k+=2
    F=[]
    for _ in range(n):
        a=k;ty=q[k];k+=1;i=m=None
        if ty==0: k+=4 if v>2 else 3
        elif ty in(16,18,19):
            _,k=readmat(q,k);g=q[k]&15;k+=1+g*(5 if v>2 else 4)+(2 if ty==19 else 0)
        elif ty in(64,65,66,67): i=H(q,k);m,k=readmat(q,k+2)
        else: raise ValueError(ty)
        F.append((a,k,ty,i,m))
    return s,F,k
def box(t,q,F,k):
    """the rectangle a shape draws, when it is nothing but one upright rectangle filled with one picture; else None"""
    if q[k]: return None   # it has lines
    x=Bits(q,k+1);fb=x.u(4);lb=x.u(4);px=py=0;P=[];fill=0;moves=0
    while True:
        if x.u(1):
            line=x.u(1);n=x.u(4)+2
            if not line: return None
            if x.u(1): dx,dy=x.s(n),x.s(n)
            elif x.u(1): dx,dy=0,x.s(n)
            else: dx,dy=x.s(n),0
            if dx and dy: return None
            px+=dx;py+=dy;P.append((px,py))
        else:
            f=x.u(5)
            if not f: break
            if f&16: return None
            if f&1:
                n=x.u(5);px,py=x.s(n),x.s(n);moves+=1;P.append((px,py))
            if f&2: a=x.u(fb);fill=fill or a
            if f&4: a=x.u(fb);fill=fill or a
            if f&8: x.u(lb)
    if moves>1 or not fill or not P: return None
    xs=sorted({p[0] for p in P});ys=sorted({p[1] for p in P})
    if len(xs)!=2 or len(ys)!=2 or len(P) not in(4,5): return None
    return fill,xs[0],ys[0],xs[1],ys[1]
def onebox(t,q,ty,pic,m,r):
    """a shape with the outer size of q that draws picture pic in the rectangle r"""
    x0,y0,x1,y1=r;k=rect(q,2);v=VER[t]
    if v==4: k=rect(q,k)+1
    n=need([x0,y0]);s=bits(1,4)+bits(0,4)+'0'+'00101'+bits(n,5)+bits(x0,n)+bits(y0,n)+'1'
    for vert,d in((0,x1-x0),(1,y1-y0),(0,x0-x1),(1,y0-y1)): n=need([d],2);s+='11'+bits(n-2,4)+'0'+str(vert)+bits(d,n)
    return q[:k]+b'\x01'+bytes([ty])+struct.pack('<H',pic)+writemat(m)+b'\0'+pack(s+'000000')
def pixels(t,q):
    """a losslessly stored picture as rows of indexes or colours, with what is needed to store it again"""
    w,h=H(q,3),H(q,5)
    if q[2]==3:
        n=q[7]+1;z=zlib.decompress(q[8:]);k=4 if t==36 else 3;st=(w+3)&~3
        o=np.frombuffer(z[n*k:n*k+st*h],np.uint8).reshape(h,st)[:,:w];pal=np.frombuffer(z[:n*k],np.uint8).reshape(n,k)
        a=np.zeros(256,np.uint8);a[:n]=pal[:,3] if k==4 else 255;return o,a[o],(z[:n*k],n)
    o=np.frombuffer(zlib.decompress(q[7:]),np.uint8)[:w*h*4].reshape(h,w,4);return o,(o[...,0] if t==36 else np.full((h,w),255,np.uint8)),None
def store(t,i,o,pal):
    h,w=o.shape[:2]
    if pal: st=(w+3)&~3;return struct.pack('<HBHHB',i,3,w,h,pal[1]-1)+zlib.compress(pal[0]+np.pad(o,((0,0),(0,st-w))).tobytes(),9)
    return struct.pack('<HBHH',i,5,w,h)+zlib.compress(o.tobytes(),9)
def under(L):
    """The menu panel is three pieces that meet edge to edge. At some sizes a hair of background shone through between them,
    so the middle one now reaches one row under its neighbours: the row next to the edge, once more."""
    n=index(L)[4963];t,q=L[n];o,_,pal=pixels(t,q);o=o.copy();o[70]=o[71];o[329]=o[328];L[n]=(t,store(t,4963,o,pal))
def index(L): return {H(q,0):n for n,(t,q) in enumerate(L) if t in(2,6,20,21,22,32,35,36,39,83) and len(q)>1}
def exports(q):
    k=2;o=[]
    for _ in range(H(q,0)): e=q.index(b'\0',k+2);o.append((H(q,k),q[k+2:e].decode('latin1')));k=e+1
    return o
def trim(L):
    """Most pictures are a small figure on a large empty canvas. The empty part was held in graphics memory and drawn,
    for every unit, building and shadow, every frame. Outer sizes stay as they were, since the scripts centre things by them."""
    AT=index(L);named={i for t,q in L if t==56 for i,_ in exports(q)};U={}
    for n,(t,q) in enumerate(L):
        if t not in VER: continue
        try: s,F,k=shape(t,q)
        except ValueError: continue
        P=[f for f in F if f[3] in AT];r=box(t,q,F,k) if P else None
        ok=len(P)==1 and r and F[r[0]-1] is P[0] and P[0][4][2:4]==(0,0) and P[0][4][:2]==(20<<16,20<<16)
        for f in P: U.setdefault(f[3],[]).append((n,f,r) if ok else None)
    was=now=cut=0;OFF={}
    for i,us in U.items():
        t,q=L[AT[i]]
        if None in us or i in named or t not in(20,36): continue
        o,a,pal=pixels(t,q);h,w=a.shape;ys=np.flatnonzero(a.any(1));xs=np.flatnonzero(a.any(0))
        if not len(ys): x0=y0=0;x1=y1=1
        else: x0,x1,y0,y1=max(0,int(xs[0])-1),min(w,int(xs[-1])+2),max(0,int(ys[0])-1),min(h,int(ys[-1])+2)
        if (x1-x0)*(y1-y0)>.85*w*h: continue
        was+=w*h;now+=(x1-x0)*(y1-y0);cut+=1;OFF[i]=(x0,y0)
        L[AT[i]]=(t,store(t,i,o[y0:y1,x0:x1],pal))
        for n,f,r in us:
            tt,qq=L[n];_,_,_,_,(a_,d_,b_,c_,tx,ty)=f;X,Y=tx+x0*20,ty+y0*20
            R=(max(r[1],X),max(r[2],Y),min(r[3],X+(x1-x0)*20),min(r[4],Y+(y1-y0)*20))
            if R[0]>=R[2] or R[1]>=R[3]: R=(X,Y,X+20,Y+20)
            L[n]=(tt,onebox(tt,qq,f[2],i,(a_,d_,0,0,X,Y),R))
    print(f'pictures trimmed: {cut}, {was/1e6:.1f} -> {now/1e6:.1f} million dots');return OFF
# ---- the finer set ----
def jpeg(o,q=84):
    """a picture (colours 0..255 already multiplied by their opacity, and the opacity) as the file stores photos: (tag type, body without id)"""
    from PIL import Image
    o=np.clip(np.rint(o),0,255).astype(np.uint8);f=io.BytesIO();Image.fromarray(o[...,:3]).save(f,'JPEG',quality=q,subsampling=2,optimize=True);j=f.getvalue()
    if o[...,3].min()==255: return 21,j
    return 35,struct.pack('<I',len(j))+j+zlib.compress(o[...,3].tobytes(),9)
def unjpeg(t,q):
    from PIL import Image
    j=q if t==21 else q[4:4+struct.unpack('<I',q[:4])[0]];o=np.array(Image.open(io.BytesIO(j)).convert('RGB'))
    a=np.full(o.shape[:2],255,np.uint8) if t==21 else np.frombuffer(zlib.decompress(q[4+len(j):]),np.uint8).reshape(o.shape[:2]);return np.dstack([o,a]).astype(np.float32)
def parts(t,q):
    """a placement taken apart: depth, character, matrix, colours, ratio, name, mask depth, and the filters and the like at the end"""
    f=q[0];g=q[1] if t==70 else 0;k=2 if t==70 else 1;P=dict(t=t,f=f,g=g,d=H(q,k),c=None,m=b'',x=b'',r=b'',n=b'',k=b'');k+=2
    if g&8: raise ValueError('class name')
    if f&2: P['c']=H(q,k);k+=2
    if f&4: e=readmat(q,k)[1];P['m']=q[k:e];k=e
    if f&8: x=Bits(q,k);a=x.u(1);m=x.u(1);n=x.u(4);x.p+=n*4*(a+m);e=x.end();P['x']=q[k:e];k=e
    if f&16: P['r']=q[k:k+2];k+=2
    if f&32: e=q.index(b'\0',k)+1;P['n']=q[k:e];k=e
    if f&64: P['k']=q[k:k+2];k+=2
    P['z']=q[k:];return P
def join(P):
    f=(P['f']&0x81)|(2 if P['c'] is not None else 0)|(4 if P['m'] else 0)|(8 if P['x'] else 0)|(16 if P['r'] else 0)|(32 if P['n'] else 0)|(64 if P['k'] else 0)
    return raw(P['t'],bytes([f])+(bytes([P['g']]) if P['t']==70 else b'')+struct.pack('<H',P['d'])+(struct.pack('<H',P['c']) if P['c'] is not None else b'')+P['m']+P['x']+P['r']+P['n']+P['k']+P['z'])
def newfill(t,q,fn):
    """the shape with every picture fill passed through fn(kind, picture, matrix)"""
    s,F,k=shape(t,q);o=q[:F[0][0]]
    for a,b,ty,i,m in F:
        n=fn(ty,i,m) if i is not None and i!=65535 else None
        o+=q[a:b] if n is None else bytes([n[0]])+struct.pack('<H',n[1])+writemat(n[2])
    return o+q[k:]
STEP=bytes([0x96,6,0,0])+b'ccHD\0'+b'\x1c\x12\x9d\2\0\5\0\x81\2\0\1\0'+bytes([0x96,5,0,0])+b'ccW\0'+bytes([0x96,2,0,5,1])+b'\x1d\7\0'
def finer(L,hd,clones,wraps,first,off,extra={}):
    """Adds the pictures of the zip file hd, twice as fine as the originals, without touching those.
    clones: symbols that get a complete second version, name + _hd, for things that come, go and change all the time.
    off: what trim() returned. extra: the same for pictures that are not in the zip file, id: (picture, or its tag type and body, and its box).
    wraps: symbols in which each picture becomes a little clip holding both versions, which can be switched where it stands."""
    AT=index(L);X={n:i for t,q in L if t==56 for i,n in exports(q)};Z=zipfile.ZipFile(hd);B={int(k):v for k,v in json.loads(Z.read('box.json')).items()};B.update({i:b for i,(_,b) in extra.items()});get=lambda i: extra[i][0] if i in extra else Z.read(f'{i}.jpg')
    names=set(Z.namelist())|{f'{i}.jpg' for i in extra};N=[];free=[first];PIC={};COPY={}
    def new(t,body): i=free[0];free[0]+=1;assert i not in AT;N.append((t,struct.pack('<H',i)+body));return i
    def pic(i):
        if i not in PIC:
            PIC[i]=None
            if f'{i}.jpg' in names: g=get(i);PIC[i]=new(*g) if isinstance(g,tuple) else new(35 if B[i][4] else 21,g)
        return PIC[i]
    def fine(ty,i,m):
        # what is stretched out of shape, like the sidebar's edge and the frame around the map, stays the original
        if abs(abs(m[0])-abs(m[1]))>1300: return None
        soft={66:64,67:65}.get(ty,ty);p=pic(i)
        if p is None: return (soft,i,m) if soft!=ty else None
        a,d,b,c,tx,ty_=m;x,y=(u-v for u,v in zip(B[i][:2],off.get(i,(0,0))))
        return soft,p,(a//2,d//2,b//2,c//2,tx+(a*x+c*y>>16),ty_+(b*x+d*y>>16))
    def soften(ty,i,m): s={66:64,67:65}.get(ty,ty);return (s,i,m) if s!=ty else None
    def leaf(i,shadow):
        k=(i,shadow)
        if k not in COPY:
            t,q=L[AT[i]];COPY[k]=i
            try: r=newfill(t,q,soften if shadow else fine)
            except (ValueError,IndexError): r=q
            if r!=q: COPY[k]=new(t,r[2:])
        return COPY[k]
    def copy(i,shadow=False):
        """a second version of a character, or the same one when nothing in it has a finer picture"""
        k=(i,shadow)
        if k in COPY: return COPY[k]
        if i not in AT: return i
        t,q=L[AT[i]]
        if t in VER: return leaf(i,shadow)
        if t!=39: return i
        COPY[k]=i;o=q[2:4];ch=False
        for tt,p in inner(q):
            if tt in(26,70):
                P=parts(tt,p)
                if P['c'] is not None:
                    n=copy(P['c'],shadow or P['n']==b'shadow\0');ch=ch or n!=P['c'];P['c']=n;o+=join(P);continue
            o+=raw(tt,p)
        if ch: COPY[k]=new(39,o)
        return COPY[k]
    EX=[]
    for n in clones:
        i=copy(X[n]);assert i!=X[n],n;EX.append((i,n+'_hd'))
    BOTH={};done=set()
    def both(i):
        """the clip that holds a picture's two versions"""
        if i not in BOTH:
            h=leaf(i,False);BOTH[i]=i
            if h!=i:
                pl=lambda c:raw(26,b'\6'+struct.pack('<HH',1,c)+writemat((65536,65536,0,0,0,0)))
                BOTH[i]=new(39,struct.pack('<H',2)+raw(12,STEP)+pl(i)+raw(1,b'')+raw(28,struct.pack('<H',1))+pl(h)+raw(1,b'')+raw(0,b''))
        return BOTH[i]
    def wrap(i):
        if i in done or i not in AT or L[AT[i]][0]!=39: return
        done.add(i);q=L[AT[i]][1];o=q[:4];there={};ch=False
        for tt,p in inner(q):
            if tt in(5,28): there.pop(H(p,2 if tt==5 else 0),None)
            if tt in(26,70):
                P=parts(tt,p);old=there.get(P['d']);clip=False
                if P['c'] is not None and P['c'] in AT:
                    wrap(P['c'])
                    # masks stay as they are
                    if L[AT[P['c']]][0] in VER and not P['k'] and both(P['c'])!=P['c']: P['c']=both(P['c']);ch=clip=True
                    if P['f']&1 and old and (clip or old['clip']):
                        # a clip cannot take another one's place in one step as a shape can: take away, then put, all else as it was
                        o+=raw(28,struct.pack('<H',P['d']));P['f']&=~1
                        for z in 'mxrnk': P[z]=P[z] or old[z]
                        if P['t']==26 and old['t']==70: P['t'],P['g'],P['z']=70,old['g'],old['z']
                elif old: clip=old['clip']
                there[P['d']]={**(old or {}),**{z:v for z,v in P.items() if v or not old},'clip':clip};o+=join(P);continue
            o+=raw(tt,p)
        if ch: L[AT[i]]=(39,o)
    for n in wraps: wrap(X[n])
    return N,EX,B,Z
def raw(t,q): return struct.pack('<H',t<<6|63)+struct.pack('<I',len(q))+q if len(q)>=63 or t==39 else struct.pack('<H',t<<6|len(q))+q
def inner(q):
    k=4
    while k<len(q):
        t=H(q,k);k+=2;l=t&63;t>>=6
        if l==63: l=struct.unpack('<I',q[k:k+4])[0];k+=4
        yield t,q[k:k+l];k+=l
        if t==0: return
