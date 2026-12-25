"""Writes SoundFont 2 files. Samples are 16-bit mono; a stereo sound is two linked samples panned left and right."""
import struct,numpy as np
GEN=dict(startloop=2,endloop=3,cutoff=8,q=9,pan=17,delay=33,attack=34,hold=35,decay=36,sustain=37,release=38,inst=41,keyrange=43,velrange=44,atten=48,coarse=51,fine=52,sample=53,modes=54,scale=56,excl=57,root=58,rev=16,cho=15)
tc=lambda s: int(np.clip(round(1200*np.log2(max(s,.001))),-12000,8000))
class Font:
    def __init__(s,name): s.name=name;s.samples=[];s.insts=[];s.presets=[]
    def sample(s,name,x,rate,root=60,cents=0,loop=None):
        """x: floats -1..1, one or two columns; gives the numbers of its samples"""
        x=np.asarray(x,np.float64);x=x[:,None] if x.ndim==1 else x;n=len(s.samples);k=x.shape[1]
        for c in range(k): s.samples.append(dict(name=(name[:17]+('_L' if c==0 else '_R') if k==2 else name[:19]),x=np.clip(np.round(x[:,c]*32767),-32768,32767).astype('<i2'),rate=int(rate),root=int(root),cents=int(np.clip(round(cents),-99,99)),loop=loop,type=(1 if k==1 else 4 if c==0 else 2),link=(0 if k==1 else n+1-c)))
        return list(range(n,n+k))
    def inst(s,name,zones):
        """zone: dict(s=[sample numbers], key=(lo,hi), vel=(lo,hi), root, gain in dB, pan -1..1, a,h,d,s_,r seconds, excl, tune cents, cutoff Hz)"""
        s.insts.append((name[:19],zones));return len(s.insts)-1
    def preset(s,name,bank,prog,layers): s.presets.append((name[:19],bank,prog,layers))   # layers: [(inst, {gain,key,vel,pan,tune})]
    def write(s,path):
        ck=lambda i,d: i+struct.pack('<I',len(d))+d+(b'\0' if len(d)&1 else b'');st=lambda t: (t.encode('ascii','replace')+b'\0'*2)[:-(len(t)%2) or None] if 0 else (t.encode('ascii','replace')+b'\0'+(b'' if len(t)%2 else b'\0'))
        info=b'INFO'+ck(b'ifil',struct.pack('<HH',2,1))+ck(b'isng',st('EMU8000'))+ck(b'INAM',st(s.name))+ck(b'IENG',st('Claude'))+ck(b'ICMT',st('Instruments for CrystAlien Conflict V2. Recorded instruments: VSCO 2 CE, VCSL, Karoryfer, Virtuosity Drums (all CC0). MARS presets: sampled from the game itself.'))
        smpl=bytearray();shdr=b''
        for m in s.samples:
            a=len(smpl)//2;smpl+=m['x'].tobytes()+b'\0'*92;e=a+len(m['x']);l=m['loop'] or (8,len(m['x'])-8)
            shdr+=struct.pack('<20sIIIIIBbHH',m['name'].encode('ascii','replace')[:20],a,e,a+l[0],a+l[1],m['rate'],m['root'],m['cents'],m['link'],m['type'])
        shdr+=struct.pack('<20sIIIIIBbHH',b'EOS',0,0,0,0,0,0,0,0,0)
        def gens(z,last,smp=None):
            g=[]
            if 'key' in z: g.append((43,z['key'][0]|z['key'][1]<<8))
            if 'vel' in z: g.append((44,z['vel'][0]|z['vel'][1]<<8))
            if smp is not None:
                g.append((58,z.get('root',s.samples[smp]['root'])))
                for k,n in(('a',34),('h',35),('d',36),('r',38)):
                    if k in z: g.append((n,tc(z[k])))
                if 's_' in z: g.append((37,int(np.clip(z['s_']*10,0,1440))))
                if s.samples[smp]['loop'] and z.get('loop',1): g.append((54,z.get('loop',1)))
                if 'excl' in z: g.append((57,z['excl']))
                if 'cutoff' in z: g.append((8,int(np.clip(1200*np.log2(z['cutoff']/8.176),1500,13500))))
                if z.get('fixed'): g.append((56,0))
            if 'tune' in z: c=int(round(z['tune']));g+= [(51,int(c/100)),(52,c-int(c/100)*100)]
            if z.get('gain'): g.append((48,int(np.clip(-z['gain']*10/ .4 if 0 else -z['gain']*10,-1440 if smp is None else 0,1440))))
            p=z.get('pan',0)
            if smp is not None and s.samples[smp]['type']!=1: p=(-1 if s.samples[smp]['type']==4 else 1)*z.get('width',1)+0*p
            if p: g.append((17,int(np.clip(p*500,-500,500))))
            g.append(last);return g
        pk=lambda G: b''.join(struct.pack('<Hh' if v<0 else '<HH',k,v) for k,v in G)
        inst=b'';ibag=b'';igen=b'';nb=ng=0
        for name,Z in s.insts:
            inst+=struct.pack('<20sH',name.encode(),nb)
            for z in Z:
                for smp in z['s']: G=gens(z,(53,smp),smp);ibag+=struct.pack('<HH',ng,0);igen+=pk(G);ng+=len(G);nb+=1
        inst+=struct.pack('<20sH',b'EOI',nb);ibag+=struct.pack('<HH',ng,0);igen+=struct.pack('<HH',0,0)
        phdr=b'';pbag=b'';pgen=b'';nb=ng=0
        for name,bank,prog,LY in sorted(s.presets,key=lambda p:(p[1],p[2])):
            phdr+=struct.pack('<20sHHHIII',name.encode(),prog,bank,nb,0,0,0)
            for i,z in LY: G=gens(z,(41,i));pbag+=struct.pack('<HH',ng,0);pgen+=pk(G);ng+=len(G);nb+=1
        phdr+=struct.pack('<20sHHHIII',b'EOP',0,0,nb,0,0,0);pbag+=struct.pack('<HH',ng,0);pgen+=struct.pack('<HH',0,0);mod=b'\0'*10
        pdta=b'pdta'+ck(b'phdr',phdr)+ck(b'pbag',pbag)+ck(b'pmod',mod)+ck(b'pgen',pgen)+ck(b'inst',inst)+ck(b'ibag',ibag)+ck(b'imod',mod)+ck(b'igen',igen)+ck(b'shdr',shdr)
        d=b'sfbk'+ck(b'LIST',info)+ck(b'LIST',b'sdta'+ck(b'smpl',bytes(smpl)))+ck(b'LIST',pdta);open(path,'wb').write(ck(b'RIFF',d));return len(d)
