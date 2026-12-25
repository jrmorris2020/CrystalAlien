"""The new skirmish units and the alien driller, modelled at one unit per dot. All face +x."""
from kit import *
V=Vector
def P(): return mat('plate',(104,106,108),.42,.2)
def S(): return mat('sac',(60,150,36),.16,0,.30,[(0,(190,244,90)),(.28,(98,188,44)),(.65,(36,108,28)),(1,(8,40,12))])
def scout(p=0):
    """human scout: white suit, orange pack with a big dish and an antenna, short pistol. p: 0 stands, 1 and 2 are the strides"""
    lean=V((1.6,0,0)) if p else V((.5,0,0));up=1.0 if p else 0
    H=V((0,0,9.4+up));N=H+V((0,0,7.6))+lean;at=lambda x,y,z:H+V((x,y,z))+lean*(z/7.6)
    def leg(s,hip,knee,foot,toe):
        rod(hip,knee,2.05,'white');rod(knee,foot,1.75,'white');sph(knee,1.6,'grey');d=(toe-foot);o=box(foot+d*.35+V((0,0,-.3)),(4.6,2.9,2.1),'dark',bev=.4);o.rotation_euler=(0,-math.atan2(d.z,d.x),0)
    for s in(-1,1):
        h=H+V((0,s*2,-.4))
        if p==0: leg(s,h,h+V((1.0,s*.5,-4)),h+V((.2,s*.8,-7.6)),h+V((3,s*.8,-7.9)))
        elif (p==1)==(s==1): leg(s,h,h+V((4.4,s*.3,-2.2)),h+V((6.2,s*.4,-7.4)),h+V((9.2,s*.4,-6.6)))     # forward, heel about to land
        else: leg(s,h,h+V((-1.6,s*.3,-4.4)),h+V((-6.4,s*.4,-5.6)),h+V((-7.6,s*.4,-8.4)))                 # pushed off behind
    rt=(0,math.degrees(math.atan2(lean.x,7.6)),0)
    box(at(0,0,3.6),(5.2,7.2,7.8),'white',rot=rt,top=(.95,1.12),bev=1);box(at(0,0,0),(5.5,7.3,1.6),'black',rot=rt,bev=.2);box(at(2.9,0,5),(.8,3.6,2.8),'orange',rot=rt,bev=.1)
    sph(N+V((.3,0,3.2)),4.2,'white');sph(N+V((1.6,0,3.1)),3.6,'dome',(1,1,.82));tube([N+V((-3.2,0,5)),N+V((.4,0,7.5)),N+V((3.2,0,6.4))],.7,'grey')
    # pack, dish and antenna
    box(at(-4.5,0,4.6),(3.8,7.4,8.4),'orange',rot=rt,bev=.8);box(at(-6.7,0,4.2),(1,4.4,5.4),'dark',rot=rt,bev=.2)
    b=at(-5,2.4,9);rod(b,b+V((-.6,.6,5)),.7,'dark');sph(b+V((-1.4,1.2,7)),5.0,'steel',(1,1,1),rot=(20,-58,0),cut=.42);rod(b+V((-.6,.6,5)),b+V((-4.6,2.0,10.5)),.45,'black');sph(b+V((-4.6,2.0,10.6)),1.0,'blue')
    a=at(-5,-3,8);rod(a,a+V((-.8,-.4,10.5)),.5,'black');sph(a+V((-.8,-.4,10.8)),1.0,'redlight')
    # arms: the pistol arm points ahead, the other one swings
    sh=at(0,-4.5,6.6);el=sh+V((3.2,-1.2,-3.0));ha=sh+V((7.4,.2,-1.8+(.8 if p==1 else 0)));rod(sh,el,1.75,'white');rod(el,ha,1.55,'white');sph(sh,2.1,'white');sph(ha,1.5,'grey')
    box(ha+V((2.4,.2,.9)),(5,1.7,2.0),'dark',bev=.3);cyl(ha+V((6.2,.2,1.1)),1.0,3.6,'blue',(0,90,0),n=10)
    sl=at(0,4.5,6.6);k={0:(V((.4,1.4,-3.6)),V((2.0,1.4,-6.6))),1:(V((-2.6,1.2,-3.2)),V((-4.6,1.0,-1.4))),2:(V((2.8,1.2,-3)),V((5.6,.4,-1.0)))}[p];rod(sl,sl+k[0],1.75,'white');rod(sl+k[0],sl+k[1],1.55,'white');sph(sl,2.1,'white');sph(sl+k[1],1.5,'grey')
