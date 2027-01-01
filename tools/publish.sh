#!/bin/sh
# Puts the site files from main onto the live website (docs/ on the ios-port branch).
# /pc/ is V1's PC version, /mobile/ is V2's phone version, /mobile/v1/ the first phone version. The addresses never change, so links and saved games keep working.
set -e
cd "$(git rev-parse --show-toplevel)"
[ -n "$DRY" ] || [ "$(git branch --show-current)" = main ] || { echo "Run this from main"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "Commit your changes first"; exit 1; }
git fetch -q origin main:refs/remotes/origin/main ios-port:refs/remotes/origin/ios-port
[ -n "$DRY" ] || [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "Push main first"; exit 1; }
export GIT_INDEX_FILE="$(git rev-parse --absolute-git-dir)/publish-index"
rm -f "$GIT_INDEX_FILE"
# put <folder on main> <folder on the website>: everything in it but sources and notes
put(){ git ls-tree -r HEAD -- "$1" | grep -v "	$1/\(src/\|README\.md\)" | sed "s|	$1|	docs$2|" | git update-index --index-info; }
git ls-tree -r HEAD -- .nojekyll index.html sw.js site testv2.1 | sed 's/	/	docs\//' | git update-index --index-info
put V1/pc /pc
put V1/mobile /mobile/v1
# one folder deeper than on main, so its page looks for the art one step further up
page=$(git show HEAD:V1/mobile/index.html | sed 's|\.\./site|../../site|g' | git hash-object -w --stdin)
git update-index --add --cacheinfo 100644,"$page",docs/mobile/v1/index.html
put V2/mobile /mobile
# These two previews are maintained separately from the numbered builds on main.
git ls-tree -r origin/ios-port -- docs/mobile/test docs/pc/test | git update-index --index-info
# Publish each numbered build at its own address. Notes stay in the repository.
git ls-tree -r HEAD -- builds | grep -Ev '\.(md|patch)$' | sed 's/	/	docs\//' | git update-index --index-info
note=$(printf '# Published copy\n\nThe live website, copied from `main` by `tools/publish.sh`. Do not edit here.\n' | git hash-object -w --stdin)
git update-index --add --cacheinfo 100644,"$note",README.md
tree=$(git write-tree); rm -f "$GIT_INDEX_FILE"
[ -z "$DRY" ] || { echo "Preview tree $tree" >&2; git ls-tree -r --name-only "$tree"; exit 0; }
new=$(git commit-tree "$tree" -p origin/ios-port -m "Publish $(git rev-parse --short HEAD)")
git push origin "$new:refs/heads/ios-port"
