#!/usr/bin/env python3
"""Rebuild V1/pc/game.swf from original/game.swf: apply script edits, widen art to 712x400 (16:9), expose original art for reuse.
Usage: FFDEC=/path/to/ffdec-cli.jar python3 build.py [test.swf]   (a file name builds a test copy with cheat hooks)"""
import zlib,struct,subprocess,os,re,shutil,sys
W=712;OX=56;VX=150;VW=W-VX;K=W/600
HERE=os.path.dirname(os.path.abspath(__file__));TEST=os.path.abspath(sys.argv[1]) if len(sys.argv)>1 else None
os.chdir(HERE);ROOT=os.path.dirname(os.path.dirname(os.path.dirname(HERE)));ORIG=ROOT+'/original/game.swf'
JAR=os.environ.get('FFDEC','ffdec/ffdec-cli.jar')  # JPEXS ffdec-cli.jar
# the original scripts are decompiled locally on the first build and never committed
if not os.path.isdir('out/game'): subprocess.run(['java','-Xmx3g','-jar',JAR,'-config','autoDeobfuscate=1','-format','script:as','-export','script','out/game',ORIG],check=True)
import importlib.util
spec=importlib.util.spec_from_file_location('edits',HERE+'/edits.py');ed=importlib.util.module_from_spec(spec);spec.loader.exec_module(ed)
shutil.rmtree('imp',ignore_errors=True);ed.run('out/game/scripts/frame_201','imp/scripts/frame_201',HERE+'/cc.as')
OUT=TEST or ROOT+'/V1/pc/game.swf'
ed.pack('imp/scripts/frame_201',ROOT+'/original/dialogue.xml')
os.makedirs('imp/scripts/DefineSprite_973_smoke/frame_1');shutil.copy(HERE+'/smoke.as','imp/scripts/DefineSprite_973_smoke/frame_1/DoAction.as')
# the menu's own clip starts the briefing films: from the set of pictures in use
f_='DefineSprite_4961_panel/frame_70';t=re.sub(r'^var §.*\n','',open(f'out/game/scripts/{f_}/DoAction.as').read(),flags=re.M);k='movieholder.attachMovie("movie",';assert t.count(k)==1
os.makedirs(f'imp/scripts/{f_}');open(f'imp/scripts/{f_}/DoAction.as','w').write(t.replace(k,'movieholder.attachMovie(_root.cfFine("movie"),'))
if TEST:
    p='imp/scripts/frame_201/DoAction_28.as';t=open(p).read();k='   var g = panel.game;\n   var ct = g.level.control;\n';assert t.count(k)==1
    open(p,'w').write(ed.tok(open(HERE+'/hooks.as').read())+t.replace(k,k+'   var hk = ccHook(c,a,b,d,e,f);\n   if(hk != undefined){ return hk; }\n'))
r=subprocess.run(['java','-Xmx3g','-jar',JAR,'-config','autoDeobfuscate=1','-importScript',ORIG,'tmp.swf','imp'],capture_output=True,text=True)
o=[l for l in (r.stdout+r.stderr).splitlines() if 'JAVA' not in l and l.strip()]
if any('rror' in l or 'xception' in l for l in o): print('\n'.join(o[-25:]));sys.exit(1)
d=open('tmp.swf','rb').read();b=zlib.decompress(d[8:]) if d[:3]==b'CWS' else d[8:]
class Bits:
    def __init__(s,b): s.v=''.join(f'{x:08b}' for x in b);s.p=0
    def u(s,n):
        r=int(s.v[s.p:s.p+n] or '0',2);s.p+=n;return r
    def s(s,n):
        r=s.u(n);return r-(1<<n) if n and r>>(n-1) else r
def rdm(b):
    x=Bits(b[:32]);a=[1,1];r=None
    if x.u(1):k=x.u(5);a=[x.s(k)/65536,x.s(k)/65536]
    if x.u(1):k=x.u(5);r=[x.s(k)/65536,x.s(k)/65536]
    k=x.u(5);t=[x.s(k)/20,x.s(k)/20];return a,r,t,(x.p+7)//8
def sb(vs,mn=0):
    n=mn
    for v in vs:
        k=1
        while not -(1<<(k-1))<=v<(1<<(k-1)):k+=1
        n=max(n,k)
    return n
