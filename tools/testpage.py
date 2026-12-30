#!/usr/bin/env python3
"""Puts the phone's and the desktop's game of this checkout on the test pages, where the owner plays them before they go live:
  https://jrmorris2020.github.io/CrystalAlien/mobile/test/      https://jrmorris2020.github.io/CrystalAlien/pc/test/
Build both games first, as for a release (V2/mobile/README.md). The copies keep everything under names of their own in the browser, so
they leave the live games and their saves alone, and they lead to each other and not to the live ones.
  python3 tools/testpage.py [folder] [push]      without push it only makes both pages in the folder and says what would change
TRAILER in the environment is put under the commit's message. V2/tools/test/site.js tries the pages, there and on this computer."""
import sys,os,re,json,hashlib,shutil,struct,subprocess,tempfile
sys.dont_write_bytecode=True
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));PLAY=ROOT+'/V2/mobile/play';DESK=ROOT+'/V2/pc'
sys.path.insert(0,ROOT+'/V2/mobile/src');import target
push='push' in sys.argv[1:];ARG=[a for a in sys.argv[1:] if a!='push'];OUT=os.path.abspath(ARG[0]) if ARG else tempfile.mkdtemp()
A,B=OUT+'/mobile/test',OUT+'/pc/test'
def rd(f): return open(f,encoding='utf-8').read()
def wr(f,t): open(f,'w',encoding='utf-8').write(t)
def mark(f): return hashlib.sha256(open(f,'rb').read()).hexdigest()[:10]
def once(t,a,b): assert t.count(a)==1,(t.count(a),a);return t.replace(a,b)
def scripts(page): return re.findall(r'<script src="([^"?]+)',page)
def made(f):
    with open(f,'rb') as h: h.read(4);return json.loads(h.read(struct.unpack('<I',h.read(4))[0]))['rules']
now=target.rules();got=[made(PLAY+'/game.bin'),made(DESK+'/game.bin')]
assert got==[now,now],f'the sources are {now}, the phone was built from {got[0]}, the desktop from {got[1]}: build both again'
for d,s in((A,PLAY),(B,DESK)):
    shutil.rmtree(d,ignore_errors=True);os.makedirs(d)
    for f in os.listdir(s):
        if f.endswith(('.js','.html','.png','.webmanifest','.bin')): shutil.copy(s+'/'+f,d)
# ---- names of their own for whatever stays in the browser ----
def own(f):
    t=rd(f)
    for k in('cac','mobile','pc'): t=t.replace(f"'{k}:",f"'{k}test:")
    assert not re.search(r"['\"`](cac|mobile|pc):",t),f;wr(f,t);return t.count("'cactest:")
page=rd(A+'/index.html');l=scripts(page);n=sum(own(A+'/'+f) for f in l)+own(B+'/main.js');assert n>=3,'where are the settings kept?'
# ---- the phone's page ----
page=once(once(once(page,'<title>CrystAlien Conflict</title>','<title>CrystAlien test version</title>'),'content="CrystAlien"','content="CrystAlien test"'),"at:'../../pc/'","at:'../../pc/test/'");wr(A+'/index.html',page)
m=A+'/manifest.webmanifest';wr(m,re.sub(r'"(name|short_name)":\s*"[^"]*"',lambda x:f'"{x[1]}":"CrystAlien test"',rd(m)))
h=hashlib.sha256()
for f in('index.html',*l,'game.bin','fine.bin','retro.bin'): h.update(open(f'{A}/{f}','rb').read())
w=rd(A+'/sw.js')
for f in l: assert f"'{f}'" in w,f'sw.js does not keep {f}'
w=re.sub(r"const V='mobile-\w+'",f"const V='mobiletest-{h.hexdigest()[:10]}'",w);wr(A+'/sw.js',once(w,"startsWith('mobile-')","startsWith('mobiletest-')"))
# ---- the desktop's, one folder deeper than the live one ----
page=once(rd(B+'/index.html'),'<title>CrystAlien Conflict</title>','<title>CrystAlien test version</title>').replace('../mobile/play/','../../mobile/test/').replace('../site/','../../site/')
for f in scripts(page): page=re.sub(re.escape(f'src="{f}')+r'(\?v=\w+)?"',f'src="{f}?v={mark(os.path.normpath(B+"/"+f))}"',page)
for f,_ in json.loads(re.search(r'/\*FILES\*/(.*?)/\*END\*/',page)[1]).values():
    f,v=f.split('?v=');assert mark(os.path.normpath(B+'/'+f))==v,f'{f} is not the one the desktop was built with: build it again'
wr(B+'/index.html',page);print('made',A,'and',B,'from',now)
# ---- on to the website: the folder docs/ of the branch ios-port ----
os.chdir(ROOT);git=lambda *a,**k: subprocess.run(('git',)+a,check=True,capture_output=True,text=True,**k).stdout.strip()
git('fetch','-q','origin','ios-port:refs/remotes/origin/ios-port');base=git('rev-parse','origin/ios-port');E={'env':dict(os.environ,GIT_INDEX_FILE=tempfile.mktemp())}
git('read-tree',base,**E)
for d,to in((A,'docs/mobile/test'),(B,'docs/pc/test')):
    for f in git('ls-files',to,**E).split(): git('update-index','--force-remove',f,**E)
    for f in sorted(os.listdir(d)): git('update-index','--add','--cacheinfo','100644,'+git('hash-object','-w',d+'/'+f)+f',{to}/{f}',**E)
c=git('commit-tree',git('write-tree',**E),'-p',base,'-m','Test pages: '+git('rev-parse','--short','HEAD')+(' and changes that are not committed' if git('status','--porcelain') else '')+('\n\n'+os.environ['TRAILER'] if os.environ.get('TRAILER') else ''));os.remove(E['env']['GIT_INDEX_FILE'])
print(git('diff','--stat',base,c));assert not [f for f in git('diff','--name-only',base,c).split() if not f.startswith(('docs/mobile/test/','docs/pc/test/'))],'other files would change'
if push: git('push','-q','origin',c+':refs/heads/ios-port');print('on the website in a minute or two')
else: print('not pushed')
