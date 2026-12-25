from kit import *
def quake():
    """human siege gun: six-wheeled mining truck, four stabiliser claws, a heavy ram-mortar that lobs seismic charges"""
    box((0,0,10),(62,15,7),'black',bev=1);box((-3,0,14.6),(56,24,3.4),'dark',bev=.8)
    # broken-up deck: white plates, black gaps, grey machinery
    for x,w in((15,9),(4,9),(-7,9)):
        for y in(-1,1): box((x,y*8.6,17.6),(w,8,2.6),'white',rot=(y*-10,0,0),bev=.5)
    for x in(9.6,-1.4): box((x,0,17.6),(1.8,22,2),'grey',bev=.2)
    for x in(-20,-14): box((x,0,17),(3,20,2.4),'grey',bev=.3)
    for y in(-1,1): rod((-26,y*10.8,16.4),(24,y*10.8,16.4),1.1,'steel')
    for x in(-23,0,23):
        for y in(-1,1): wheel((x,y*17,8.2),8.2,7.4);rod((x,0,8.4),(x,y*14,8.2),1.6,'steel')
    # cab in front
    box((24,0,18),(13,17,7),'white',top=(.7,.84),shift=(-1.6,0),bev=.9);box((30.6,0,13),(4,19,5),'black',bev=.6);sph((22.6,0,20.6),6.8,'dome',(1.15,.92,.8),cut=0);tor((22.6,0,20.8),6.8,.8,'black',scale=(1.15,.92,1))
    box((22.6,0,26),(12,1.4,1.2),'white',bev=.2)
    for y in(-1,1): cyl((33,y*7,14),1.6,1.8,'cyan',(0,90,0));box((28,y*8.6,17.6),(6,1.6,3),'blue',bev=.3);box((17.4,y*9.6,20),(4,2.4,5),'black',bev=.4)
    # cradle and barrel
    for y in(-1,1): box((-8,y*6.8,23),(14,3,12),'grey',top=(.45,1),bev=.6);cyl((-8,y*8.8,27),2.8,1.6,'orange',(90,0,0));box((-8,y*8.4,20),(16,1.4,3),'black',bev=.2)
    a=R(45);u=Vector((math.cos(a),0,math.sin(a)));p=Vector((-8,0,27));at=lambda k,z=0: p+u*k+Vector((-math.sin(a),0,math.cos(a)))*z;rt=(0,45,0)
    cyl(at(-8),6.6,11,'black',rt,n=18,bev=1);cyl(at(-14.4),5,3.4,'steel',rt,n=18);cyl(at(-3),6.9,2,'steel',rt,n=18);cyl(at(6),5.5,16,'white',rt,n=18,bev=.6);cyl(at(4),6.1,2.4,'black',rt,n=18);cyl(at(12.6),6.1,2.4,'black',rt,n=18)
    cyl(at(22),4.6,17,'dark',rt,n=16,bev=.5);cyl(at(20),5.1,1.6,'steel',rt,n=16);cyl(at(25),5.1,1.6,'steel',rt,n=16);cyl(at(31),6.2,4.4,'black',rt,n=16,bev=.6);cyl(at(36.4),4.8,7,'blue',rt,r2=.7,n=12,bev=.2)
    for y in(-1,1): rod(at(-5,0)+Vector((0,y*7,0)),at(20,0)+Vector((0,y*6,0)),1.2,'steel')
    # charges waiting behind, hoses to the breech
    box((-27,0,18.6),(9,20,2.6),'black',bev=.5)
    for y in(-6.4,0,6.4): cyl((-27,y,23.6),2.7,8,'white',n=12);cyl((-27,y,28.6),2.8,2.6,'blue',n=12);cyl((-27,y,31),2.4,2.4,'blue',r2=.9,n=12)
    for y in(-1,1): tube([(-27,y*9,20),(-23,y*12.6,27),(-15,y*10,28),(-13,y*4,23)],1.0,'orange')
    for x,y in((12,1),(12,-1),(-12.5,1),(-12.5,-1)):
        k=3 if x>0 else -3;rod((x,y*10,15),(x+k,y*26,18),2.0,'white');rod((x+k,y*26,18),(x+k*1.4,y*30.5,2.4),1.6,'steel');cyl((x+k*1.4,y*30.5,1.4),3.8,2.6,'black',n=8,bev=.5);sph((x+k,y*26,18),2.4,'orange')
    rod((-31,9,17),(-33,10,42),.7,'black');box((-31,-9,21),(3,3,6),'dark',bev=.4)
