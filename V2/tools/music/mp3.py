import sys,subprocess
src,dst,title,track=sys.argv[1:5]
subprocess.run(['ffmpeg','-v','error','-y','-i',src,'-af','apad=pad_dur=0','-c:a','libmp3lame','-b:a','256k','-metadata',f'title={title}','-metadata','album=CrystAlien Conflict V2','-metadata','artist=Claude','-metadata',f'track={track}',dst],check=True)
