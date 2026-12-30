#!/usr/bin/env python3
"""Packs V2/mobile/CrystAlien.swf for the browser player in V2/mobile/play, or with --pc the desktop's pc.swf for V2/pc. Run it
after build.py. A game file and a folder of one's own may follow: web.py [--pc] [game.swf] [folder].
The game itself stays as it is; pictures move into sheets that Safari decodes by itself, sounds stay MP3.
  game.bin  everything but the other two sets of pictures, which load when they are switched on:
  fine.bin  the upscaled ones                         retro.bin the 16-bit ones, made here by retro.py
Layout: 'CAC1', length of the directory, directory (JSON), then the parts it points at."""
import zlib,struct,sys,os,io,json,collections
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__));ARG=[a for a in sys.argv[1:] if a!='--pc'];DESK='--pc' in sys.argv
SWF=ARG[0] if ARG else HERE+('/pc.swf' if DESK else '/../CrystAlien.swf');OUT=ARG[1] if len(ARG)>1 else HERE+('/../../pc' if DESK else '/../play')
d=open(SWF,'rb').read();b=zlib.decompress(d[8:]) if d[:3]==b'CWS' else d[8:]
u16=lambda p:struct.unpack_from('<H',b,p)[0];u32=lambda p:struct.unpack_from('<I',b,p)[0]
START=(5+4*(b[0]>>3)+7)//8+4
def tags(p,e):
    while p<e:
        h=u16(p);q=p;p+=2;c=h>>6;l=h&63
        if l==63: l=u32(p);p+=4
        yield c,p,l,q;p+=l
        if c==0: break
defs={};exp={};PIC={6,20,21,35,36};SHAPE={2,22,32,83};jt=b'';snd={}
for c,p,l,q in tags(START,len(b)):
    if c in PIC|SHAPE|{39,46,84,34,37,11,33,48,75,14}: defs[u16(p)]=(c,p,l)
    if c==8: jt=b[p:p+l]
    if c==56:
        n=u16(p);r=p+2
        for _ in range(n): z=b.index(b'\0',r+2);exp[b[r+2:z].decode()]=u16(r);r=z+1
# ---- which picture belongs to what ----
class Bits:
    def __init__(s,p): s.p=p*8
    def u(s,n):
        if not n: return 0
        a=s.p>>3;e=(s.p+n+7)>>3;v=int.from_bytes(b[a:e],'big')>>(e*8-s.p-n)&((1<<n)-1);s.p+=n;return v
    def s(s,n): v=s.u(n);return v-(1<<n) if n and v>>(n-1) else v
    def al(s): s.p=(s.p+7)&~7
    def b8(s): s.al();s.p+=8;return b[(s.p>>3)-1]
    def b16(s): return s.b8()|s.b8()<<8
    def rect(s): s.al();n=s.u(5);r=[s.s(n) for _ in range(4)];s.al();return r
    def mat(s):
        s.al()
        for _ in range(2):
            if s.u(1): n=s.u(5);s.u(n);s.u(n)
        n=s.u(5);s.u(n);s.u(n);s.al()
def fills(i):
    """the pictures a shape is filled with; some shapes bring in more of them half way"""
    c,p,l=defs[i];r=Bits(p+2);r.rect();v={2:1,22:2,32:3,83:4}[c];o=[]
    if v==4: r.rect();r.b8()
    def fill():
        t=r.b8()
        if t==0: r.p+=32 if v>2 else 24
        elif t in(0x10,0x12,0x13): r.mat();k=r.b8()&15;r.p+=k*(40 if v>2 else 32)+(16 if t==0x13 else 0)
        else: o.append(r.b16());r.mat()
    def styles():
        n=r.b8()
        if n==255 and v>1: n=r.b16()
        for _ in range(n): fill()
        n=r.b8()
        if n==255: n=r.b16()
        for _ in range(n):
            r.p+=16
            if v<4: r.p+=32 if v>2 else 24;continue
            f=r.b16();r.p+=16 if f>>4&3==2 else 0
            if f&8: fill()
            else: r.p+=32
        r.al();return r.u(4),r.u(4)
    nf,nl=styles()
    while True:
        if r.u(1): # an edge: straight or curved
            if r.u(1): n=r.u(4)+2;both=r.u(1);r.p+=2*n if both else 1+n
            else: n=r.u(4)+2;r.p+=4*n
            continue
        f=r.u(5)
        if not f: break
        if f&1: n=r.u(5);r.p+=2*n
        r.p+=nf*((f>>1&1)+(f>>2&1))+nl*(f>>3&1)
        if f&16: nf,nl=styles()
    return [x for x in o if x!=65535]