def maw():
    """alien burrower: a carapaced worm that has just broken through the crust, sickle claws and a glowing ring of teeth"""
    rocks(15,17,14,seed=4,size=(2.2,4.6));
    for o in [sph((0,0,-2),15,'dirt2',(1,.85,.25))]: pass
    P=[(-1,0,2,11),(3,0,13,11.5),(12,0,21,11),(22,0,24,10),(31,0,22,9.4)]
    for i,(x,y,z,r) in enumerate(P):
        sph((x,y,z),r*.86,'moss',(1,1.02,1))
        sph((x,y,z+.6),r,'shell',(.8,1.16,1.02),rot=(0,[-70,-45,-10,20,40][i],0),cut=-.05)
        for s in(-1,1): sph((x,y+s*r*.98,z-1),r*.24,'lime')
        if i<4: h=[-60,-35,0,25][i];d=Vector((math.sin(R(h)),0,math.cos(R(h))));b=Vector((x,0,z))+d*r*.9;tube([b,b+d*7+Vector((-2,0,0)),b+d*10+Vector((-7,0,1))],2.4,'black',.3)
    for s in(-1,1):
        tube([(-2,s*8,4),(4,s*10.6,18),(16,s*10.8,25),(30,s*8,23)],1.1,'lime',.8)
        # digging claws
        sph((17,s*11.5,17),4.2,'dark');tube([(17,s*12,17),(24,s*23,19),(38,s*25,11),(48,s*15,2)],4.4,'shell',.5);tube([(19,s*15.4,21.6),(27,s*23.6,22),(38,s*24.6,14.6),(45,s*17.6,6)],1.5,'bone',.5)
    f=Vector((.98,0,-.12)).normalized();c=Vector((37,0,20.6));e=f.to_track_quat('Z','Y').to_euler();rt=[math.degrees(a) for a in e]
    sph(c,8.4,'maw',(1,1,.6),rot=rt);tor(c+f*1.2,9,2.4,'black',rot=rt);q=f.to_track_quat('Z','Y')
    for i in range(8):
        a=2*math.pi*i/8+.2;u=q@Vector((math.cos(a),math.sin(a),0));tube([c+u*9.4,c+u*13+f*5.4,c+u*9+f*13],1.9,'bone' if i%2 else 'black',.25)
    for s in(-1,1): sph((30,s*6.4,30.4),1.5,'redlight')
    for i,x in enumerate((4,13,22)):
        for s in(-1,1): tube([(x-3,s*4,[23,31,33][i]),(x,s*8,[21,28,30][i]),(x+1,s*11,[15,21,23][i])],.8,'bone',.4)