def bs(v,n): return format(v&((1<<n)-1),f'0{n}b') if n else ''
def pack(s): s+='0'*(-len(s)%8);return bytes(int(s[i:i+8],2) for i in range(0,len(s),8))
def wrm(a,r,t):
    s='';q=[round(x*65536) for x in a]
    n=sb(q);s+='1'+bs(n,5)+bs(q[0],n)+bs(q[1],n)
    if r:
        q=[round(x*65536) for x in r];n=sb(q);s+='1'+bs(n,5)+bs(q[0],n)+bs(q[1],n)
    else:s+='0'
    q=[round(x*20) for x in t];n=sb(q);s+=bs(n,5)+bs(q[0],n)+bs(q[1],n);return pack(s)
def tag(t,q): return struct.pack('<H',t<<6|63)+struct.pack('<I',len(q))+q if len(q)>=63 or t in(39,) else struct.pack('<H',t<<6|len(q))+q
def tags(b,o):
    while o<len(b):
        t=struct.unpack('<H',b[o:o+2])[0];o+=2;l=t&63;t>>=6
        if l==63:l=struct.unpack('<I',b[o:o+4])[0];o+=4
        yield t,b[o:o+l];o+=l
        if t==0:return
def rawtags(b,o):
    while o<len(b):
        s=o;t=struct.unpack('<H',b[o:o+2])[0];o+=2;l=t&63;t>>=6
        if l==63:l=struct.unpack('<I',b[o:o+4])[0];o+=4
        yield t,b[o:o+l],b[s:o+l];o+=l
        if t==0:return
def place(dep,ch,a=(1,1),t=(0,0),name=None,clip=None):
    f=2|4|(32 if name else 0)|(64 if clip else 0);q=bytes([f])+struct.pack('<HH',dep,ch)+wrm(a,None,t)
    if name:q+=name.encode()+b'\0'
    if clip:q+=struct.pack('<H',clip)
    return tag(26,q)
def sprite(i,body,frames=1): return tag(39,struct.pack('<HH',i,frames)+body+tag(0,b''))
SF=tag(1,b'')
def edit(i,w,h,size,col,align,font=683,var='message',multi=False):
    n=sb([-40,int(w*20),int(h*20)]);rc=pack(bs(n,5)+bs(-40,n)+bs(int(w*20),n)+bs(-40,n)+bs(int(h*20),n))
    fl=0x01|0x04|0x08|0x80|(0x60 if multi else 0);f2=0x01|0x10|0x20  # hasfont,color,readonly,hastext? ; outlines,noselect,layout
    fl=0x80|0x08|0x04|0x01|(0x60 if multi else 0)
    q=struct.pack('<H',i)+rc+bytes([fl,0x01|0x10|0x20])+struct.pack('<HH',font,int(size*20))+bytes(col)+bytes([align])+struct.pack('<HHHh',0,0,0,0 if not multi else -40)+var.encode()+b'\0'+b'\0'
    return tag(37,q)
def wide(a,t): return [a[0]*K,a[1]],[t[0]*K-OX,t[1]]
def shift(dx,dy=0): return lambda a,t:(a,[t[0]+dx,t[1]+dy])
# (sprite, depth, original char or None): matrix edit
ART=60001
R={(921,85):wide,(4961,85):wide,(4961,86):wide,(4940,1):wide,(4940,2):wide,(4940,25):wide,(4940,29):wide,(4940,12):None,
 (4940,38):shift(-OX),(4940,55):shift(OX),(4954,2):wide,(4827,1):wide,(4827,2):None,(4827,4):wide,
 (4566,1):wide,(4566,2):wide,(4974,1):wide,(4974,2):wide,(4569,1):lambda a,t:([a[0]*K,a[1]],[0,0])}
BAR=lambda a,t:([a[0]*1.386,a[1]],[t[0]-115,t[1]])
R[(4885,1)]=BAR
SWAP={(4569,26):60001}
TEXTPOS=VX+VW/2-375
# ---- the title and pop-ups: filters that had to be worked out again every frame ----
def cxlen(p,k):
    x=Bits(p[k:k+40]);a=x.u(1);m=x.u(1);n=x.u(4);x.p+=n*4*(a+m);return (x.p+7)//8
