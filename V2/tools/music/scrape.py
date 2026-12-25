"""Cuts the game's own five loops into single hits, drones and pads."""
import librosa,numpy as np,soundfile as sf,warnings,os,json;warnings.filterwarnings('ignore')
from sklearn.cluster import KMeans
SR=44100;os.makedirs('cut',exist_ok=True);S=lambda i,s: librosa.load(f'sep/htdemucs_6s/s{i}/{s}.wav',sr=SR)[0];C=[]
for i in(5,6,7,8,9):
    y=S(i,'drums');e=librosa.onset.onset_strength(y=y,sr=SR,hop_length=256);on=librosa.onset.onset_detect(onset_envelope=e,sr=SR,hop_length=256,backtrack=True,units='samples',delta=.12)
    for a,b in zip(on,list(on[1:])+[len(y)]):
        g=(b-a)/SR
        if g<.16: continue
        x=y[a:min(b,a+int(1.6*SR))];pre=y[max(0,a-2205):a];p=float(np.sqrt((x[:int(.12*SR)]**2).mean()));q=float(np.sqrt((pre**2).mean())) if len(pre) else 0
        if p<.06: continue
        sp=np.abs(np.fft.rfft(x[:8192]*np.hanning(min(8192,len(x)))[:len(x[:8192])],8192));f=np.fft.rfftfreq(8192,1/SR);C.append(dict(i=i,a=int(a),b=int(a+len(x)),gap=g,p=p,clean=p/(q+1e-3),cen=float((sp*f).sum()/sp.sum()),low=float(sp[f<150].sum()/sp.sum()),x=x))
print(len(C),'hits');M=np.array([librosa.feature.mfcc(y=c['x'][:int(.2*SR)],sr=SR,n_mfcc=13).mean(1) for c in C]);k=KMeans(12,n_init=5,random_state=1).fit(M).labels_;n=0
for j in range(12):
    L=sorted([c for c,q in zip(C,k) if q==j],key=lambda c:-(c['clean']**.7)*c['p']*min(c['gap'],1)**.6)[:2]
    for c in L: sf.write(f'cut/hit{n:02d}.wav',c['x'],SR);print(f"hit{n:02d} loop{c['i']-4} at {c['a']/SR:.2f}s len {len(c['x'])/SR:.2f} peak {np.abs(c['x']).max():.2f} clean {c['clean']:.1f} centroid {c['cen']:.0f} low {c['low']:.2f}");n+=1
# held notes: stretches where the same few partials stand still
for i in(5,6,7,8,9):
    for s in('bass','other'):
        y=S(i,s) if s=='bass' else sum(S(i,t) for t in('other','guitar','piano','vocals'));Q=np.abs(librosa.cqt(y,sr=SR,hop_length=2048,fmin=27.5,n_bins=84));Q/=Q.max(0,keepdims=True)+1e-9;d=(Q[:,1:]*Q[:,:-1]).sum(0)/np.sqrt((Q[:,1:]**2).sum(0)*(Q[:,:-1]**2).sum(0)+1e-9);L=np.sqrt(librosa.feature.rms(y=y,hop_length=2048)[0][1:1+len(d)]);w=int(3*SR/2048);sc=[d[k:k+w].mean()*(.5+.5*L[k:k+w].min()/(L.max()+1e-9)) for k in range(0,len(d)-w)]
        o=int(np.argmax(sc));x=y[o*2048:o*2048+int(3.4*SR)];sp=np.abs(np.fft.rfft(x*np.hanning(len(x))));f=np.fft.rfftfreq(len(x),1/SR);pk=[]
        for q in np.argsort(sp)[::-1]:
            if f[q]>25 and all(abs(12*np.log2(f[q]/h))>.6 for h,_ in pk): pk.append((float(f[q]),float(sp[q]/sp.max())))
            if len(pk)==6: break
        sf.write(f'cut/hold_{i}_{s}.wav',x,SR);print(f'hold loop{i-4} {s} at {o*2048/SR:.1f}s steady {sc[o]:.2f} rms {np.sqrt((x**2).mean()):.3f}',[f'{librosa.hz_to_note(h)}:{v:.2f}' for h,v in pk])
