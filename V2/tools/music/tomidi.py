"""Writes a song as an ordinary MIDI file: 16 channels that each keep one General MIDI instrument, one named track per part, notes exactly where they were written."""
import sys,os,json,importlib,subprocess;from band import *
CH=[   # channel, GM program (from 0), name, part names (pan of the first counts)
 (0,40,'Violins and Violas (short)',['Violins Spic','Violas Spic']),(1,42,'Cellos (short)',['Celli Spic']),(2,43,'Basses (short)',['Basses Spic']),
 (3,48,'Strings (long)',['Violins Sus','Violas Sus','Celli Sus','Basses Sus','Celli Theme','Violas Theme','Psaltery']),(4,44,'Strings (tremolo)',['Violins Trem','Violas Trem','Celli Trem']),
 (5,60,'French Horns',['Horns','Horns Stac','Horn solo']),(6,57,'Trombones and Tuba',['Trombones','Trombones Stac','Tuba']),(7,56,'Trumpets',['Trumpets','Trumpets Stac']),
 (8,30,'Guitars',['Power','Chug','Lead']),(9,0,'Percussion',['Kit','Cymbals','Metal','Hive Perc']),(10,34,'Bass Guitar',['Bass']),(11,47,'Timpani',['Timpani','Timp Roll']),
 (12,116,'War Drums',['War','Mars Kit']),(13,108,'Kalimba and Mbira',['Kalimba','Mbira']),(14,109,'Didgeridoo and Drone',['Didge','Drone']),(15,92,'Wine Glasses and Haze',['Glass','Haze','Bell'])]
DR=dict(Cymbals={49:49,57:57,55:52,56:52,59:59},Metal={36:81,38:81,40:81,41:81,37:80,39:80},**{'Hive Perc':{36:63,39:62,46:60,45:61,38:64,54:70,60:58,61:58,62:58,63:58}})
SWELL={52:3.72,51:1.33,50:1.18}   # crescendo cymbals: seconds to their peak
TAIKO={36:36,35:33,41:41,43:43,45:45,47:47,48:50,50:50,38:52,40:53,37:55,39:57,52:36,53:36}
def curve(p,b):
    """the player's volume curve at a beat"""
    v=1.0
    for G in sorted(p.cc):
        if b<G[0][0]: break
        v=float(np.interp(b,[x for x,_ in G],[y for _,y in G]))
    return v
def auto(p,b,bb):
    g=p.k.get('gain');return 0.0 if not g else float(np.interp(b/bb,[x for x,_ in g],[y for _,y in g]))
