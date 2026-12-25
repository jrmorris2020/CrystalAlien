#!/usr/bin/env python3
"""Makes original/hd.zip: the game's pictures at twice their size, for the UPSCALED setting of both V1 games.
Runs once; the builds only read the result. Takes about an hour on two processor cores.
Usage: python3 tools/upscale.py RealESRGAN_x4plus.pth [folder for finished pictures]
Needs torch, numpy, opencv and Pillow. The weights are the official ones of Real-ESRGAN (github.com/xinntao/Real-ESRGAN, v0.1.0)."""
import sys,os,io,json,zlib,struct,zipfile,importlib.util
import numpy as np,cv2,torch,torch.nn as nn,torch.nn.functional as F
from PIL import Image
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));KEEP=sys.argv[2] if len(sys.argv)>2 else '/tmp/hd'
sp=importlib.util.spec_from_file_location('art',ROOT+'/V1/mobile/src/art.py');A=importlib.util.module_from_spec(sp);sp.loader.exec_module(A)
# what is shown, with the quality to store it at. Shadows are left out: the builds only smooth those
WHAT={**{n:78 for n in('unit','building','tile','bait','terrain','baseplate','hud','mugshots','explosion','superweapon','weapon','pulse','indicator','cursor','panel','scorePopup')},'movie':70,'kingIntro':70}
d=open(ROOT+'/original/game.swf','rb').read();b=zlib.decompress(d[8:]) if d[:3]==b'CWS' else d[8:];k=(5+4*(b[0]>>3)+7)//8+4;L=[]
while k<len(b):
    t=A.H(b,k);k+=2;n=t&63;t>>=6
    if n==63: n=struct.unpack('<I',b[k:k+4])[0];k+=4
    L.append((t,b[k:k+n]));k+=n
