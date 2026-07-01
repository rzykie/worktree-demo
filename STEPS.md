# Worktree demo - steps

A self-contained demo of how `git worktree` works under the hood: commit on two worktrees, peek at the plumbing, cherry-pick one commit into `main`, then hit the failure modes git guards against.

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
`cat .git` prints one `gitdir:` line, not a folder - the worktree's `.git` is just a pointer. `--git-dir` resolves to this worktree's private HEAD and index under `.git/worktrees/<name>/`; `--git-common-dir` resolves to the one shared repo (objects and refs). Same repository, isolated checkout.

## Step 4 - a second worktree, another commit
```bash
git worktree add ../wt-demo-feature-b -b feature-b
cd ../wt-demo-feature-b
echo "hello from worktree B" > b.txt
git add -A && git commit -m "feature-b: add b.txt"
```

## Step 5 - shared history
```bash
git worktree list                     # three working trees, three branches
git log --all --oneline --graph       # all three commits live in the same history
```
`git log --all` lists all three commits from one place: one object store, so every commit is visible from every worktree.

## Step 6 - cherry-pick a worktree's commit into main
```bash
cd ~/wt-demo                 # the main working tree, on main
git cherry-pick feature-a    # feature-a's commit, made in another folder, replays here
ls                           # a.txt is here now; b.txt is not
```
`a.txt` is now on `main` and `b.txt` is not. The commit made over in worktree A is a normal commit in the shared history, so cherry-pick replays it here and leaves feature-b untouched.

## Step 7 - where it errors (the gotchas)
```bash
# 1. A branch can only be checked out in one worktree at a time
git worktree add ../dupe feature-a
#   -> fatal: 'feature-a' is already checked out at '.../wt-demo-feature-a'

# 2. Git will not remove a worktree that has uncommitted work
cd ../wt-demo-feature-b && echo "wip" >> b.txt && cd ~/wt-demo
git worktree remove ../wt-demo-feature-b
#   -> fatal: '.../wt-demo-feature-b' contains modified or untracked files, use --force to delete it

# 3. Delete the folder by hand and the registry goes stale until you prune
rm -rf ../wt-demo-feature-b
git worktree list        # feature-b is still listed, now marked "prunable"
git worktree prune       # git drops the dead record
git worktree list        # gone
```
Each command fails on purpose: git locks a branch to one worktree, refuses to delete uncommitted work, and leaves a hand-deleted worktree marked `prunable` until `git worktree prune` clears it. That housekeeping, plus the DB and Redis each worktree needs, is what wti automates so a fleet of agents never leaves junk behind.

## Step 8 - clean up
```bash
git worktree remove ../wt-demo-feature-a
git worktree list        # back to one
```

---

## Reset
Re-run `./setup.sh` for a clean slate.

## How it works (the mechanics)
- **One repository, many working directories.** There is a single object store (`.git/objects`) and one set of refs. Every worktree shares them.
- **Private to each worktree:** its working files, its `HEAD`, and its index. These live in `.git/worktrees/<name>/` inside the main repo. `git rev-parse --git-dir` prints this per-worktree path; `--git-common-dir` prints the shared one.
- **A linked worktree's `.git` is a file, not a folder.** It holds one line, `gitdir: <path to .git/worktrees/<name>>`. That pointer is the entire link.
- **Shared objects and refs** are why `git cherry-pick feature-a`, run from `main`, pulls in a commit made in another folder.
- **Where it errors:** one branch per worktree (git locks it); no removing a dirty worktree without `--force`; and a hand-deleted worktree lingers in the registry as `prunable` until `git worktree prune`.
