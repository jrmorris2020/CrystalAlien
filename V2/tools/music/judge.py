"""Two listening models as a second opinion: one rates recordings (production quality, enjoyment ...), one says which description fits a sound best."""
import sys,numpy as np,torch,soundfile as sf,scipy.signal as ss,logging;torch.set_num_threads(2)
def rd(f,sr,a=0,b=None):
    x,r=(f if isinstance(f,tuple) else sf.read(f,always_2d=True,dtype='float32'));x=x[int(a*r):int(b*r) if b else None].mean(1);g=np.gcd(sr,r);return ss.resample_poly(x,sr//g,r//g).astype(np.float32)
import types,importlib.machinery
for n in('torchaudio','torchaudio.functional','torchaudio.transforms'):
    q=types.ModuleType(n);q.__spec__=importlib.machinery.ModuleSpec(n,None);sys.modules[n]=q
sys.modules['torchaudio'].functional=sys.modules['torchaudio.functional'];sys.modules['torchaudio'].transforms=sys.modules['torchaudio.transforms'];sys.modules['torchaudio.functional'].resample=lambda w,orig_freq=0,new_freq=0,**k:w
_A=[None];_C=[None]
def rate(f,a=0,b=None):
    if _A[0] is None:
        from audiobox_aesthetics.infer import AesPredictor;_A[0]=AesPredictor(checkpoint_pth=None)
    return {k:round(v,2) for k,v in _A[0].forward([dict(path=torch.tensor(rd(f,16000,a,b))[None],sample_rate=16000)])[0].items()}
def clap(f,texts,a=0,b=None):
    if _C[0] is None:
        from transformers import ClapModel,ClapProcessor;n='laion/larger_clap_music_and_speech';_C[0]=(ClapModel.from_pretrained(n).eval(),ClapProcessor.from_pretrained(n))
    M,P=_C[0];x=rd(f,48000,a,b);L=48000*10;W=[x[i:i+L] for i in range(0,max(1,len(x)-L//2),L)]
    with torch.no_grad():
        q=P(text=texts,audio=W,return_tensors='pt',padding=True,sampling_rate=48000);o=M(**q);s=(o.logits_per_audio/M.logit_scale_a.exp()).mean(0)
    return {t:round(float(v),3) for t,v in zip(texts,s)}
T=['epic orchestral music with real strings and brass, professional studio recording','cheap MIDI music played by a synthesizer','heavy metal guitars and live drums','8-bit chiptune video game music','cinematic war drums','tribal percussion with didgeridoo and kalimba','noise and distortion, bad audio quality']
if __name__=='__main__':
    for f in sys.argv[1:]: print(f.split('/')[-1],rate(f),clap(f,T))
