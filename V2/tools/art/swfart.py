import sys,os,zlib,struct,importlib.util,numpy as np,io
from PIL import Image
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sp=importlib.util.spec_from_file_location('art',ROOT+'/V1/pc/src/art.py');A=importlib.util.module_from_spec(sp);sp.loader.exec_module(A)
def load(p):
    d=open(p,'rb').read();b=zlib.decompress(d[8:]) if d[:3]==b'CWS' else d[8:];n=b[0]>>3;o=(5+4*n+7)//8+4;L=[]
    while o<len(b):
        t=A.H(b,o);o+=2;l=t&63;t>>=6
        if l==63: l=struct.unpack('<I',b[o:o+4])[0];o+=4
        L.append((t,b[o:o+l]));o+=l
    return L
L=load(ROOT+'/original/game.swf');AT=A.index(L);X={}
for t,q in L:
    if t==56:
        for i,n in A.exports(q): X[n]=i
def frames(i):
    t,q=L[AT[i]];cur={};out=[];lab=''
    for tt,p in A.inner(q):
        if tt==43: lab=p.split(b'\0')[0].decode('latin1')
        elif tt in(26,70):
            P=A.parts(tt,p);c=cur.get(P['d'],[None,None,''])
            cur[P['d']]=[P['c'] if P['c'] is not None else c[0],P['m'] or c[1],P['n'].strip(b'\0').decode('latin1') if P['n'] else c[2]]
        elif tt==28: cur.pop(A.H(p,0),None)
        elif tt==5: cur.pop(A.H(p,2),None)
        elif tt==1: out.append((lab,{k:list(v) for k,v in cur.items()}));lab=''
    return out
IM={}
def bitmap(i):
    """RGBA array (not premultiplied) and the bytes the picture takes in the file"""
    if i not in IM:
        t,q=L[AT[i]]
        if t in(20,36):
            f,w,h=q[2],A.H(q,3),A.H(q,5)
            if f==3:
                n=q[7]+1;k=4 if t==36 else 3;d=np.frombuffer(zlib.decompress(q[8:]),np.uint8);pal=d[:n*k].reshape(n,k).astype(np.float32);row=(w+3)&~3;px=pal[d[n*k:n*k+row*h].reshape(h,row)[:,:w]]
                if k==3: px=np.concatenate([px,np.full((h,w,1),255,np.float32)],2)
            else:
                d=np.frombuffer(zlib.decompress(q[7:]),np.uint8)[:w*h*4].reshape(h,w,4).astype(np.float32);px=d[...,[1,2,3,0]].copy()
                if t==20: px[...,3]=255
            a=px[...,3:4];c=np.where(a>0,px[...,:3]*255/np.maximum(a,1),0) if t==36 else px[...,:3]
            IM[i]=(np.concatenate([np.clip(c,0,255),a],2).round().astype(np.uint8),len(q))
        else:
            if t==35: n=struct.unpack('<I',q[2:6])[0];j=q[6:6+n];al=zlib.decompress(q[6+n:])
            else: j=q[2:];al=None
            if j[:4]==b'\xff\xd9\xff\xd8': j=j[4:]
            im=Image.open(io.BytesIO(j)).convert('RGB');im=np.array(im);a=np.frombuffer(al,np.uint8)[:im.shape[0]*im.shape[1]].reshape(im.shape[:2]+(1,)) if al else np.full(im.shape[:2]+(1,),255,np.uint8)
            IM[i]=(np.concatenate([im,a],2),len(q))
    return IM[i]
def mat(m): return A.readmat(m,0)[0] if m else None
def pics(i,ox=0,oy=0,fr=0,depth=0):
    """every picture under a symbol: (bitmap id, x, y) in points"""
    t,q=L[AT[i]]
    if t in A.VER:
        o=[]
        for f in A.shape(t,q)[1]:
            if f[3] and f[3]!=65535 and f[4]: m=f[4];o.append((f[3],ox+m[4]/20,oy+m[5]/20,m[0]/65536/20))
        return o
    if t==39:
        F=frames(i);o=[]
        for d,(c,m,n) in sorted(F[min(fr,len(F)-1)][1].items()):
            if c in AT:
                M=mat(m);o+=pics(c,ox+(M[4]/20 if M else 0),oy+(M[5]/20 if M else 0),0,depth+1)
        return o
    return []
def draw(ps,pad=2):
    if not ps: return None,0,0
    B=[(bitmap(i)[0],x,y) for i,x,y,_ in ps];x0=min(int(np.floor(x)) for _,x,y in B);y0=min(int(np.floor(y)) for _,x,y in B);x1=max(int(np.ceil(x))+b.shape[1] for b,x,y in B);y1=max(int(np.ceil(y))+b.shape[0] for b,x,y in B)
    im=Image.new('RGBA',(x1-x0,y1-y0))
    for b,x,y in B:
        p=Image.new('RGBA',im.size);p.paste(Image.fromarray(b),(int(round(x))-x0,int(round(y))-y0));im=Image.alpha_composite(im,p)
    return im,x0,y0