def path():
    """human marksman: white suit, long rail rifle, sensor dish on the pack"""
    for s in(-1,1): rod((0,s*2,9),(1.4,s*2.5,5),1.9,'white');rod((1.4,s*2.5,5),(.2,s*2.8,1.6),1.7,'white');box((.9,s*2.8,.9),(4.6,2.8,1.9),'grey',bev=.4);sph((1.7,s*2.5,5.2),1.5,'grey')
    box((0,0,12.6),(5,7,7.6),'white',top=(.95,1.12),bev=1);box((0,0,9),(5.4,7.2,1.5),'black',bev=.2);box((2.9,0,14),(.8,3.4,2.6),'dark',bev=.1);sph((3.3,.9,14.4),.6,'cyan');tor((0,0,16.8),2.7,.8,'grey')
    sph((0,0,20.2),4.1,'white');sph((1.2,0,20.2),3.55,'dome',(1,1,.82));tube([(-3.6,0,22),(0,0,24.5),(2.9,0,23.4)],.7,'grey')
    box((-4.3,0,14),(3.4,6.8,8.6),'grey',bev=.7);box((-6.2,0,13),(.8,4,5),'dark',bev=.2);rod((-4.6,2.6,18),(-5,3,27),.5,'black');sph((-5,3,27.2),.8,'redlight');rod((-4.6,-2.4,18),(-4.8,-2.8,21.6),.6,'dark')
    sph((-4.2,-3,24.4),3.6,'steel',(1,1,1),rot=(35,-55,0),cut=.35);
    a,b=Vector((-3,-4.2,15.6)),Vector((25,-4.2,12.4));u=(b-a).normalized()
    rod(a+u*8,b,.85,'black');box(a+u*5,(11,1.9,2.8),'dark',rot=(0,6.5,0),bev=.3);box(a+u*9+Vector((0,0,2.3)),(5,1.3,1.3),'black',rot=(0,6.5,0),bev=.2);sph(a+u*11.6+Vector((0,0,2)),.9,'blue');cyl(a+u*15,1.3,3,'steel',(0,96.5,0),n=10);cyl(b-u*1.6,1.5,4.4,'blue',(0,96.5,0),n=10)
    for s,h in((-1,a+u*5.4),(1,a+u*12.6)): m=Vector((3.2,s*5.4,12.4));rod((0,s*4.3,15.6),m,1.7,'white');rod(m,h,1.5,'white');sph(h,1.5,'grey');sph((0,s*4.3,15.8),2.1,'white')
def brute():
    """alien shield-bearer: broad, stooped, one great fist and a curved shell that takes the fire for those behind it"""
    for s in(-1,1): rod((-1,s*4,13),(2.6,s*5.6,7),3.4,'green');rod((2.6,s*5.6,7),(0,s*6,1.6),2.8,'green');box((1.8,s*6,1.2),(7,4.4,2.4),'black',bev=.6);tube([(1,s*7.6,11),(3.6,s*8.4,7),(1,s*8,3)],.7,'lime')
    sph((0,0,19),8.4,'shell',(.86,1.14,1),rot=(0,18,0));sph((1.8,0,17),6.6,'green',(.9,1,1))
    for z in(14,17,20): tube([(6.8,-3.6,z),(8.2,0,z+.4),(6.8,3.6,z)],.6,'lime')
    for s in(-1,1): sph((.4,s*10,24),4.6,'shell');tube([(-1,s*11,27),(-2,s*14,31),(1,s*15,35)],1.7,'black',.2);tube([(-3,s*8,27),(-6,s*9,31),(-6,s*9,35)],1.4,'black',.2)
    sph((6.4,0,26),3.5,'yellow',(1.1,1,.95));sph((5.4,0,27),3.6,'shell',(1.05,1.08,.95),cut=.02);tube([(4,0,30),(0,0,33.5),(-4,0,33)],1.3,'black',.2);sph((9.5,0,25.4),.9,'redlight')
    for k in range(3): tube([(-6.6,-4+4*k,24-k%2),(-10,-4+4*k,27),(-11,-4+4*k,31)],1.2,'olive',.2)
    # fist
    rod((.4,-10.6,23.6),(4,-14.4,16),3,'green');rod((4,-14.4,16),(10,-13,11),3.8,'shell');sph((12,-12.6,10),4.4,'black')
    for k in(-1,0,1): tube([(14.4,-12.6+k*2.7,11.6),(17.6,-12.4+k*2.6,10.6),(18.4,-12+k*2.2,7)],1.2,'bone',.2)
    # shell shield
    rod((.4,10.6,23.6),(7,12,17),3,'green');c=(12.5,8,15.5);sph(c,12.6,'shell',(.36,.86,1.12),rot=(0,-6,12));tor((13.1,8.1,15.5),11.4,1.0,'lime',rot=(0,84,12),scale=(1.2,.93,1))
    sph((17.2,9,16),3,'crystal',(.6,1,1.5),rot=(0,-6,12),n=8)
    for z,y in((21.5,9.6),(9.6,8.4)): tube([(16.2,y-6.4,z),(17.6,y-.4,z+(1 if z>15 else -1)),(15.6,y+5.4,z)],.8,'bone')