def skitter(p=0):
    """alien scout: a low, long-legged beetle with a sting that fires. p as above: three legs swing while three stand"""
    sph((1,0,8.6),5.4,'shell',(1.15,.92,.72));sph((-7.4,0,9.4),5.6,'shell',(1.25,.95,.8),rot=(0,14,0));sph((8,0,8.2),3.6,'shell',(1.1,1.05,.85))
    for y in(-1.7,0,1.7): tube([(-13.4,y*.7,9.6),(-7.6,y*1.2,14.0),(-1.6,y,12.4)],.62,'lime',.5)
    for z,x in((11.6,3.4),(11.0,5.6)): tube([(x,-3.6,z-2.4),(x+.6,0,z+.7),(x,3.6,z-2.4)],.55,'olive')
    for s in(-1,1):
        sph((9.8,s*2.2,9.6),1.35,'greenlight');tube([(10.4,s*1.6,7.2),(14,s*3.4,6.2),(15.6,s*.9,5.2)],.95,'bone',.25)
        for i,x in enumerate((5.6,.4,-4.8)):
            swing=0 if p==0 else (3.4 if (i+(s>0))%2==(p==1) else -3.4);lift=2.6 if swing>0 else 0;f=(2.6,0,-3.2)[i]
            a=V((x,s*3.6,8.2));k=V((x+f*.6+swing*.45,s*9.4,12.2+lift*.5));e=V((x+f+swing,s*13.4,.4+lift));rod(a,k,1.25,'shell',1.0);rod(k,e,1.05,'black',.35);sph(k,1.35,'lime')
    # the sting
    tube([(-11,0,10),(-16.5,0,15),(-14.5,0,22.4),(-7,0,24.4)],2.1,'shell',1.2);tube([(-12.6,0,12.8),(-17.4,0,17),(-14.8,0,24)],.6,'lime');sph((-5.6,0,24.2),1.9,'olive');rod((-5,0,24.1),(-.6,0,23),.95,'dark',.7);sph((-.2,0,22.9),1.15,'redlight')
