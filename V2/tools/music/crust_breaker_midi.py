"""Crust Breaker as a MIDI file: levels set by measuring each channel, once for ordinary General MIDI sounds and once for CrystAlien.sf2."""
from tomidi import *;import crust_breaker as song1;from concurrent.futures import ThreadPoolExecutor
S=song1.S;NM={'Violins Spic':'Violins short','Violas Spic':'Violas short','Celli Spic':'Celli short','Basses Spic':'Basses short','Violins Sus':'Violins','Violas Sus':'Violas','Celli Sus':'Celli','Basses Sus':'Basses','Celli Theme':'Celli theme','Violas Theme':'Violas theme','Violins Trem':'Violins tremolo','Violas Trem':'Violas tremolo','Celli Trem':'Celli tremolo','Horns Stac':'Horns short','Trombones Stac':'Trombones short','Trumpets Stac':'Trumpets short','Horn solo':'Horn solo','Power':'Power chords','Chug':'Muted riff','Lead':'Lead guitar','Bass':'Bass guitar','Kit':'Drum kit','War':'War drums','Metal':'Anvils','Hive Perc':'Hive percussion','Mars Kit':'War drums low','Timp Roll':'Timpani rolls','Didge':'Didgeridoo','Glass':'Wine glasses','Bell':'Crystal bell','Psaltery':'Bowed psaltery'}
META=dict(key='Em',names=NM,marks=[(0,'Under the crust'),(8,'The machine starts'),(16,'March'),(24,'March, full'),(32,'Iron'),(40,'Iron, trumpet call'),(48,'Inside the hive'),(56,'The theme in the hive'),(64,'Climbing out'),(72,'Breakthrough'),(80,'Breakthrough, higher'),(88,'Dust settles')])
TG={ch:max(S.P[k].k.get('lufs',-22)+max([d for _,d in S.P[k].k.get('gain',[(0,0)])]) for k in parts if k in S.P) for ch,_,_,parts in CH}
def levels(sf2,vol,tag):
    convert(S,f'/tmp/q_{tag}.mid',vol,META)
    def one(c): only(f'/tmp/q_{tag}.mid',c,f'/tmp/q_{tag}{c}.mid');return c,loud(render(f'/tmp/q_{tag}{c}.mid',sf2,f'/tmp/q_{tag}{c}.wav'))
    with ThreadPoolExecutor(2) as X: return dict(X.map(one,[c for c,*_ in CH]))
if __name__=='__main__':
    OUT=sys.argv[1];vol={c:100 for c,*_ in CH};L=levels(FL,vol,'gm');need={c:TG[c]-L[c] for c in L};m=max(need.values());vol={c:int(np.clip(round(127*10**((need[c]-m)/40)),24,127)) for c in L};print('General MIDI: needs',{c:round(float(need[c]-m),1) for c in need},'volumes',vol)
    if len(sys.argv)>2:
        Z=levels(SF2,vol,'ca');n2={c:TG[c]-Z[c] for c in Z};m2=max(n2.values());g={(f'128:0' if c==9 else f'0:{p}'):round(float(n2[c]-m2),2) for c,p,*_ in CH};print('CrystAlien.sf2: still off by',g)
    convert(S,'/tmp/parts.mid',vol,META);f=merge16('/tmp/parts.mid',OUT,S.name);print(OUT,os.path.getsize(OUT),'bytes',len(f.tracks),'tracks',sum(g.type=='note_on' and g.velocity>0 for t in f.tracks for g in t),'notes',round(f.length,1),'s')
