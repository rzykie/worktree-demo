#!/usr/bin/env bash
# worktree-demo/setup.sh
# Creates a fresh, self-contained git repo for the worktree demo.
# Safe to re-run: it wipes the previous demo (repo + its sibling worktrees) first.
# Usage: ./setup.sh [target-dir]   (default: ~/wt-demo)
set -euo pipefail

ROOT="${1:-$HOME/wt-demo}"
A="${ROOT}-feature-a"
B="${ROOT}-feature-b"

# clean any previous run (the repo and the two sibling worktrees)
rm -rf "$ROOT" "$A" "$B"

mkdir -p "$ROOT"
cd "$ROOT"
git init -q -b main
printf "Mugna worktree demo\n" > notes.txt
git add -A
git -c user.name="Demo" -c user.email="demo@mugna.dev" commit -qm "init: base repo on main"

echo "Fresh demo repo ready:"
echo "  repo:      $ROOT   (branch: main)"
echo "  worktrees: $A"
echo "             $B      (both created live during the demo)"
echo
echo "Next: cd \"$ROOT\"  and walk STEPS.md"