A.under(L);AT=A.index(L);X={n:i for t,q in L if t==56 for i,n in A.exports(q)};TABLES=next((q for t,q in L if t==8),b'')
def picture(i):
    """red, green, blue, opacity as 0..255; colours not multiplied by the opacity"""
    t,q=L[AT[i]];clean=lambda j:(lambda e:e[e.index(b'\xff\xd8'):])(j.replace(b'\xff\xd9\xff\xd8',b''))
    if t in(20,36):
        o,a,pal=A.pixels(t,q)
        if pal: p=np.zeros((256,4),np.uint8);w=4 if t==36 else 3;p[:pal[1],:w]=np.frombuffer(pal[0],np.uint8).reshape(pal[1],w);o=p[o][...,:3]
        else: o=o[...,1:]
    elif t==35:
        n=struct.unpack('<I',q[2:6])[0];o=np.array(Image.open(io.BytesIO(clean(q[6:6+n]))).convert('RGB'));a=np.frombuffer(zlib.decompress(q[6+n:]),np.uint8).reshape(o.shape[:2])
    else: o=np.array(Image.open(io.BytesIO(clean(TABLES[:-2]+q[4:] if t==6 else q[2:]))).convert('RGB'));a=np.full(o.shape[:2],255,np.uint8)
    f=np.maximum(a[...,None].astype(np.int32),1);return np.dstack([np.minimum(255,(o.astype(np.int32)*255+f//2)//f)*(a[...,None]>0),a]).astype(np.uint8)
SIZE={}   # the largest scale a picture is shown at: film pictures drawn smaller than they are need no more detail
for t,q in L:
    if t in A.VER:
        try: fills=A.shape(t,q)[1]
        except (ValueError,IndexError): continue
        for *_,i,m in fills:
            if i in AT: SIZE[i]=max(SIZE.get(i,0),np.hypot(m[0],m[2])/1310720,np.hypot(m[1],m[3])/1310720)
def seen(i,out,shadow=False,done=None):
    done=set() if done is None else done
    if i not in AT or (i,shadow) in done: return out
    done.add((i,shadow));t,q=L[AT[i]]
    if t in A.VER and not shadow:
        try: out.extend(f[3] for f in A.shape(t,q)[1] if f[3] in AT and f[3] not in out)
        except (ValueError,IndexError): pass
    if t==39:
        for tt,p in A.inner(q):
            if tt in(26,70):
                P=A.parts(tt,p)
                if P['c'] is not None: seen(P['c'],out,shadow or P['n']==b'shadow\0',done)
    return out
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
torch.set_grad_enabled(False);net=Net();w=torch.load(sys.argv[1],map_location='cpu',weights_only=True);net.load_state_dict(w.get('params_ema',w));net.eval().to(memory_format=torch.channels_last)
def larger(x,wrap):
    """0..1 colours, four times as large by the network, then halved"""
    P,T,O=16,256,16;x=np.pad(x,((P,P),(P,P),(0,0)),mode='wrap' if wrap else 'edge').astype(np.float32);h,w=x.shape[:2];o=np.zeros((h*4,w*4,3),np.float32)
    for y in range(0,h,T):
        for c in range(0,w,T):
            y0,c0=max(0,y-O),max(0,c-O);y1,c1=min(h,y+T+O),min(w,c+T+O);ye,ce=min(h,y+T),min(w,c+T)
            with torch.autocast('cpu',dtype=torch.bfloat16): r=net(torch.from_numpy(x[y0:y1,c0:c1]).permute(2,0,1)[None].contiguous(memory_format=torch.channels_last))
            o[y*4:ye*4,c*4:ce*4]=r.float()[0].permute(1,2,0).numpy()[(y-y0)*4:(ye-y0)*4,(c-c0)*4:(ce-c0)*4]
    o=np.clip(o[P*4:-P*4,P*4:-P*4],0,1);return cv2.resize(o,(o.shape[1]//2,o.shape[0]//2),interpolation=cv2.INTER_AREA)
def solid(o):
    """the colours of see-through dots taken from the nearest solid one, so that nothing dark creeps into the edges"""
    m=(o[...,3]<24).astype(np.uint8)
    if not m.any() or m.all(): return o[...,:3]
    l=cv2.distanceTransformWithLabels(m,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL)[1];y,x=np.where(m==0);n=np.zeros(l.max()+1,int);n[l[y,x]]=np.arange(len(y));n=n[l];return o[y[n],x[n],:3]
def lines(o):
    """The metal of the sidebar has a pattern of light and dark rows that the network would smear. Its strength at every point,
    so that it can be taken out before and put back in twice as large after."""
    o=o.astype(np.float32);d=o.copy();d[1:-1]-=(o[:-2]+o[2:])/2;d[0]=d[-1]=0
    sign=np.where(np.arange(len(o))%2,-1,1).astype(np.float32)[:,None,None];a=cv2.GaussianBlur(d*sign,(0,0),3)/2;a[np.abs(a)<1]=0;return a,sign
os.makedirs(KEEP,exist_ok=True);B={};Z=zipfile.ZipFile(ROOT+'/original/hd.zip','w',zipfile.ZIP_STORED)
for name,quality in WHAT.items():
    whole=name in('tile','bait','terrain')   # these join up edge to edge, so their edges stay
    for i in sorted(seen(X[name],[])):
        if i in B or SIZE.get(i,1)<.7: continue
        o=picture(i);a=o[...,3];h,w=a.shape
        if not a.any(): continue
        ys,xs=np.flatnonzero(a.any(1)),np.flatnonzero(a.any(0));r=[0,0,w,h]
        if not whole and not a.all(): x,y=max(0,int(xs[0])-2),max(0,int(ys[0])-2);r=[x,y,min(w,int(xs[-1])+3)-x,min(h,int(ys[-1])+3)-y]
        o=o[r[1]:r[1]+r[3],r[0]:r[0]+r[2]];f=f'{KEEP}/{i}.png'
        if os.path.exists(f): c=np.array(Image.open(f).convert('RGBA'))
        else:
            x=solid(o)
            if name=='hud' and w>=150: k,sign=lines(x);x=np.clip(x-k*sign,0,255);k=cv2.resize(k,(r[2]*2,r[3]*2))*np.repeat(sign,2,0)/255
            else: k=0
            c=np.clip(larger(x/255,name=='terrain')+k,0,1);al=np.ones(c.shape[:2],np.float32) if o[...,3].min()==255 else larger(np.repeat(o[...,3:]/255.,3,2),name=='terrain').mean(2)
            c=(np.dstack([c,al])*255+.5).astype(np.uint8);Image.fromarray(c,'RGBA').save(f,compress_level=2)
        c=c.astype(np.float32);soft=((a>12)&(a<243)).sum()>.25*(a>0).sum()
        # glows and hazes: their own opacity, plainly enlarged. Figures: sixteen steps of opacity are plenty and pack far better
        if soft and w*h>=10000: c[...,3]=np.clip(cv2.resize(o[...,3].astype(np.float32),(r[2]*2,r[3]*2),interpolation=cv2.INTER_CUBIC),0,255)
        elif not soft: c[...,3]=np.rint(c[...,3]/17)*17
        t,q=A.jpeg(np.dstack([c[...,:3]*c[...,3:]/255,c[...,3]]),92 if name=='hud' else quality);B[i]=r+[int(t==35)];Z.writestr(f'{i}.jpg',q)
    print(name,len(B),flush=True)
Z.writestr('box.json',json.dumps(B));Z.close();print('hd.zip',round(os.path.getsize(ROOT+'/original/hd.zip')/1e6,1),'MB')