def ravager():
    """alien twin of the Crystal Reaper: a floating harvester, two armoured crescents with a toothed drum between them"""
    # the crescents take the place of the tracks
    for s in(-1,1):
        tube([(-27,s*13,14),(-19,s*21.5,13),(0,s*24.6,12),(18,s*22.6,10.6),(32,s*14.6,9)],6.8,'shell',1.6,n=24)
        tube([(-23,s*16.6,20.2),(-17,s*19.9,20.6),(-11,s*21.8,20.4)],2.5,P(),2.7,n=8);tube([(-6,s*22.8,19.9),(0,s*23.6,19.2),(7,s*23.4,18.0)],2.5,P(),1.9,n=8);tube([(12,s*22.8,16.6),(19,s*21.0,15.0),(26,s*17.8,12.7)],1.6,'bone',.5,n=8)
        tube([(-25,s*13.4,7),(-6,s*18.6,5.4),(14,s*17.4,5.6)],1.5,'lime',.8,n=16)
        for x,y in((-15,20.6),(-1,23.6)): sph((x,s*y,21.9 if x<-5 else 20.6),1.5,'yellow',(1.4,1,.7))
        sph((26,s*18.8,13.6),1.5,'yellow',(1.3,1,.8));sph((-26.4,s*13.6,16.6),1.7,'redlight')
        box((-10,s*11.6,14),(12,8,6),'dark',bev=.8);box((8,s*11.4,12),(5,9,4),'grey',rot=(0,-14,0),bev=.6)
    # body, cockpit, sacs of crystal behind
    sph((-6,0,17),11.6,'shell',(1.5,.86,.72));sph((-14,0,21.4),7.4,'dark',(1.1,1.0,.6))
    for x,y,r in((-13,-4.4,4.4),(-13.6,4.2,4.6),(-18.6,0,4.0)): put(mesh(lambda bm,r=r: bmesh.ops.create_icosphere(bm,subdivisions=1,radius=r)),(x,y,25.4),(20,x,y*9),S(),0,False,(1,1,1.25))
    for y in(-7.6,-2.6,2.6,7.6): tube([(-24,y*.8,19),(-10,y*1.12,28.2 if abs(y)>5 else 27.4),(4,y,23.6),(9,y*.8,17)],1.15,'lime',.8,n=14)
    sph((4.4,0,22.2),5.4,'greenlight',(1.35,.8,.72));tube([(-2,0,26.6),(5,0,27.2),(12,0,22)],1.6,'black',.9);tor((4.4,0,21.6),5.6,1.0,'black',scale=(1.35,.86,1))
    # drum with teeth
    cyl((20.4,0,9.6),7.4,25,'black',(90,0,0),n=20,bev=.8)
    for k in range(5):
        y=-10+5*k
        for i in range(7): a=2*math.pi*(i/7+k*.09);d=V((math.cos(a),0,math.sin(a)));tube([V((20.4,y,9.6))+d*6.6,V((20.4,y,9.6))+d*10.4+V((d.z*1.6,0,-d.x*1.6))],1.5,'bone' if (i+k)%2 else 'yellow',.35,n=3)
    for s in(-1,1): cyl((20.4,s*13.2,9.6),5.2,2.4,'olive',(90,0,0),n=16,bev=.4);sph((20.4,s*14.6,9.6),2.2,'lime')
    # two lasers and the tail
    for s in(-1,1):
        rod((-3,s*9,24),(6,s*9.6,25.6),2.1,'dark');rod((6,s*9.6,25.6),(17,s*9.8,24.4),1.1,'grey',.8);sph((17.8,s*9.8,24.3),1.6,'redlight');sph((-3,s*9,24),2.6,'shell')
        tube([(-22,s*5,17),(-31,s*8.6,24),(-39,s*7,23),(-42,s*11,28)],1.5,'lime',.5,n=16)