def kids(i):
    """(child, frame) of a sprite or button"""
    c,p,l=defs[i];o=[]
    if c==39:
        f=1
        for c2,q,l2,_ in tags(p+4,p+l):
            if c2==1: f+=1
            elif c2==26 and b[q]&2: o.append((u16(q+3),f))
            elif c2==70 and b[q]&2: o.append((u16(q+4),f))
            elif c2==4: o.append((u16(q),f))
    elif c==34:
        r=p+5
        while b[r]:
            fl=b[r];o.append((u16(r+1),1));x=Bits(r+5);x.mat()
            if x.u(1): h=1
            else: h=0
            m=x.u(1);k=x.u(4);x.u(k*4*(h+m));x.al();r=x.p>>3
            if fl&16: # filters on a button state: none of them carries a picture, but their length is needed
                raise SystemExit('button with filters')
    return o
wrap={i for i,(c,p,l) in defs.items() if c==39 and any(c2==12 and b'ccW' in b[q:q+l2] for c2,q,l2,_ in tags(p+4,p+l))}
owner={};seen=set()
def walk(i,key,fine,deep):
    if (i,fine) in seen or i not in defs: return
    seen.add((i,fine));c=defs[i][0]
    if c in PIC: owner.setdefault(i,(fine,key));return
    if c in SHAPE:
        for x in fills(i): walk(x,key,fine,deep)
    if c in(39,34):
        for x,f in kids(i): walk(x,key if deep>1 else (key,x),fine or i in wrap and f>1,deep+1)
for fine in(False,True):
    for n,i in sorted(exp.items(),key=lambda t:t[1]):
        if n.endswith('_hd')==fine: walk(i,n,fine,0)
for i,(c,p,l) in defs.items():
    assert c not in PIC or i in owner,f'nothing seems to use picture {i}'
# ---- decoding ----
def jpeg(x):
    x=x.replace(b'\xff\xd9\xff\xd8',b'',1) if x.startswith(b'\xff\xd9\xff\xd8') else x
    if x[:2]==b'\xff\xd8' and b'\xff\xd9\xff\xd8' in x[:4096]: x=x.replace(b'\xff\xd9\xff\xd8',b'',1)
    return np.array(Image.open(io.BytesIO(x)).convert('RGB'))
def straight(rgb,a):
    f=np.where(a>0,255.0/np.maximum(a,1),0)[...,None];return np.dstack([np.rint(np.clip(rgb*f,0,255)).astype(np.uint8),a])
def picture(i):
    c,p,l=defs[i]
    if c==6: x=jpeg(jt[:-2]+b[p+4:p+l] if jt.endswith(b'\xff\xd9') else jt+b[p+2:p+l]);return np.dstack([x,np.full(x.shape[:2],255,np.uint8)])
    if c==21: x=jpeg(b[p+2:p+l]);return np.dstack([x,np.full(x.shape[:2],255,np.uint8)])
    if c==35:
        n=u32(p+2);x=jpeg(b[p+6:p+6+n]);a=np.frombuffer(zlib.decompress(b[p+6+n:p+l]),np.uint8).reshape(x.shape[:2]);return straight(np.minimum(x,a[...,None]).astype(np.float32),a)
    t,w,h=b[p+2],u16(p+3),u16(p+5);al=c==36
    if t==3:
        n=b[p+7]+1;z=np.frombuffer(zlib.decompress(b[p+8:p+l]),np.uint8);k=4 if al else 3;pal=z[:n*k].reshape(n,k);r=(w+3)&~3;ix=z[n*k:n*k+r*h].reshape(h,r)[:,:w];q=pal[np.minimum(ix,n-1)]
        return straight(q[...,:3].astype(np.float32),q[...,3]) if al else np.dstack([q,np.full((h,w),255,np.uint8)])
    z=np.frombuffer(zlib.decompress(b[p+7:p+l]),np.uint8).reshape(h,w,4)
    return straight(z[...,1:].astype(np.float32),z[...,0]) if al else np.dstack([z[...,1:],np.full((h,w),255,np.uint8)])