def bay():
    """human repair bay: a lit pad under two tool arms, control dome, spare wheels"""
    def pad(r,z,h,m,sy=.82,bev=.8): return put(mesh(lambda bm: bmesh.ops.create_cone(bm,cap_ends=True,segments=8,radius1=r,radius2=r,depth=h)),(0,0,z),(0,0,22.5),m,bev,False,(1,sy,1))
    pad(44,3,5,'black');pad(41,5.8,2,'grey')
    for i in range(8):
        a=2*math.pi*i/8;o=box((math.cos(a)*31,math.sin(a)*31*.82,7.2),(13,17.5,1.6),'white',bev=.4,top=(1,1));o.rotation_euler=(0,0,math.atan2(math.sin(a)*.82,math.cos(a)))
        b=a+math.pi/8;cyl((math.cos(b)*39,math.sin(b)*39*.82,8),1.7,2,'cyan',n=10)
    pad(23,7.4,1.4,'dark',bev=.3);tor((0,0,8.2),17,1.1,'orange',scale=(1,.82,.6))
    for k in(-1,0,1): box((k*6.5,0,8.5),(2.6,17,.8),'steel',bev=.1)
    for i in range(8):
        a=2*math.pi*i/8+.2;q=Vector((math.cos(a),math.sin(a)*.82,0));box(q*27+Vector((0,0,8.4)),(5,3,1.6),'dark' if i%2 else 'grey',rot=(0,0,math.degrees(a)),bev=.2);box(q*36.5+Vector((0,0,8.2)),(3,7,1.2),'black',rot=(0,0,math.degrees(math.atan2(q.y,q.x))),bev=.2)
    for x,y,m in((-18,30,'dark'),(-13,35,'blue'),(12,32,'grey'),(40,2,'dark'),(-40,-3,'grey')): box((x,y,10),(6,5,6),m,rot=(0,0,x),bev=.4)
    tube([(-24,14,9),(-16,6,9.4),(-20,-8,9),(-30,-14,8.6)],1.1,'black');tube([(10,30,9),(2,24,9.6),(8,18,9)],1.0,'black')
    # ramp to the lower left
    box((-26,-32,3.4),(26,18,5),'grey',rot=(0,0,-52+90),top=(.92,.55),shift=(0,3),bev=.5)
    for k in(-1,1): box((-26+k*8.6,-32+k*6.7,5.6),(3,16,2.4),'orange',rot=(0,0,38),bev=.3)
    for x,y in((38,-24),(44,12),(-46,6),(14,-37),(-20,36),(22,36)): d=Vector((x,y,0)).normalized();tube([Vector((x,y,0))*.86+Vector((0,0,5)),Vector((x,y,9))+d*5,Vector((x,y,0))+d*14],3.4,'black',1.3);sph(Vector((x,y,8))+d*3,2.2,'steel')
    # control dome
    cyl((-34,24,13),14,22,'white',n=20,bev=1.2);cyl((-34,24,16),14.5,3,'black',n=20,bev=.3);cyl((-34,24,9),14.6,2,'grey',n=20,bev=.3);tor((-34,24,24),12.4,1.6,'black');sph((-34,24,24),11.8,'dome',(1,1,.86),cut=0)
    for a in(-140,-100,-60): cyl((-34+14.4*math.cos(R(a)),24+14.4*math.sin(R(a)),12.6),1.5,1.4,'cyan',(0,90,a),n=10)
    rod((-42,30,24),(-46,33,58),1.0,'black');sph((-46,33,58),1.8,'redlight');box((-24,34,20),(7,6,16),'dark',bev=.6)
    # two tool arms
    def arm(b,e,t,tip,s=1):
        cyl(b,7*s,9,'grey',n=16,bev=.8);cyl(Vector(b)+Vector((0,0,5.5)),5.2*s,3,'orange',n=16);B=Vector(b)+Vector((0,0,7));e=Vector(e);t=Vector(t)
        for k in(-1,1): rod(B+Vector((k*2.2,0,0)),e+Vector((k*1.7,0,0)),1.9*s,'white')
        tube([B+Vector((3,2,0)),(B+e)/2+Vector((7,4,2)),e+Vector((2,1,2))],1.0,'orange');sph(e,4.2*s,'orange');cyl(e,2.4,9.6*s,'dark',(90,0,0),n=12)
        rod(e,t,2.5*s,'white',2.0*s);m=(e+t)/2;cyl(m,3.4*s,5,'dark',[math.degrees(x) for x in (t-e).to_track_quat('Z','Y').to_euler()],n=12);sph(t,3.2*s,'dark');d=(t-e).normalized()*.4+Vector((0,0,-1))
        if tip=='weld': rod(t,t+d*8,1.5,'steel',.8);sph(t+d*9.6,2.4,'cyan');sph(t+d*9.6,1.3,'hot')
        else:
            for k in(-1,0,1): tube([t,t+Vector((k*5,-1,-3)),t+Vector((k*3.6,-1.5,-9.5))],1.5,'blue',.8)
    arm((32,22,11),(27,10,46),(9,-2,33),'weld');arm((-6,34,11),(-13,24,50),(-7,6,36),'claw')
    # spare wheels and a tank
    for x,y,z in((43,-6,13),(47,-7,13)): wheel((x,y,z),8.6,4.2,(0,90,-20))
    cyl((33,-20,15),5,16,'white',n=16,bev=.8);cyl((33,-20,17),5.4,2.6,'blue',n=16);cyl((33,-20,24),3,3,'black',n=12);tube([(33,-20,25),(28,-14,30),(20,-10,18),(16,-8,9)],1.0,'orange')