def convert(S,path,vol,meta):
    """vol: channel -> CC7"""
    bb=S.bb;TP=480;f=mido.MidiFile(type=1,ticks_per_beat=TP);T=mido.MidiTrack();f.tracks.append(T);q=lambda b:int(round(max(0,b)*TP));END=q(S.bars*bb+8)
    T.append(mido.MetaMessage('track_name',name=S.name,time=0));T.append(mido.MetaMessage('time_signature',numerator=bb,denominator=4,time=0));T.append(mido.MetaMessage('key_signature',key=meta['key'],time=0));T.append(mido.MetaMessage('set_tempo',tempo=mido.bpm2tempo(S.bpm),time=0));t=0
    for bar,name in meta['marks']: a=q(bar*bb);T.append(mido.MetaMessage('marker',text=name,time=a-t));t=a
    T.append(mido.MetaMessage('end_of_track',time=END-t))
    for ch,prog,name,parts in CH:
        parts=[S.P[k] for k in parts if k in S.P and S.P[k].wr]
        if not parts: continue
        # loudness of the parts on one channel against each other goes into the strength of the notes
        top=max(p.k.get('lufs',-22)+max([d for _,d in p.k.get('gain',[(0,0)])]) for p in parts);tr=[];act=[]
        for p in parts:
            N=[];d=0 if ch in(9,) else 0;rel=0 if p.name in('Chug','Power') else np.clip((p.k.get('lufs',-22)-max(x.k.get('lufs',-22) for x in parts))*.6,-6,0);vs=10**(rel/40)
            for b,l,n,v in p.wr:
                v=v*vs;L=[(b,l,n,v)]
                if p.name=='Power': L=[(b,l,n+i,min(v,107)-(0,6,10)[k]) for k,i in enumerate((0,7,12))]
                elif p.name=='Chug': L=[(b,min(l,.2),n,max(108,v)),(b,min(l,.2),n+7,108)]
                elif p.name=='Lead': L=[(b,l,n,min(v,107))]
                elif p.name=='Tuba': L=[(b,l,n,v)] if n<36 else []      # higher up the trombones have it already
                elif p.name=='Drone': L=[(b,l,n,v)] if n<34 else []
                elif p.name=='Haze': L=[(b,l,59,v*.8),(b,l,64,v*.8)]
                elif p.name=='Bell': L=[(b,l,n+36,v)]
                elif p.name=='Kit': L=[(b,l,n,v)]
                elif p.name=='War':
                    if n==54: k=16;L=[(b0,.11,41 if i%2 else 36,float(np.interp(i,[0,15],[28,112]))) for i,b0 in enumerate(round((b+4.78*S.bpm/60)*4)/4-2+np.arange(k)*.125)]
                    else: L=[(b,l,TAIKO.get(n,41),v)]
                elif p.name=='Mars Kit': L=[(b,l,31,v)]
                elif p.name=='Timp Roll':   # a held roll becomes real strokes that grow with the player's curve
                    L=[(b+i/8,.12,n,(v if i%2 else v-10)*(.25+.75*curve(p,b+i/8))) for i in range(int(l*8))]
                elif p.name=='Cymbals' and n in SWELL: pk=b+SWELL[n]*S.bpm/60;w=4 if n==52 else 2;L=[(pk-w+i/8,.12,59,float(np.interp(i,[0,w*8-1],[10,92]))) for i in range(w*8)]
                elif p.name in DR: L=[(b,l,DR[p.name][n],v)] if n in DR[p.name] else []
                N+=L
                act.append((b,b+l,p))
            tr.append((p,N))
        # one volume curve per channel: whoever plays loudest sets it
        base=max(max([d for _,d in p.k.get('gain',[(0,0)])]) for p in parts);G=np.arange(0,S.bars*bb+1,.25);C=[];last=1.0
        for g in G:
            A={id(p):p for a,e,p in act if a-1e-6<=g<e}.values();V=[max(0,curve(p,g))**1.2*10**((auto(p,g,bb)-base)/20) if p.name!='Timp Roll' else 10**((auto(p,g,bb)-base)/20) for p in A]
            if V: last=max(V)
            C.append(int(np.clip(round(127*last**.5),1,127)))
        # one key can only sound once on a channel: a doubled note is written once, and a held one ends where the same key is struck again
        W=sorted([[q(b),max(q(b)+20,q(b+l)),int(n),int(np.clip(round(v),1,127)),k] for k,(p,N) in enumerate(tr) for b,l,n,v in N],key=lambda x:(x[0],-x[1],-x[3]));H={};K=[]
        for x in W:
            y=H.get(x[2])
            if y and x[0]-y[0]<12: y[3]=max(y[3],x[3]);continue
            if y and y[1]>x[0]-2: y[1]=max(y[0]+10,x[0]-2)
            H[x[2]]=x;K.append(x)
        for k,(p,N) in enumerate(tr):
            T=mido.MidiTrack();f.tracks.append(T);E=[(0,0,mido.MetaMessage('track_name',name=meta['names'].get(p.name,p.name)))]
            E+=[(0,1,mido.Message('control_change',channel=ch,control=0,value=0)),(0,2,mido.Message('program_change',channel=ch,program=prog)),(0,3,mido.Message('control_change',channel=ch,control=7,value=vol.get(ch,100))),(0,3,mido.Message('control_change',channel=ch,control=10,value=int(np.clip(64+parts[0].k.get('pan',0)*63,0,127)))),(0,3,mido.Message('control_change',channel=ch,control=91,value=int(np.clip(20+(parts[0].k.get('send',-12)+20)*4.5,0,80))))]
            o=None
            for g,c in zip(G,C):
                if o is None or abs(c-o)>=2: E.append((q(g),4,mido.Message('control_change',channel=ch,control=11,value=c)));o=c
            M=[x for x in K if x[4]==k]
            if not M: f.tracks.pop();continue
            for a,e,n,v,_ in M: E.append((a,6,mido.Message('note_on',channel=ch,note=n,velocity=v)));E.append((min(e,END-1),5,mido.Message('note_off',channel=ch,note=n,velocity=0)))
            E.sort(key=lambda x:(x[0],x[1]));t=0
            for a,_,g in E: T.append(g.copy(time=a-t));t=a
            T.append(mido.MetaMessage('end_of_track',time=END-t))
    f.save(path);return f
def merge16(src,dst,title):
    """one track per channel, in channel order, so track 10 is the percussion. The first track also carries tempo, time signature and section names; there is no seventeenth"""
    f=mido.MidiFile(src);o=mido.MidiFile(type=1,ticks_per_beat=f.ticks_per_beat);END=0;meta=[];by={}
    for t in f.tracks:
        a=0
        for g in t:
            a+=g.time;END=max(END,a)
            if g.is_meta:
                if g.type not in('track_name','end_of_track'): meta.append((a,0,g))
            elif g.type!='program_change' and not(g.type=='control_change' and g.control in(0,32)):   # no instrument or bank events: the player chooses the instruments
                r={'control_change':2,'note_off':3,'note_on':4}[g.type];by.setdefault(g.channel,{}).setdefault((a,r,str(g.copy(time=0))),g.copy(time=0))
    for ch,_,name,_ in CH:
        E=[(a,r,g) for (a,r,_),g in by[ch].items()];E.sort(key=lambda x:(x[0],x[1]))
        if ch==0: E=sorted([(0,0,mido.MetaMessage('text',text=title))]+meta+E,key=lambda x:(x[0],x[1]))
        T=mido.MidiTrack();o.tracks.append(T);T.append(mido.MetaMessage('track_name',name=name,time=0));t=0
        for a,_,g in E: T.append(g.copy(time=a-t));t=a
        T.append(mido.MetaMessage('end_of_track',time=END-t))
    o.save(dst);return o
def only(path,ch,out):
    """the same file with every other channel silent"""
    f=mido.MidiFile(path)
    for t in f.tracks:
        k=0;n=mido.MidiTrack()
        for g in t:
            if not g.is_meta and g.channel!=ch: k+=g.time;continue
            n.append(g.copy(time=g.time+k));k=0
        t[:]=n
    f.save(out)
def render(mid,sf2,wav,gain=.5,rev=0): subprocess.run(['fluidsynth','-ni','-q','-R',str(rev),'-C0','-g',str(gain),'-o','synth.polyphony=1024','-O','float','-r',str(SR),'-F',wav,sf2,mid],capture_output=True);return sf.read(wav,dtype='float32',always_2d=True)[0]
FL='/usr/share/sounds/sf2/FluidR3_GM.sf2'
