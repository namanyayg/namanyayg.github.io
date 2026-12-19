#!/usr/bin/env bash
# Build dist and publish it to gh-pages as a fast-forward commit on top of the branch's existing history.
# No force pushes, no subtree split. Usage: ./deploy.sh ["commit message"]
set -euo pipefail
cd "$(dirname "$0")"
eval "$(fnm env)" && fnm use 10.24.1 >/dev/null
NODE_OPTIONS="" node build/build.js | grep -E "Build complete|ERROR" || true
git add -A dist && git diff --cached --quiet || git commit -q -m "${1:-Build dist}"
git fetch -q origin gh-pages
TREE=$(git rev-parse HEAD:dist)
REMOTE=$(git rev-parse origin/gh-pages)
if [ "$(git rev-parse 'origin/gh-pages^{tree}')" = "$TREE" ]; then echo "gh-pages already matches dist"; exit 0; fi
NEW=$(git commit-tree "$TREE" -p "$REMOTE" -m "Deploy site from master $(git rev-parse --short HEAD)${1:+: $1}")
git push origin "${NEW}:refs/heads/gh-pages"
echo "deployed $NEW -> gh-pages"
