#!/usr/bin/env bash
# publish.sh - build the tracker and commit the HTML to the gh-pages branch, which GitHub Pages serves as is
# Copyright (c) 2026 The PureDarwin Project, SPDX-License-Identifier: MPL-2.0 OR BSD-2-Clause
#
# No CI: the book is built here and Pages only serves the files, at https://puredarwin.org/tracker/
# because the organisation site holds the puredarwin.org domain. Push the gh-pages branch afterwards.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
rev=$(git rev-parse --short HEAD)
[ -z "$(git status --porcelain)" ] || { echo "publish.sh: commit or stash your changes first"; exit 1; }

out=$(nix build --no-link --print-out-paths .#book)
pages=$(mktemp -d)
trap 'git worktree remove --force "$pages" 2>/dev/null || true' EXIT

if git show-ref --quiet refs/heads/gh-pages; then
  git worktree add -q "$pages" gh-pages
else
  git worktree add -q --detach "$pages"
  git -C "$pages" checkout -q --orphan gh-pages
  git -C "$pages" rm -rq --cached . 2>/dev/null || true
fi

# everything but .git is replaced by the new build, so pages that were removed go too
find "$pages" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -rL "$out"/. "$pages"/
chmod -R u+w "$pages"
# no Jekyll: serve the files as built
touch "$pages/.nojekyll"

git -C "$pages" add -A
if git -C "$pages" diff --cached --quiet; then
  echo "publish.sh: gh-pages already matches $rev"
else
  git -C "$pages" -c user.name="$(git config user.name || echo Vali0004)" \
    -c user.email="$(git config user.email || echo diorcheats.vali@gmail.com)" \
    commit -q -m "Publish the tracker at $rev"
  echo "publish.sh: gh-pages now has the tracker at $rev, push the gh-pages branch to publish it"
fi