def spire():
    """alien shield spire: three great horns hold a charged crystal over a coil; it throws a dome over what stands near"""
    sph((0,0,1),28,'shell',(1,.86,.3),cut=-.2)
    g=random.Random(3)
    for i in range(9):
        a=2*math.pi*i/9+.25;d=Vector((math.cos(a),math.sin(a)*.9,0));L=g.uniform(34,46);s=Vector((-d.y,d.x,0))*g.uniform(-7,7);tube([d*18+Vector((0,0,6)),d*L*.74+s*.5+Vector((0,0,9)),d*L+s+Vector((0,0,.6))],4.6,'black' if i%3 else 'shell',.5)
        if i%2: tube([d*14+Vector((0,0,10)),d*24+s*.8+Vector((0,0,12)),d*33+s*1.3+Vector((0,0,3))],1.3,'lime',.6)
    cyl((0,0,20),9,36,'black',r2=5,n=14)
    for k in range(6): tor((0,0,10+k*5),14.5-k*1.35,2.0,'olive')
    for k in range(3):
        a=R(-28+118*k);d=Vector((math.cos(a),math.sin(a),0));tube([d*17+Vector((0,0,4)),d*30+Vector((0,0,34)),d*25+Vector((0,0,64)),d*9+Vector((0,0,88))],5.4,'shell',.7,n=16);tube([d*22+Vector((0,-3,14)),d*32.4+Vector((0,-3,34)),d*27.6+Vector((0,-3,62))],1.3,'bone',.4);tube([d*20.5+Vector((0,0,12)),d*27+Vector((0,0,40)),d*21+Vector((0,0,62))],1.1,'lime',.5);tube([d*33+Vector((0,0,38)),d*42+Vector((0,0,44)),d*45+Vector((0,0,54))],2.2,'black',.3)
        sph(d*29+Vector((0,0,46)),1.8,'redlight')
    put(mesh(lambda bm: bmesh.ops.create_icosphere(bm,subdivisions=1,radius=8.6)),(0,0,60),(0,0,20),'crystal',0,False,(1,1,1.75));tor((0,0,60),14,.8,'glow');cyl((0,0,41),4.6,6,'dark',r2=2,n=12)
    for x,y in((-26,-14),(24,-18),(30,12)): rod((x*.8,y*.8,4),(x,y,18),1.2,'dark');sph((x,y,20),4,'olive',(1,1,1.25));sph((x,y,24.4),1.4,'greenlight')
