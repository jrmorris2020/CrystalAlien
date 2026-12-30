"""Puts the new pictures into the game's own clips, laid out exactly like the originals: units with a shadow and three poses in sixteen
headings, the alien driller with its building steps and pumping sting, and the build icons. Works on the list of tags [(type, body), ...].
new/NAME.png is a strip of equal cells; new/fine.zip has the same pictures at twice the size."""
import struct,zlib,json,zipfile,os
import numpy as np
from PIL import Image
u16=lambda *v:struct.pack('<%dH'%len(v),*v)
def cells(fn,w=None):
    a=np.array(Image.open(fn).convert('RGBA'));w=w or a.shape[0];return [a[:,k*w:k*w+w] for k in range(a.shape[1]//w)]
def lossless(i,o):
    """a picture as the file stores it: opacity first, colours multiplied by it"""
    a=o[...,3:].astype(np.uint16);c=(o[...,:3]*a+127)//255;h,w=o.shape[:2];return 36,struct.pack('<HBHH',i,5,w,h)+zlib.compress(np.dstack([a,c]).astype(np.uint8).tobytes(),9)
class Adder:
    def __init__(s,A,L,folder,first=62000):
        s.A=A;s.L=L;s.D=folder;s.n=first;s.tags=[];s.fine={};z=folder+'/fine.zip';s.Z=zipfile.ZipFile(z) if os.path.exists(z) else None;s.B=json.loads(s.Z.read('box.json')) if s.Z else {}
        s.X={n:i for t,q in L if t==56 for i,n in A.exports(q)};s.AT=A.index(L)
    def id(s): s.n+=1;return s.n-1
    def picture(s,o,key=None):
        """a bitmap; key: its name in fine.zip"""
        i=s.id();s.tags.append(lossless(i,o))
        two=f'{s.D}/{key}@2.png'
        if key in s.B: s.fine[i]=(s.Z.read(key+'.jpg'),s.B[key])
        elif key and os.path.exists(two): t,q=lossless(0,np.array(Image.open(two).convert('RGBA')));s.fine[i]=((t,q[2:]),[0,0,o.shape[1],o.shape[0],1])
        return i
    def shape(s,o,key=None):
        """a rectangle filled with the picture, one point a dot"""
        A=s.A;p=s.picture(o,key);h,w=o.shape[:2];i=s.id();n=A.need([w*20,h*20]);q=u16(i)+A.pack(A.bits(n,5)+A.bits(0,n)+A.bits(w*20,n)+A.bits(0,n)+A.bits(h*20,n))
        s.tags.append((2,A.onebox(2,q,0x43,p,(20<<16,20<<16,0,0,0,0),(0,0,w*20,h*20))));return i
    def place(s,d,c,name=None,move=False,at=(0,0)):
        M=s.A.writemat((65536,65536,0,0,at[0]*20,at[1]*20));return s.A.raw(26,bytes([2|4|(1 if move else 0)|(32 if name else 0)])+u16(d,c)+M+(name.encode()+b'\0' if name else b''))
    def clip(s,body,n): i=s.id();s.tags.append((39,u16(i,n)+body+s.A.raw(0,b'')));return i
    def reel(s,ids):
        """one shape a frame; the same one again stays"""
        A=s.A;o=b'';was=None
        for i in ids:
            if i!=was: o+=s.place(1,i,move=was is not None)
            was=i;o+=A.raw(1,b'')
        return o
    def poses(s,banks):
        A=s.A;o=b''
        for k,(nm,b) in enumerate(zip(('straight','left','right'),banks)): o+=(A.raw(28,u16(1)) if k else b'')+A.raw(43,nm.encode()+b'\0')+s.place(1,b,'bank')+A.raw(1,b'')
        return s.clip(o,3)
    def entry(s,symbol,label,shadow,body,part):
        """another labelled frame at the end of the clip that holds all units or all buildings"""
        A=s.A;n=s.AT[s.X[symbol]];t,q=s.L[n];T=list(A.inner(q));P=[A.parts(tt,p) for tt,p in T if tt in(26,70)]
        sh=[p for p in P if p['n']==b'shadow\0'][-1];un=[p for p in P if p['n']==part.encode()+b'\0'][-1]
        add=A.raw(28,u16(1))+A.raw(28,u16(3))+A.raw(43,label.encode()+b'\0')+A.join({**sh,'c':shadow})+A.join({**un,'c':body})+A.raw(1,b'')
        end=A.raw(0,b'');assert q.endswith(end);s.L[n]=(39,q[:2]+u16(A.H(q,2)+1)+q[4:-len(end)]+add+end)
    def unit(s,label,name,poses,cell=None):
        D=s.D;sh=s.clip(s.reel([s.shape(o) for o in cells(f'{D}/{name}_shadow.png')]),16);B=[]
        for p in poses: B.append(s.clip(s.reel([s.shape(o,f'{name}{p}_{k}') for k,o in enumerate(cells(f'{D}/{name}{p}.png'))]),16))
        s.entry('unit',label,sh,s.poses((B*3)[:3]),'unit')
    def icon(s,label):
        A=s.A;nm='mug_'+label;i=s.shape(cells(f'{s.D}/{nm}.png',50)[0],nm);opt=[A.parts(tt,p)['c'] for tt,p in A.inner(s.L[s.AT[s.X['mugshots']]][1]) if tt in(26,70) and A.parts(tt,p)['n']==b'option\0'][0]
        n=s.AT[opt];t,q=s.L[n];end=A.raw(0,b'');assert q.endswith(end);s.L[n]=(39,q[:2]+u16(A.H(q,2)+1)+q[4:-len(end)]+A.raw(43,label.encode()+b'\0')+s.place(1,i,move=True)+A.raw(1,b'')+end)
    def driller(s):
        """frame for frame like the human one: burnt out, two building steps, then the loop with the sting going down and up"""
        A=s.A;c=[s.shape(o,f'leech_{k}') for k,o in enumerate(cells(f'{s.D}/leech.png'))];h=[s.shape(o) for o in cells(f'{s.D}/leech_shadow.png')]
        f=[0]+[1]*4+[2]*4+[3]*12+[4]*4+[5]*9+[4]*3+[3]*7;assert len(f)==44;o=b'';was=None
        for k,x in enumerate(f):
            if k==13: o+=A.raw(43,b'loopstart\0')
            if x!=was: o+=s.place(1,c[x],move=was is not None)
            was=x
            if k==43: o+=A.raw(12,bytes.fromhex('8c0a006c6f6f7073746172740006'+'00'))
            o+=A.raw(1,b'')
        b=s.clip(o,44);g=[0]+[1]*4+[2]*4+[3]*6;o=b'';was=None
        for k,x in enumerate(g):
            if x!=was: o+=s.place(1,h[x],move=was is not None)
            was=x
            if k==14: o+=A.raw(12,b'\x07\0')
            o+=A.raw(1,b'')
        s.entry('building','BL_evil',s.clip(o,15),b,'building')
    def png(s,n): return np.array(Image.open(f'{s.D}/{n}.png').convert('RGBA'))
    def controls(s,pc):
        """the side panel's new top, for each side, and the buttons and sliders that the scripts attach. The desktop keeps the
        original's top; there the new one lies above the screen, so that both games hold the same pictures (web.py)"""
        A=s.A;good,evil=(s.shape(s.png('hud_top_'+k),'hud_top_'+k) for k in('good','evil'));n=s.AT[s.X['hud']];t,q=s.L[n];o=q[:4];fr=1
        for tt,p in A.inner(q):
            if tt==1:
                if fr==1: o+=s.place(27,good,at=(0,-900 if pc else 0))
                fr+=1
            if tt in(26,70):
                P=A.parts(tt,p)
                if P['d']==27: o+=A.raw(28,u16(27));P['c']=s.clip(s.place(1,P['c'])+s.place(2,evil,at=(0,-900 if pc else 0))+A.raw(1,b''),1);o+=A.join(P);continue
            o+=A.raw(tt,p)
        assert fr==3;s.L[n]=(39,o);names=['pause_good','pause_evil','clear_good','clear_evil','lit','groove','fill','knob','bin_good','bin_evil','key','army_good','army_evil','pad']+[k+t for k in('prev','wand','swap','next') for t in('_good','_evil')]
        ids=[s.clip(s.place(1,s.shape(s.png('hud_'+k),'hud_'+k))+A.raw(1,b''),1) for k in names];names+=['trap','trap_shut'];ids+=[s.clip(s.place(1,s.shape(s.png('hud_'+k),'hud_'+k),at=c)+A.raw(1,b''),1) for k,c in(('trap',(-36,-20)),('trap_shut',(-42,-26)))];s.names=['cc_'+k for k in names];s.tags.append((56,u16(len(ids))+b''.join(u16(i)+k.encode()+b'\0' for i,k in zip(ids,s.names))))
    def finish(s):
        """the new definitions go in front of the first clip that uses them"""
        first=min(s.AT[s.X[k]] for k in('unit','building','mugshots','hud'));A=s.A;opt=[A.parts(tt,p)['c'] for tt,p in A.inner(s.L[s.AT[s.X['mugshots']]][1]) if tt in(26,70) and A.parts(tt,p)['n']==b'option\0'][0];first=min(first,s.AT[opt])
        s.L[first:first]=s.tags;assert s.n<65000;print('new pictures:',sum(t==36 for t,_ in s.tags),'larger ones',len(s.fine));return s.fine
def add(A,L,folder,pc=False):
    a=Adder(A,L,folder)
    a.unit('US_good','scout',('_straight','_left','_right'));a.unit('US_evil','skitter',('_straight','_left','_right'));a.unit('UR_evil','ravager',('',))
    a.driller()
    for l in('US_good','US_evil','UR_evil','BL_evil'): a.icon(l)
    a.controls(pc);return a.finish(),a.names