def leech(stage=4,sting=0,dead=False):
    """alien twin of the driller: four clawed legs hold a hive over the field, a sting pumps up and down in the middle.
    stage 1..4: how much of it is there; sting 0..2: how deep it is; dead: burnt out"""
    c=(lambda k:k) if not dead else (lambda k:{'lime':'moss','greenlight':'dark','redlight':'dark','yellow':'olive','glow':'dark','hot':'dark','bone':'dark'}.get(k,k))
    Z=46-(12 if dead else 0);sac=S() if not dead else 'moss'
    for n,(a,L,f) in enumerate(((-150,66,1.0),(-30,66,1.0),(143,60,.92),(37,60,.92))):
        a=R(a);d=V((math.cos(a),math.sin(a),0));s=V((-d.y,d.x,0))
        hip=d*12+V((0,0,Z-1));kn=d*(L*.60)+V((0,0,Z+15));ft=d*L
        tube([hip,d*(L*.33)+V((0,0,Z+13)),kn],7.6*f,c('shell'),6.6*f,n=16)
        tube([kn,d*(L*.99)+V((0,0,Z*.70)),d*(L*1.06)+V((0,0,17)),ft+V((0,0,1))],7.8*f,c('shell'),1.8,n=20)
        sph(kn+V((0,0,.5)),7.2*f,'dark');sph(kn+V((0,0,4.6)),3.8*f,c('lime'),(1.1,1.1,.7))
        if stage>1:
            tube([kn+d*6+V((0,0,3.6)),d*(L*.92)+V((0,0,Z*.92))+d*3,d*(L*1.03)+V((0,0,Z*.66))+d*3],3.0*f,P(),2.6*f,n=8);tube([d*(L*1.08)+V((0,0,Z*.52))+d*2,d*(L*1.10)+V((0,0,17))+d*2],2.1*f,'bone',.9,n=6)
            for k in(-1,1): tube([hip+s*k*5+V((0,0,4)),d*(L*.36)+s*k*7+V((0,0,Z+18)),kn+s*k*4+V((0,0,2))],1.6,c('lime'),1.1,n=12)
            sph(d*(L*1.02)+V((0,0,Z*.60))+d*5,1.9,c('yellow'),(1,1,1.3))
        for k in(-1,1): tube([ft+V((0,0,7)),ft+(d*.75+s*k*.8)*5+V((0,0,7)),ft+(d*.75+s*k*.8)*8.6+V((0,0,-.4))],2.0,'bone',.4,n=6)
    # the hub everything hangs on
    sph((0,0,Z),18,c('shell'),(1.12,1.0,.60));tor((0,0,Z-4),17,2.4,c('olive'),scale=(1.1,1,1))
    if stage>1:
        for i in range(8):
            a=2*math.pi*i/8+.2;d=V((math.cos(a)*1.1,math.sin(a),0));tube([d*7+V((0,0,Z+11)),d*15.4+V((0,0,Z+7)),d*19.4+V((0,0,Z-6))],1.6,c('lime') if i%2 else P(),1.1,n=10)
        sph((-1,2,Z+9),10.4,'dark',(1.1,1,.6))
    if stage>2:
        # one ribbed sac on top that fills, dark horns round it, a feeler with a light
        sph((0,3,Z+15),12.4,sac,(1.05,1,.94),n=20)
        for k in(-1,0,1): tube([(k*8.8-1,-7.6+abs(k)*2.4,Z+9),(k*8.0,-8.4+abs(k)*2,Z+19),(k*3.6,2,Z+28.4)],1.7,'black',1.0,n=12)
        for a in(-168,-12,60,120): d=V((math.cos(R(a))*1.12,math.sin(R(a)),0));tube([d*15+V((0,0,Z+5)),d*22+V((0,0,Z+17)),d*16+V((0,0,Z+31))],2.6,c('shell'),.4,n=10)
        tube([(0,8,Z+22),(3,11,Z+38),(-7,13,Z+50)],1.5,c('lime'),.6,n=14);sph((-7.4,13.2,Z+51),2.1,c('redlight'))
        for s in(-1,1): sph((s*15.4,-10,Z+3.4),2.0,c('yellow'),(1.2,1,.9))
    if stage>3 and not dead:
        z=[14,8,2][sting];cyl((0,-2,(Z+z)/2+3),5.6,Z-z-6,'black',r2=7.6,n=16,bev=.4)
        for k in range(4): tor((0,-2,z+9+k*7.0),6.4+k*.45,1.8,'olive' if k%2 else 'yellow')
        tube([(0,-2,z+8),(0,-2,z)],4.6,'bone',.5,n=2)
        if sting==2:
            for i in range(9): a=2*math.pi*i/9;d=V((math.cos(a),math.sin(a),0));tube([d*3+V((0,-2,1)),d*8+V((0,-2,6)),d*12.5+V((0,-2,2.5))],1.6,'hot' if i%2 else 'glow',.4,n=5)
            sph((0,-2,1.6),5.6,'hot',(1.3,1.3,.5))
        for s in(-1,1): tube([(s*14,-7,Z-6),(s*21,-16,Z-20),(s*10,-9,13)],1.6,c('lime'),1.0,n=12)
    if dead: rod((3,-2,Z-14),(13,-11,3),5.2,'black',3);tube([(2,0,Z-10),(9,-6,16)],1.5,'moss')
