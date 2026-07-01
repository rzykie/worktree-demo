# Worktree demo

A tiny, resettable git demo for teaching how `git worktree` works: make a commit on two worktrees, then cherry-pick one into `main`.

Pure git, no dependencies, runs offline.

## Use it
```bash
./setup.sh          # creates a fresh demo repo at ~/wt-demo (re-run any time to reset)
cd ~/wt-demo
# then follow STEPS.md
```

## What it shows
A worktree is just a branch checked out in its own folder, sharing one `.git`. So its commits are normal commits you can move around. That is why `git cherry-pick feature-a`, run from `main`, pulls in work done over in another folder.

See `STEPS.md` for the 6-step walkthrough.