# ---- sheets ----
def pack(ids,W=1024,H=1024):
    """shelves, one group after the other, so that what is drawn together lies together"""
    sheets=[];pos={};cur=None
    def new(w,h): nonlocal cur;cur=dict(w=w,h=h,x=0,y=0,row=0,items=[]);sheets.append(cur)
    for i,a in ids:
        h,w=a.shape[:2];w2,h2=w+2,h+2
        if w2>W or h2>H: new(w2,h2);cur['items'].append((i,a,1,1));pos[i]=(len(sheets)-1,1,1,w,h);cur=None;continue
        if cur is None: new(W,H)
        if cur['x']+w2>W: cur['x']=0;cur['y']+=cur['row'];cur['row']=0
        if cur['y']+h2>H: new(W,H)
        x,y=cur['x']+1,cur['y']+1;cur['items'].append((i,a,x,y));pos[i]=(len(sheets)-1,x,y,w,h);cur['x']+=w2;cur['row']=max(cur['row'],h2)
    out=[]
    for s in sheets:
        h=max(y+a.shape[0]+1 for _,a,_,y in s['items']);w=max(x+a.shape[1]+1 for _,a,x,_ in s['items']);o=np.zeros((h,w,4),np.uint8)
        for i,a,x,y in s['items']:
            ah,aw=a.shape[:2];o[y:y+ah,x:x+aw]=a
            if a[...,3].min()==255: # a full picture gets its edge repeated, so that nothing shines through a seam
                o[y-1,x:x+aw]=a[0];o[y+ah,x:x+aw]=a[-1];o[y-1:y+ah+1,x-1]=o[y-1:y+ah+1,x];o[y-1:y+ah+1,x+aw]=o[y-1:y+ah+1,x+aw-1]
        out.append(o)
    return out,pos
POOL=ThreadPoolExecutor(os.cpu_count())   # the sheets are packed side by side: the encoder does not hold Python up
def webp(o,lossy):
    f=io.BytesIO();im=Image.fromarray(o if o[...,3].min()<255 else o[...,:3])
    im.save(f,'WEBP',**(dict(quality=88,alpha_quality=100,method=5) if lossy else dict(lossless=True,quality=70,method=4)));return f.getvalue()
used=collections.OrderedDict(((False,[]),(True,[])))
for i,(fine,key) in owner.items(): used[fine].append((key,i))
def blob(js,parts):
    h=json.dumps(js,separators=(',',':')).encode();h+=b' '*(-len(h)%4);return b'CAC1'+struct.pack('<I',len(h))+h+b''.join(parts)
sizes={};extra={}
# ---- the 16-bit set: one palette for everything that belongs to one unit, building, film scene or key ----
sys.path.insert(0,HERE);sys.dont_write_bytecode=True;import retro
groups=collections.OrderedDict()
for i,(fine,key) in owner.items():
    if fine: continue
    k=key if isinstance(key,tuple) else (key,0)
    if isinstance(k[0],tuple): k=k[0] if k[0][0] in('unit','building','cursor') else k[0]+k[1:]
    groups.setdefault(k,[]).append(i)
part=[t for k,g in groups.items() for t in retro.retro({i:picture(i) for i in g},k[0]).items()];sheets,q=pack(part);parts=[];at=0;sh=[]
for o,z in zip(sheets,POOL.map(lambda o:webp(o,False),sheets)): sh.append([at,len(z),o.shape[1],o.shape[0]]);parts.append(z);at+=len(z)
full={i:picture(i).shape[:2] for i,_ in part};old={'sheets':sh,'pics':{str(i):v[:3]+((1,) if (v[4],v[3])==full[i] else ()) for i,v in q.items()}}
r=blob(old,parts);open(f'{OUT}/retro.bin','wb').write(r);sizes['retro']=len(r);print('retro pictures',len(part),'sheets',len(sh),'%.1f MB'%(len(r)/1e6))
# the upscaled set first: the game's own directory also lists what is in it
def rules():
    """a name for everything that can decide a match, the same for phone and desktop. Two players meet online only when theirs agree"""
    import glob,hashlib
    f=glob.glob(HERE+'/*.as')+glob.glob(HERE+'/pc/*.as')+glob.glob(HERE+'/../play/*.js')+[HERE+'/'+n for n in('edits.py','build.py','target.py','map4.py','map5.py')]
    return hashlib.sha256(b''.join(open(x,'rb').read() for x in sorted(f) if os.path.exists(x) and os.path.basename(x) not in('main.js','sw.js'))).hexdigest()[:8]