FL={0:23,1:9,2:15,3:27,6:80}
def nofilter(p):
    """a PlaceObject3 without its filters"""
    if not p[1]&1: return p
    k=4
    if p[0]&2:k+=2
    if p[0]&4:k+=rdm(p[k:])[3]
    if p[0]&8:k+=cxlen(p,k)
    if p[0]&16:k+=2
    if p[0]&32:k=p.index(b'\0',k)+1
    if p[0]&64:k+=2
    e=k+1
    for _ in range(p[k]): e+=1+FL[p[e]]
    return p[:1]+bytes([p[1]&~1])+p[2:k]+p[e:]
fx32=lambda v:struct.pack('<i',int(v*65536))
def glow(bx,by,inner): return b'\x02\xff\xff\xff\xff'+fx32(bx)+fx32(by)+b'\0\x02'+bytes([0xA1 if inner else 0x21])
def blur(bx): return b'\x01'+fx32(bx)+fx32(0)+b'\x08'
def place3(dep,ch,name,fl): return tag(70,bytes([2|4|32,1])+struct.pack('<HH',dep,ch)+wrm((1,1),None,(0,0))+name.encode()+b'\0'+bytes([len(fl)])+b''.join(fl))
def crop(i,pic,pieces,smooth=False):
    """a shape made of rectangles cut from one picture: (x,y,w,h, scale x, scale y, shift x, shift y)"""
    tw=lambda v:int(round(v*20));xs=[tw(v) for a in pieces for v in(a[0],a[0]+a[2])];ys=[tw(v) for a in pieces for v in(a[1],a[1]+a[3])]
    n=sb([min(xs),max(xs),min(ys),max(ys)]);q=struct.pack('<H',i)+pack(bs(n,5)+bs(min(xs),n)+bs(max(xs),n)+bs(min(ys),n)+bs(max(ys),n))+bytes([len(pieces)])
    for x,y,w,h,sx,sy,tx,ty in pieces: q+=bytes([0x41 if smooth else 0x43])+struct.pack('<H',pic)+wrm((sx*20,sy*20),None,(tx,ty))
    q+=b'\0';fb=len(pieces).bit_length();s=bs(fb,4)+bs(0,4)
    for k,(x,y,w,h,*_) in enumerate(pieces):
        a,c,d,e=tw(x),tw(y),tw(x+w)-tw(x),tw(y+h)-tw(y);n=sb([a,c]);s+='0'+'00101'+bs(n,5)+bs(a,n)+bs(c,n)+bs(k+1,fb)
        for vert,v in((0,d),(1,e),(0,-d),(1,-e)): m=sb([v],2);s+='11'+bs(m-2,4)+'0'+bs(vert,1)+bs(v,m)
    return tag(32,q+pack(s+'000000'))
STILL={4940:{30,38,55},4566:{3,6},4974:{3}}  # panels that slid in through a blur and kept it, at strength nothing, for good
ICONS={4850:(60301,4848,200),4859:(60302,4857,200),4862:(60303,4860,200)};AVA=(60304,4851,0)  # sprite: (new sprite, picture, where the picture starts)
SHIPS={4835:(4832,60310,(107,115)),4839:(4836,60313,(111,122))}
def shine():
    """Ready-made steps of the title's flickering crystal and shimmering letters; cc.as shows one at a time."""
    N=[]
    def steps(i,pic,dx,lists):
        a=picture(pic)[...,3]>0;y0,y1=np.flatnonzero(a.any(1))[[0,-1]];x0,x1=np.flatnonzero(a.any(0))[[0,-1]]
        N.append(crop(i+20,pic,[(int(x0)+dx,int(y0),int(x1-x0)+1,int(y1-y0)+1,1,1,dx,0)]));N.append(sprite(i+40,place(1,i+20)+SF))
        N.append(sprite(i,b''.join(place3(k+1,i+40,f'v{k}',l) for k,l in enumerate(lists))+SF))
    for i,pic,dx in ICONS.values(): steps(i,pic,dx,[[glow(a,a,1),glow(c,20,0)] for a,c in [(4,70),(9,190),(14,110),(18,230),(21,150)]])
    steps(*AVA,[[glow(20,20,0)]+([blur(k*12.5)] if k else []) for k in range(9)])
    G={4863:b''.join(N)}
    # the ships come out of the distance blurred; two softened pictures do that without a filter
    import cv2
    for sid,(pic,i,_) in SHIPS.items():
        o=picture(pic);h,w=o.shape[:2];o=np.pad(o,((24,24+(-h)%8),(24,24+(-w)%8),(0,0)))
        for n,(size,f) in enumerate([(13,4),(5,2)]):
            s=shrink(cv2.blur(cv2.blur(o,(size,size)),(size,size)),f,f);G[sid]=G.get(sid,b'')+bmp(i+n,s)+crop(i+n+60,i+n,[(-24,-24,o.shape[1],o.shape[0],f,f,-24,-24)],True)
    return G
