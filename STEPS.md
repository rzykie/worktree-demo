# Worktree demo - steps

A self-contained demo of how `git worktree` works under the hood: commit on two worktrees, peek at the plumbing that keeps them isolated, then cherry-pick one commit into `main`.

**First:** run `./setup.sh` (creates a clean repo at `~/wt-demo`). Re-run it any time to reset.

Two terminal panes side by side is nice. Keep this file open as your script.

---

## Step 1 - where we start
```bash
cd ~/wt-demo
git worktree list      # one entry: the main working tree
ls                     # only notes.txt
```

## Step 2 - add a worktree and commit in it
```bash
git worktree add ../wt-demo-feature-a -b feature-a
cd ../wt-demo-feature-a
echo "hello from worktree A" > a.txt
git add -A && git commit -m "feature-a: add a.txt"
```

## Step 3 - how it works: look at the plumbing
```bash
cat .git                         # a POINTER file, not a folder:
                                 #   gitdir: ~/wt-demo/.git/worktrees/wt-demo-feature-a
git rev-parse --git-dir          # this worktree's PRIVATE gitdir (its own HEAD + index)
git rev-parse --git-common-dir   # the ONE shared repo (objects + refs), same for every worktree
```
Say: *"There is still only one repository. A worktree's `.git` is just a pointer. What's private to this worktree is its working files, its HEAD, and its index. The object store and the branches are shared. That is the whole mechanism: an isolated checkout over one shared history."*

## Step 4 - a second worktree, another commit
```bash
git worktree add ../wt-demo-feature-b -b feature-b
cd ../wt-demo-feature-b
echo "hello from worktree B" > b.txt
git add -A && git commit -m "feature-b: add b.txt"
```

## Step 5 - shared history, but one branch per worktree
```bash
git worktree list                     # three working trees, three branches
git log --all --oneline --graph       # all three commits live in the same history
git worktree add ../dupe feature-a    # FAILS: "feature-a is already checked out"
```
Say: *"One object store, so every commit is visible from every worktree. But git locks a branch to a single worktree, so two HEADs can never fight over the same branch."*

## Step 6 - cherry-pick a worktree's commit into main
```bash
cd ~/wt-demo                 # the main working tree, on main
git cherry-pick feature-a    # feature-a's commit, made in another folder, replays here
ls                           # a.txt is here now; b.txt is not
```
Say: *"Because the history is shared, the commit I made over in worktree A is a normal commit. From main I cherry-pick it in, and leave feature-b alone."*

## Step 7 - clean up
```bash
git worktree remove ../wt-demo-feature-a
git worktree remove ../wt-demo-feature-b
git worktree list
```

---

## Reset
Re-run `./setup.sh` for a clean slate.

## How it works (the mechanics)
- **One repository, many working directories.** There is a single object store (`.git/objects`) and one set of refs. Every worktree shares them.
- **Private to each worktree:** its working files, its `HEAD`, and its index (staging area). These live in `.git/worktrees/<name>/` inside the main repo. `git rev-parse --git-dir` prints this per-worktree path; `--git-common-dir` prints the shared one.
- **A linked worktree's `.git` is a file, not a folder.** It holds one line, `gitdir: <path to .git/worktrees/<name>>`. That pointer is the entire link.
- **Shared objects and refs** are why `git cherry-pick feature-a`, run from `main`, can pull in a commit that was made in another folder.
- **One branch per worktree:** git refuses to check out the same branch in two worktrees, so their HEADs never collide.
