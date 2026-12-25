"""Reads a finished mix the way an engineer would: loudness by section and part, tone balance, width, headroom, and how clearly the lead sits on top."""
import sys;from band import *
def K(x):
    y=x.astype(np.float64)
    for f in MT._filters.values(): y=ss.lfilter(f.b,f.a,y,axis=0)
    return y
def lv(y): return -.691+10*np.log10((y**2).sum(1).mean()+1e-12)
def table(S,stems,mixw,bars=8):
    n=S.bars//bars;ed=[int(S.t(b*bars*S.bb)*SR) for b in range(n+1)];Y=K(mixw);print('section   ',' '.join(f'{b*bars:5d}' for b in range(n)));print('MIX       ',' '.join(f'{lv(Y[ed[i]:ed[i+1]]):5.1f}' for i in range(n)))
    for k,x in stems.items():
        y=K(x.astype(np.float32));print(f'{k[:14]:14s}',' '.join((lambda v:f'{v:5.0f}' if v>-50 else '    .')(lv(y[ed[i]:ed[i+1]])) for i in range(n)))
def tone(S,x,bars=8):
    B=[(25,60),(60,120),(120,250),(250,500),(500,1000),(1000,2000),(2000,4000),(4000,8000),(8000,16000)];n=S.bars//bars;print('band dB   ',' '.join(f'{a:>5d}' for a,_ in B),'  width  crest')
    for i in range(n+1):
        a,b=(int(S.t(i*bars*S.bb)*SR),int(S.t((i+1)*bars*S.bb)*SR)) if i<n else (0,len(x));y=x[a:b];M=y.mean(1);s=np.zeros(8193);w=np.hanning(16384)
        for j in range(0,len(M)-16384,16384): s+=np.abs(np.fft.rfft(M[j:j+16384]*w))**2
        f=np.fft.rfftfreq(16384,1/SR);e=np.array([s[(f>=p)&(f<q)].sum() for p,q in B]);d=10*np.log10(e/e.sum()+1e-9);sd=y[:,0]-y[:,1];print(f'{("%3d-%3d"%(i*bars,i*bars+bars)) if i<n else "all":10s}',' '.join(f'{v:5.1f}' for v in d),f'{np.sqrt((sd**2).mean()/((y[:,0]+y[:,1])**2).mean()):6.2f}',f'{20*np.log10(np.abs(y).max()/np.sqrt((y**2).mean())):6.1f}')
if __name__=='__main__':
    import importlib;sg=importlib.import_module(sys.argv[1]);st=np.load(sys.argv[2],allow_pickle=True).item();x,_=sf.read(sys.argv[3]);table(sg.S,st,x);tone(sg.S,x)