for fine,name in((True,'fine'),(False,'game')):
    groups=collections.OrderedDict()
    for k,i in used[fine]: groups.setdefault(k,[]).append(i)
    parts=[];at=0;sh=[];pos={};ids=[]
    # photos and paintings were JPEG before and stay lossy, drawn sprites stay exact
    for lossy in(False,True):
        part=[(i,picture(i)) for g in groups.values() for i in g if (defs[i][0] in(6,21,35))==lossy];sheets,q=pack(part);ids+=part
        full={i for i,a in part if a[...,3].min()==255}
        for i,v in q.items(): pos[i]=(v[0]+len(sh),)+v[1:]+((1,) if i in full else ()) # 1: nothing see-through in it
        for o,z in zip(sheets,POOL.map(lambda o:webp(o,lossy),sheets)): sh.append([at,len(z),o.shape[1],o.shape[0]]);parts.append(z);at+=len(z)
        print(name,'lossy' if lossy else 'exact',len(part),'%.1f million dots'%(sum(a.shape[0]*a.shape[1] for _,a in part)/1e6),'%.1f MB'%(sum(x[1] for x in sh[-len(sheets):])/1e6 if sheets else 0))
    js={'sheets':sh,'pics':{str(i):v for i,v in pos.items()}};dots=sum(a.shape[0]*a.shape[1] for _,a in ids)
    if not fine:
        # the file without its pictures and sounds; the sounds become parts of their own
        keep=[];s={}
        for c,p,l,q in tags(START,len(b)):
            if c in PIC or c in(8,24,69,17): continue # 253 stays: the scrambled scripts jump into it
            if c==14:
                f=b[p+2];n=u32(p+3);z=b[p+9:p+l];assert f>>4==2,'only MP3';s[str(u16(p))]=[at,len(z),[5512,11025,22050,44100][f>>2&3],n,struct.unpack_from('<h',b,p+7)[0]];parts.append(z);at+=len(z);continue
            keep.append(b[q:p+l])
        raw=b''.join(keep);z=zlib.compress(raw,9)[2:-4];js.update(tags=[at,len(z),len(raw)],snd=s,exp=exp,rate=u16(START-4)/256,size=[v//20 for v in Bits(0).rect()[1::2]],fine=extra,retro=old);parts.append(z);at+=len(z)
    else: extra=js
    if not fine: js['rules']=rules()
    r=blob(js,parts);open(f'{OUT}/{name}.bin','wb').write(r);sizes[name]=len(r);print(name,'pictures',len(ids),'%.1f million dots'%(dots/1e6),'sheets',len(sh),'%.1f MB'%(len(r)/1e6))
# the page shows how far loading is, and browsers fetch everything anew when a number changes: the phone's in sw.js, the desktop's
# behind each file's name in its page
import re,hashlib
PLAY=HERE+'/../play';DESKTOP=HERE+'/../../pc';same=lambda a,b:os.path.realpath(a)==os.path.realpath(b)
def mark(f): return hashlib.sha256(open(f,'rb').read()).hexdigest()[:10]
if same(OUT,PLAY):
    m=open(PLAY+'/main.js').read();m=re.sub(r"/\*GAME\*/\d+",f"/*GAME*/{sizes['game']}",m);m=re.sub(r"/\*FINE\*/\d+",f"/*FINE*/{sizes['fine']}",m);m=re.sub(r"/\*RETRO\*/\d+",f"/*RETRO*/{sizes['retro']}",m);open(PLAY+'/main.js','w').write(m)
    h=hashlib.sha256()
    for f in('index.html','player.js','script.js','stage.js','net.js','link.js','main.js','game.bin','fine.bin','retro.bin'): h.update(open(f'{PLAY}/{f}','rb').read())
    w=open(PLAY+'/sw.js').read();w=re.sub(r"const V='mobile-\w+'",f"const V='mobile-{h.hexdigest()[:10]}'",w);open(PLAY+'/sw.js','w').write(w)
if same(OUT,PLAY) or same(OUT,DESKTOP):
    # both games show the same pictures: where the files are alike, the desktop's page takes the phone's
    page=open(DESKTOP+'/index.html').read();files=json.loads(re.search(r'/\*FILES\*/(.*?)/\*END\*/',page)[1])
    for f in('game','fine','retro'):
        o,t=f'{DESKTOP}/{f}.bin',f'{PLAY}/{f}.bin';twin=f!='game' and os.path.exists(t)
        if same(OUT,DESKTOP):
            if twin and mark(o)==mark(t): os.remove(o)
            u=o if os.path.exists(o) else t;files[f]=[('' if u==o else '../mobile/play/')+f'{f}.bin?v={mark(u)}',os.path.getsize(u)]
        elif files[f][0].startswith('../') and not files[f][0].endswith(mark(t)): print(f'the desktop used the {f}.bin that was here before: build it again (build.py --pc, web.py --pc)')
    if same(OUT,DESKTOP):
        page=re.sub(r'/\*FILES\*/.*?/\*END\*/',lambda m:'/*FILES*/'+json.dumps(files)+'/*END*/',page)
        for f in('../mobile/play/player.js','../mobile/play/script.js','../mobile/play/stage.js','main.js'): page=re.sub(re.escape(f'src="{f}')+r'(\?v=\w+)?"',f'src="{f}?v={mark(DESKTOP+"/"+f)}"',page)
        open(DESKTOP+'/index.html','w').write(page)