btn_text=None
seen={}
def fix(sid,q):
    global btn_text
    out=b'';fr=1
    for t,p in tags(q,4):
        fr+=t==1
        if t==70 and (dep_:=struct.unpack('<H',p[2:4])[0]) in STILL.get(sid,()): p=nofilter(p)
        if sid in SHIPS and t==70:
            pic,i,(f1,f2)=SHIPS[sid];new={101:i+60,f1:i+61,f2:pic+1}.get(fr);p=nofilter(p)
            if fr!=101 and new: out+=tag(28,struct.pack('<H',1))
            k=4+(2 if p[0]&2 else 0);l=rdm(p[k:])[3]
            out+=tag(26,bytes([4|(2 if new else 1)])+p[2:4]+(struct.pack('<H',new) if new else b'')+p[k:k+l]);continue
        if sid==4863 and t==26 and p[0]&2 and (c:=struct.unpack('<H',p[3:5])[0]) in {**ICONS,4853:AVA}:
            l=rdm(p[5:])[3];out+=place(struct.unpack('<H',p[1:3])[0],{**ICONS,4853:AVA}[c][0],*rdm(p[5:])[:3:2],p[5+l:p.index(b'\0',5+l)].decode());continue
        if t in(26,70):
            k0=1 if t==26 else 2;f=p[0];dep=struct.unpack('<H',p[k0:k0+2])[0];k=k0+2;ch=None
            if t==70 and p[1]&8: raise Exception('classname')
            if f&2:ch=struct.unpack('<H',p[k:k+2])[0];k+=2
            fn=R.get((sid,dep));sw=SWAP.get((sid,dep))
            if sid==4569 and ch==4536: fn=shift(TEXTPOS)
            if sid==4569 and ch==4528: fn=shift(TEXTPOS)
            if sid==4944 and dep==3:btn_text=p
            np=p
            if sw and ch: np=np[:k-2]+struct.pack('<H',sw)+np[k:]
            if fn and f&4:
                a,r,tr,l=rdm(p[k:]);a,tr=fn(a,tr);np=np[:k]+wrm(a,r,tr)+p[k+l:];seen[(sid,dep)]=1
            p=np
        out+=tag(t,p)
    return q[:4]+out
n=b[0]>>3;ho=(5+4*n+7)//8;fps=b[ho:ho+4]
hdr=pack(bs(16,5)+bs(0,16)+bs(W*20,16)+bs(0,16)+bs(8000,16))+fps
out=[];lst=list(rawtags(b,ho+4))
# ---- pictures: sheets made from the original art, so still things can be painted once ----
import io
import numpy as np
from PIL import Image
RAW={};JTAB=b''
for t_,q_ in tags(b,ho+4):
    if t_ in(2,6,20,21,22,32,33,35,36,39): RAW[struct.unpack('<H',q_[:2])[0]]=(t_,q_)
    if t_==8: JTAB=q_
def frames(sid):
    """what stands on the bottom layer of a sprite, frame by frame"""
    o=[];cur=None
    for t,p in tags(RAW[sid][1],4):
        if t in(26,70):
            k=3 if t==26 else 4
            if p[0]&2: cur=struct.unpack('<H',p[k:k+2])[0]
        if t==1: o.append(cur)
    return o
