# Worktree demo

A tiny, resettable git demo of how `git worktree` works under the hood: commit on two worktrees, peek at the plumbing, cherry-pick one commit into `main`, then hit the failure modes git guards against.

Pure git, no dependencies, runs offline.

## Use it
```bash
./setup.sh          # creates a fresh demo repo at ~/wt-demo (re-run any time to reset)
cd ~/wt-demo
# then follow STEPS.md
```

## How it works
Every worktree shares one repository: one object store, one set of branches. What is private to each worktree is only its working files, its `HEAD`, and its index (kept in `.git/worktrees/<name>/`). A linked worktree's `.git` is a pointer file, not a copy of the repo (`git rev-parse --git-dir` shows the private path, `--git-common-dir` the shared one). Because history is shared, a commit made in one worktree is a normal commit, which is why `git cherry-pick feature-a`, run from `main`, pulls in work done in another folder. And git locks a branch to one worktree at a time, so two HEADs never collide.

See `STEPS.md` for the walkthrough. It peeks at the plumbing and shows where worktrees error (branch lock, dirty remove, and the `rm -rf` then `prune` gotcha).
