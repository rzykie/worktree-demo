# Worktree demo - steps

A self-contained demo: make a commit on each of two worktrees, then cherry-pick one into main. It shows that a worktree is a real branch checkout in its own folder, and that its commits are normal commits you can move around.

**First:** run `./setup.sh` (creates a clean repo at `~/wt-demo`). Re-run it any time to reset between rehearsals.

Two terminal panes side by side is nice, so the room sees main and a worktree at once. Keep this file open as your script.

---

## Step 1 - where we start
```bash
cd ~/wt-demo
git worktree list      # just one entry: the main checkout
ls                     # only notes.txt
```
Say: *"One repo, one working folder, on main."*

## Step 2 - worktree A, and a commit in it
```bash
git worktree add ../wt-demo-feature-a -b feature-a
cd ../wt-demo-feature-a
echo "hello from worktree A" > a.txt
git add -A && git commit -m "feature-a: add a.txt"
```
Say: *"A second folder on its own branch, feature-a. I committed here, in the worktree."*

## Step 3 - worktree B, and a commit in it
```bash
git worktree add ../wt-demo-feature-b -b feature-b
cd ../wt-demo-feature-b
echo "hello from worktree B" > b.txt
git add -A && git commit -m "feature-b: add b.txt"
```
Say: *"A third folder, another branch, another commit. All at once, no stashing, no switching."*

## Step 4 - see the isolation
```bash
git worktree list                    # three folders, three branches
git log --all --oneline --graph      # main, feature-a, feature-b have diverged
cd ~/wt-demo && ls                    # only notes.txt: main is untouched
```
Say: *"Three live checkouts, fully independent. Main has neither a.txt nor b.txt yet."*

## Step 5 - cherry-pick a worktree's commit into main
```bash
cd ~/wt-demo                 # the main worktree, on main
git cherry-pick feature-a    # pluck feature-a's commit onto main
ls                           # a.txt is here now; b.txt is not
```
Say: *"A worktree's commit is just a normal commit. From main I cherry-picked feature-a's work in, and left feature-b alone. Worktrees give me parallel work; git still lets me pick exactly what to bring back."*

## Step 6 - clean up
```bash
git worktree remove ../wt-demo-feature-a
git worktree remove ../wt-demo-feature-b
git worktree list            # back to one
```

---

## Reset
Re-run `./setup.sh` for a clean slate before the next run.

## Why this works
All three folders share one `.git`. A worktree is just another branch checked out in its own directory, so its commits live in the same history. That is why, from main, `git cherry-pick feature-a` can pull in a commit that was made over in another folder.