def fillof(sid):
    """the picture a one-picture shape is filled with"""
    x=RAW[sid][1];k=2;n=x[k]>>3;k+=(5+4*n+7)//8;m=x[k];k+=1
    for _ in range(m):
        assert x[k] in(0x40,0x41,0x42,0x43),sid
        i=struct.unpack('<H',x[k+1:k+3])[0];k+=3;k+=rdm(x[k:])[3]
        if i!=65535: return i
def picture(i):
    t,x=RAW[i]
    if t in(20,36):
        w,h=struct.unpack('<HH',x[3:7]);A=t==36
        if x[2]==3:
            n=x[7]+1;z=zlib.decompress(x[8:]);k=4 if A else 3;pal=np.zeros((256,4),np.uint8);pal[:n,:k]=np.frombuffer(z[:n*k],np.uint8).reshape(n,k)
            if not A: pal[:n,3]=255
            st=(w+3)&~3;o=pal[np.frombuffer(z[n*k:n*k+st*h],np.uint8).reshape(h,st)[:,:w]]
        else:
            z=np.frombuffer(zlib.decompress(x[7:]),np.uint8)[:w*h*4].reshape(h,w,4);o=np.dstack([z[...,1:],z[...,0] if A else np.full((h,w),255,np.uint8)])
        return o.astype(np.float32)   # colours multiplied by their opacity, as the file stores them
    fix=lambda d:(lambda e:e[e.index(b'\xff\xd8'):])(d.replace(b'\xff\xd9\xff\xd8',b''))
    if t==35:
        n=struct.unpack('<I',x[2:6])[0];im=np.array(Image.open(io.BytesIO(fix(x[6:6+n]))).convert('RGB'));a=np.frombuffer(zlib.decompress(x[6+n:]),np.uint8).reshape(im.shape[:2])
    else: im=np.array(Image.open(io.BytesIO(fix(JTAB[:-2]+x[4:] if t==6 else x[2:]))).convert('RGB'));a=np.full(im.shape[:2],255,np.uint8)
    return np.dstack([im,a]).astype(np.float32)
def bmp(i,o):
    o=np.clip(np.rint(o),0,255).astype(np.uint8);h,w=o.shape[:2]
    return tag(36,struct.pack('<HBHH',i,5,w,h)+zlib.compress(np.dstack([o[...,3],o[...,:3]]).tobytes(),9))
