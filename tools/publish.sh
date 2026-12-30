#!/bin/sh
# Puts the site files from main onto the live website (docs/ on the ios-port branch).
# /pc/ and /mobile/ are V2, one game for both; /pc/v1/ and /mobile/v1/ are the versions before it. The addresses never change, so links and saved games keep working.
# The test pages (testpage.py) are gone afterwards, until the next one is made.
set -e
cd "$(git rev-parse --show-toplevel)"
[ "$(git branch --show-current)" = main ] || { echo "Run this from main"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "Commit your changes first"; exit 1; }
git fetch -q origin main:refs/remotes/origin/main ios-port:refs/remotes/origin/ios-port
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "Push main first"; exit 1; }
export GIT_INDEX_FILE="$(git rev-parse --absolute-git-dir)/publish-index"
rm -f "$GIT_INDEX_FILE"
# put <folder on main> <folder on the website>: everything in it but sources and notes
put(){ git ls-tree -r HEAD -- "$1" | grep -v "	$1/\(src/\|README\.md\)" | sed "s|	$1|	docs$2|" | git update-index --index-info; }
git ls-tree -r HEAD -- .nojekyll index.html sw.js site | sed 's/	/	docs\//' | git update-index --index-info
put V1/mobile /mobile/v1
put V1/pc /pc/v1
# one folder deeper than on main, so their pages look for the art one step further up
page=$(git show HEAD:V1/mobile/index.html | sed 's|\.\./site|../../site|g' | git hash-object -w --stdin)
git update-index --add --cacheinfo 100644,"$page",docs/mobile/v1/index.html
# Ruffle keeps the save of V1 on PC under its address, which was /pc/ until V2 took that over: what was reached there comes along once
move='<script>(function(){try{var a=location.hostname+location.pathname,n=a.slice(0,a.lastIndexOf("/")+1)+"game.swf/legocrystalien",o=n.replace("v1/","");if(!localStorage[n])if(localStorage[o])localStorage[n]=localStorage[o]}catch(e){}})()</script>'
page=$(git show HEAD:V1/pc/index.html | sed 's|\.\./site|../../site|g' | awk -v m="$move" '/<script/&&!d{print m;d=1}1' | git hash-object -w --stdin)
git update-index --add --cacheinfo 100644,"$page",docs/pc/v1/index.html
put V2/mobile /mobile
put V2/pc /pc
# both games have to come from the same sources, or a phone and a desktop cannot play each other
for f in V2/mobile/play V2/pc; do git show HEAD:$f/game.bin | head -c 400000 | grep -ao '"rules": *"[0-9a-f]*"' | head -1; done | sort -u | wc -l | grep -qx ' *1' || { echo "The phone's and the desktop's game were not built from the same sources: build both again"; exit 1; }
note=$(printf '# Published copy\n\nThe live website, copied from `main` by `tools/publish.sh`. Do not edit here.\n' | git hash-object -w --stdin)
git update-index --add --cacheinfo 100644,"$note",README.md
tree=$(git write-tree); rm -f "$GIT_INDEX_FILE"
[ -z "$DRY" ] || { git ls-tree -r --name-only "$tree"; exit 0; }
new=$(git commit-tree "$tree" -p origin/ios-port -m "Publish $(git rev-parse --short HEAD)")
git push origin "$new:refs/heads/ios-port"
