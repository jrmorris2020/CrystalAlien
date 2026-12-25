"""Plays every preset through fluidsynth and measures tuning, level and silence."""
import subprocess,struct,sys,os,numpy as np,mido,soundfile as sf
sys.path.insert(0,'.');from smp import *
T=[]   # name, bank, prog, notes, seconds
R=dict([(0,(55,60,67,74,81,86)),(1,(48,55,62,69,76)),(2,(36,43,50,57,64,71)),(3,(28,33,38,45,50))])
P=[(p,0,(55,62,69,76,83)) for p in(4,8)]+[(p,0,(48,55,62,69,76)) for p in(5,9)]+[(p,0,(36,43,50,57,64)) for p in(6,10)]+[(7,0,(28,33,40,45))]+[(p,0,n) for p,n in R.items()]+[(16,b,(41,48,53,58,65,72)) for b in(0,1,2)]+[(17,0,(41,48,55,62,69))]+[(18,b,(36,41,48,55,62)) for b in(0,1,2)]+[(19,0,(38,43,50,57,62)),(20,0,(28,33,38,45,52))]+[(22,b,(55,60,67,72,79)) for b in(0,1,2)]+[(23,0,(55,62,69,76)),(24,0,(40,43,47,52,57)),(25,0,(40,43,47,52,57)),(26,0,(52,59,64,71,76)),(33,0,(28,33,38,43)),(47,0,(40,43,47,50,55)),(47,1,(40,47,52)),(64,0,(36,40)),(65,0,(72,76,80,84)),(66,0,(72,76,81,84)),(67,0,(46,53,60,67,74)),(68,0,(46,57,62,67,72)),(69,0,(60,72,84,91)),(48,0,(28,33,38)),(49,0,(55,62)),(50,0,(39,46,51))]
sec=1.6
for pr,bk,ns in P:
    m=mido.MidiFile(ticks_per_beat=480);t=mido.MidiTrack();m.tracks.append(t);t.append(mido.Message('control_change',control=0,value=bk));t.append(mido.Message('program_change',program=pr))
    for n in ns: t+= [mido.Message('note_on',note=n,velocity=100,time=0),mido.Message('note_off',note=n,time=int(sec*960)),mido.Message('note_on',note=1,velocity=1,time=int(.4*960)),mido.Message('note_off',note=1,time=0)]
    m.save('/tmp/c.mid');subprocess.run(['fluidsynth','-ni','-q','-R0','-C0','-g','.6','-o','synth.midi-bank-select=gs','-r','44100','-F','/tmp/c.wav','CrystAlien.sf2','/tmp/c.mid'],capture_output=True)
    x,_=sf.read('/tmp/c.wav',dtype='float32');o=[]
    for i,n in enumerate(ns):
        y=x[int(i*2*SR):int((i*2+sec)*SR)];l=20*np.log10(max(1e-9,np.sqrt((y[:SR]**2).mean())));q=y.mean(1);a=q[int(.1*SR):int((1.4 if pr not in(0,1,2,3,17,19,23,25) else .5)*SR)]
        best=(0,comb(q,n,SR,.1 if pr not in(0,1,2,3,17,19,23,25) else .04,1.4 if pr not in(0,1,2,3,17,19,23,25) else .5)[0],1)
        o.append(f'{n}:{best[1]:+.0f}c{"" if best[2]==1 else "h"+str(best[2])} {l:.0f}dB')
    print(pr,bk,' | '.join(o),flush=True)
