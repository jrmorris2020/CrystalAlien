# writes the game's scripts as the simulator reads them: gen.py [--pc] [src folder] [out folder]. Run the folder's build.py once
# before. --pc: the desktop's, which must play the same (alike.js)
import sys,os,shutil,importlib.util
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
A=[a for a in sys.argv[1:] if a!='--pc'];src=os.path.abspath(A[0]) if A else ROOT+'/V2/mobile/src';D=A[1] if len(A)>1 else '/tmp/sim'
sp=importlib.util.spec_from_file_location('edits',src+'/edits.py');ed=importlib.util.module_from_spec(sp);sp.loader.exec_module(ed)
shutil.rmtree(D,ignore_errors=True);ed.run(src+'/out/game/scripts/frame_201',D,src+'/cc.as',*([ed.PC] if '--pc' in sys.argv else []))
# V1 settles ties by the order of "for in", which the simulator hands out differently from the real players
p=D+'/DoAction_28.as';s=open(p).read();a='for(var k in w)\n   {'
if s.count(a)==1: open(p,'w').write(s.replace(a,'var $K = ["UF","UC","UE","UG","UA"];\n   var $q = 0;\n   while($q < 5)\n   {\n      var k = $K[$q++];'))