def grid(cells,cols):
    h,w=cells[0].shape[:2];rows=-(-len(cells)//cols);o=np.zeros((rows*h,cols*w,4),np.float32)
    for n,c in enumerate(cells): o[n//cols*h:n//cols*h+h,n%cols*w:n%cols*w+w]=c
    return o
def shrink(c,fy,fx): h,w=c.shape[:2];return c.reshape(h//fy,fy,w//fx,fx,4).mean((1,3))
SNOW=np.array([[.376781,1.182397,.150822,40.415],[.547781,1.011396,.150822,40.415],[.547781,1.182397,-.020178,40.415]],np.float32)  # the original's snow filter
def snow(c):
    a=c[...,3:4];k=np.maximum(a,1)/255;rgb=c[...,:3]/k;return np.dstack([np.clip(rgb@SNOW[:,:3].T+SNOW[:,3],0,255)*k*(a>0),a])
def sheets():
    """(id, name, tag) of every new picture"""
    ident={n:i for t,q in tags(b,ho+4) if t==56 for i,n in exports(q)}
    rock=[picture(fillof(c)) for c in frames(ident['tile'])];ore=[picture(fillof(c)) for c in frames(ident['bait'])];fog=[picture(fillof(c)) for c in frames(ident['shroud'])]
    assert len(rock)==50 and len(ore)==4 and len(fog)==16 and all(c.shape==(48,96,4) for c in rock+ore+fog)
    ground=np.array([0xC4,0x5C,0x2E],np.float32)
    def mini(c,ore=False):
        s=shrink(c,6,12)
        if ore:   # crystals keep their sparkle at this size: the bright facets count most
            l=c[...,:3].sum(2,keepdims=True);w=np.dstack([l*l]*4);w[...,3]=0;q=shrink(np.dstack([c[...,:3]*w[...,:1],w[...,:1]]),6,12);col=q[...,:3]/np.maximum(q[...,3:4],1);k=np.minimum(1,s[...,3:4]/255*1.6);s=np.dstack([col*k,k*255])
        return np.dstack([s[...,:3]+ground*(1-s[...,3:4]/255),np.full(s.shape[:2],255,np.float32)])
    return [(60201,'cc_tiles',bmp(60201,grid(rock+ore,10))),(60202,'cc_snow',bmp(60202,grid([snow(c) for c in rock]+ore,10))),
        (60203,'cc_mini',bmp(60203,grid([mini(c) for c in rock]+[mini(c,True) for c in ore],10))),(60204,'cc_fog',bmp(60204,grid([shrink(c,2,2) for c in fog],4)))]
def exports(q):
    o=[];k=2
    for _ in range(struct.unpack('<H',q[:2])[0]): i=struct.unpack('<H',q[k:k+2])[0];e=q.index(b'\0',k+2);o.append((i,q[k+2:e].decode('latin1')));k=e+1
    return o
# new sprites built only from original art
def mirror(ch,keep): return place(1,ch)
def newtags():
    N=[]
    A=lambda i,name,body,fr=1:(N.append(sprite(i,body,fr)),EX.append((i,name)))
    EX=[]
    k=VW/449
    # sidebar art untouched; the map frame is stretched over the wider view
    N.append(crop(60002,4511,[(0,0,150.5,400,1,1,0,0),(150,0,VW,400,k,1,150-151*k,0)]));A(60001,'cc_hudart',place(1,60002)+SF)
    A(60004,'cc_panel',place(1,4964)+SF)
    A(60005,'cc_bg',place(1,4952,(K,1))+SF)
    A(60006,'cc_dim',place(1,4537 if 0 else 174,(K,1))+SF)
    f=btn_text
    A(60007,'cc_btn',place(1,4546)+tag(70,f)+SF+tag(26,bytes([1|2])+struct.pack('<HH',1,4544))+SF,2)
    A(60008,'cc_good',place(1,4890,(1,1),(-45,-170))+SF)
    A(60009,'cc_evil',place(1,4913,(1,1),(-555,-170))+SF)
    A(60010,'cc_chev',place(1,4877)+SF)
    i=60020
    for nm,w,h,s,c,al,fo,mu in [('l12',190,14,12,(0,0,0,255),0,683,0),('r12',90,14,12,(0,0,0,255),1,683,0),('c12',150,14,12,(0,0,0,255),2,683,0),('c14',400,18,14,(0,0,0,255),2,683,0),('c20',500,26,20,(0,0,0,255),2,683,0),('l14',260,18,14,(0,0,0,255),0,683,0),('r14',200,18,14,(0,0,0,255),1,683,0),('num',46,14,12,(255,255,255,255),1,683,0),('l12w',150,30,12,(0,0,0,255),0,683,1),('c12w',222,60,12,(60,60,60,255),2,683,1)]:
        N.append(edit(i,w,h,s,c,al,fo,multi=mu));A(i+1,'cc_t_'+nm,place(1,i,name='tf')+SF);i+=2
    for i_,nm,t_ in sheets(): N.append(t_);EX.append((i_,nm))
    EX+=[(960,'cc_scorch'),(966,'cc_scorch2')]
    q=struct.pack('<H',len(EX))+b''.join(struct.pack('<H',a)+nme.encode()+b'\0' for a,nme in EX);N.append(tag(56,q));return b''.join(N)
def newsounds(q):
    # the five new effects join the game's own soundFX clip as extra labelled frames, laid out like the originals
    d=b'';n=struct.unpack('<H',q[2:4])[0];assert q[-2:]==b'\0\0';x=q[4:-2]
    for i,(nm,f) in enumerate([('CC_klaxon','01'),('CC_redalert','02'),('CC_power','03'),('CC_victory','08'),('CC_medal','09')]):
        m=open('sounds/'+f+'.mp3','rb').read();assert m[0]==0xff
        fr=k=0
        while k<len(m):
            br=[0,8,16,24,32,40,48,56,64,80,96,112,128,144,160][m[k+2]>>4];assert m[k]==0xff and (m[k+2]>>2)&3==0
            k+=72*br*1000//22050+(m[k+2]>>1&1);fr+=1
        assert k==len(m)
        d+=tag(14,struct.pack('<HBI',60100+i,0x2A,fr*576)+b'\0\0'+m)
        x+=tag(43,nm.encode()+b'\0')+tag(12,b'\x06\0')+tag(15,struct.pack('<HB',60100+i,0))+tag(1,b'')*9+tag(12,b'\x81\x02\0\0\0\0')+tag(1,b'');n+=10
    return d,q[:2]+struct.pack('<H',n)+x+b'\0\0'
E2=[]
need=[4512,4888,4964,4952,4546,4544,4944,4890,4913,4877,174,4966]
fixed=[(t,fix(struct.unpack('<H',q[:2])[0],q) if t==39 and struct.unpack('<H',q[:2])[0] in {s for s,_ in list(R)+list(SWAP)}|{4944,4863}|set(STILL)|set(SHIPS) else q,raw) for t,q,raw in lst]
# replaced art must be defined before its first user, so wrap definitions go right after their last source shape
def idof(t,q): return struct.unpack('<H',q[:2])[0] if t in(2,6,7,10,11,14,20,21,22,32,33,34,35,36,37,39,46,48,75,83,84) else None
NT=newtags();parts=list(tags(NT,0))
buf=b''
early={4512:[60002,60001]}
emitted=set();body=b'';SHINE=shine()
P={struct.unpack('<H',q[:2])[0]:(t,q) for t,q in parts if t in(39,37,32)}
lastdef=max(i for i,(t,q,_) in enumerate(fixed) if idof(t,q))
for i,(t,q,raw) in enumerate(fixed):
    if t==9:raw=tag(9,b'\0\0\0')
    if t==39 and q[:2]==struct.pack('<H',164):
        d,q=newsounds(q);raw=d+tag(39,q);body+=raw;continue
    if t==39 and idof(t,q) in SHINE: body+=SHINE[idof(t,q)]
    body+=raw if t!=39 or q==lst[i][1] else tag(t,q)
    for nid in early.get(idof(t,q),()): body+=tag(*P[nid]);emitted.add(nid)
    if i==lastdef:
        for tt,qq in parts:
            if tt in(39,37,32) and struct.unpack('<H',qq[:2])[0] in emitted:continue
            body+=tag(tt,qq)
# ---- the pictures: empty borders cut away, and a second set at twice the size for the UPSCALED option ----
spec=importlib.util.spec_from_file_location('art',HERE+'/art.py');art=importlib.util.module_from_spec(spec);spec.loader.exec_module(art)
def outlines(L):
    """Light texts stand out from the ground by a dark glow. Without a graphics chip the page has Ruffle draw on a plain canvas,
    which knows no glows. There (_root.soft) each of these texts gets dark copies of itself all around. Elsewhere the clips made here stay empty."""
    I=lambda q,k=0:struct.unpack('<H',q[k:k+2])[0]
    text={I(q):q for t,q in L if t==37};num=next(i for t,q in L if t==56 for i,n in exports(q) if n=='cc_t_num');free=61100;made={};out=[]
    var=b'_root.soft\0';ask=b'\x96'+struct.pack('<H',len(var)+1)+b'\0'+var+b'\x1c\x12\x9d\2\0\5\0\x81\2\0\1\0\7\0'
    def twin(i,q,dark):
        """the same text field once more, following the variable of the clip around it"""
        k=art.rect(q,2);f,g=q[k],q[k+1];k+=2;k+=4*(g>>7|f&1);c=k;assert f&4 and not g&128
        k+=4+2*(f>>1&1)+9*(g>>5&1);e=q.index(b'\0',k);rest=q[e+1:]
        if dark: rest=re.sub(rb'color="#[0-9a-fA-F]{6}"',b'color="#000000"',rest)
        return tag(37,struct.pack('<H',i)+q[2:c]+(b'\0\0\0\xff' if dark else q[c:c+4])+q[c+4:k]+b'_parent.'+q[k:e]+b'\0'+rest)
    glows=lambda tt,x: tt==70 and x['g']&1 and x['z'][:6]==b'\1\2\0\0\0\xff' and I(x['z'],14)>=512
    # the glow can also sit on a clip that holds the text, as with the squad numbers and the clip that scripts give one
    inside={x['c'] for t,q in L if t==39 for tt,p in art.inner(q) if tt==70 for x in [art.parts(tt,p)] if glows(tt,x)}|{num}
    for t,q in L:
        if t==39:
            P=[(tt,p,art.parts(tt,p) if tt in(26,70) else None) for tt,p in art.inner(q)];used={x['d'] for *_,x in P if x};o=q[:4];pre=b'';own=I(q) in inside;new=0
            for tt,p,x in P:
                o+=tag(tt,p)
                if not(x and x['c'] in text and (own or glows(tt,x))): continue
                if sum(1 for ts,ps in art.inner(q) if ts in(26,70) and art.parts(ts,ps)['d']==x['d'] or ts in(5,28) and I(ps,2*(ts==5))==x['d'])>1: continue   # comes and goes
                below=x['d']>1 and x['d']-1 not in used;d=x['d']-1 if below else next(n for n in range(x['d']+1,999) if n not in used);used.add(d)
                if (x['c'],below) not in made:
                    i=made[x['c'],below]=free;c=text[x['c']];copies=[twin(i+1,c,1)]+([] if below else [twin(i+2,c,0)]);free+=3
                    pre+=b''.join(copies)+sprite(i,tag(12,ask)+SF+b''.join(place(n+1,i+1,(1,1),(a,b)) for n,(a,b) in enumerate(AROUND))+(b'' if below else place(99,i+2))+SF,2)
                new=1;o+=tag(26,b'\6'+struct.pack('<HH',d,made[x['c'],below])+(x['m'] or wrm((1,1),None,(0,0))))
            if new: out+=list(tags(pre,0))+[(39,o)];continue
        out.append((t,q))
    print('dark copies for',len(made),'texts');return out
AROUND=[(-1.1,-1.1),(1.1,-1.1),(-1.1,1.1),(1.1,1.1)]
L=outlines(list(tags(body,0)));art.under(L);OFF=art.trim(L)
def finesheets(Z,B):
    """the ground sheets again, from the larger tiles"""
    ident={n:i for t,q in tags(b,ho+4) if t==56 for i,n in exports(q)}
    big=lambda sym:[art.unjpeg(35 if B[i][4] else 21,Z.read(f'{i}.jpg')) for i in map(fillof,frames(ident[sym]))]
    rock,ore=big('tile'),big('bait');import cv2
    small=picture(960);return [('cc_tiles_hd',grid(rock+ore,10),88),('cc_snow_hd',grid([snow(c) for c in rock]+ore,10),88),('cc_scorch_hd',cv2.resize(small,(small.shape[1]*2,small.shape[0]*2),interpolation=cv2.INTER_CUBIC),88)]
CLONES=['unit','building','baseplate','explosion','superweapon','weapon','movie']
WRAPS=['hud','panel','mugshots','scorePopup','cursor','indicator','pulse','terrain','cc_hudart','cc_panel','cc_bg','cc_btn','cc_good','cc_evil','cc_chev']
N,EX2,HB,HZ=art.finer(L,ROOT+'/original/hd.zip',CLONES,WRAPS,20000,OFF);nid=N and max(struct.unpack('<H',q[:2])[0] for _,q in N)+1
for nm,o,q_ in finesheets(HZ,HB): t_,d_=art.jpeg(o,q_);N.append((t_,struct.pack('<H',nid)+d_));EX2.append((nid,nm));nid+=1
t_=35 if HB[966][4] else 21;N.append((t_,struct.pack('<H',nid)+HZ.read('966.jpg')));EX2.append((nid,'cc_scorch2_hd'));nid+=1
assert nid<60000
at=max(i for i,(t,q) in enumerate(L) if idof(t,q))+1
L[at:at]=N+[(56,struct.pack('<H',len(EX2))+b''.join(struct.pack('<H',i)+nm.encode()+b'\0' for i,nm in EX2))]
print('finer set:',len(N),'definitions,',round(sum(len(q) for _,q in N)/1e6,1),'MB');body=b''.join(tag(t,q) for t,q in L)
b=hdr+body
open(OUT,'wb').write(b'CWS'+bytes([8])+struct.pack('<I',len(b)+8)+zlib.compress(b,9))
miss=[k for k,v in R.items() if v and k not in seen]
print('built',len(b),'unmatched',miss)
