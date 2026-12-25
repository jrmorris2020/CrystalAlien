#!/bin/sh
# Puts the site files from main onto the live website (docs/ on the ios-port branch).
# The live site serves V1 at its old addresses, /pc/ and /mobile/, so links and saved games keep working.
set -e
cd "$(git rev-parse --show-toplevel)"
[ "$(git branch --show-current)" = main ] || { echo "Run this from main"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "Commit your changes first"; exit 1; }
git fetch -q origin main:refs/remotes/origin/main ios-port:refs/remotes/origin/ios-port
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "Push main first"; exit 1; }
export GIT_INDEX_FILE="$(git rev-parse --absolute-git-dir)/publish-index"
rm -f "$GIT_INDEX_FILE"
git ls-tree -r HEAD -- .nojekyll index.html sw.js site V1 | grep -v '	V1/\(pc\|mobile\)/src/' | sed 's/	V1\//	/;s/	/	docs\//' | git update-index --index-info
note=$(printf '# Published copy\n\nThe live website, copied from `main` by `tools/publish.sh`. Do not edit here.\n' | git hash-object -w --stdin)
git update-index --add --cacheinfo 100644,"$note",README.md
tree=$(git write-tree); rm -f "$GIT_INDEX_FILE"
new=$(git commit-tree "$tree" -p origin/ios-port -m "Publish $(git rev-parse --short HEAD)")
git push origin "$new:refs/heads/ios-port"
