#!/usr/bin/env bash
set -euo pipefail

SRC="$HOME/Documents/x1_vault/drapej"
REPO="$HOME/Documents/huxwell.github.io"
DEST="obs"

[ -d "$SRC" ] || { echo "missing $SRC"; exit 1; }
mkdir -p "$REPO/$DEST"
rsync -a --delete --exclude='.*' "$SRC/" "$REPO/$DEST/"

cd "$REPO"
git add -A "$DEST"
git diff --cached --quiet && exit 0
git commit -m "notes sync $(date +%F)"
git pull --rebase --autostash -q
git push -q
