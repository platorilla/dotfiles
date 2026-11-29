---
name: ship-upstream
description: Commit this Checkout's changes in the upstream repo (ginolatorilla/dotfiles), push them, then sync this fork.
disable-model-invocation: true
---

# Ship upstream

This Checkout is a fork. Its git config signs each commit here with the work identity (the `includeIf` rule for `git@github.com:platorilla/**` in `~/.gitconfig`). A commit that must reach upstream is therefore wrong here. Make such commits in the upstream Checkout, `~/github.com/ginolatorilla/dotfiles`, which has the personal identity. This Checkout holds uncommitted edits until Step 3. It also holds **local-only commits**: commits that stay in this fork and never go upstream or to `origin`, such as the commit of this skill. Find them with `git log origin/main..HEAD` before Step 3.

## Step 1: Edit

Edit files in this Checkout with the user. Run `git commit` here only for a local-only commit, and only when the user asks. Stop at Step 2 when the user says the work is done.

Done when: `git status` here lists every change that must ship, and the user confirms it.

## Step 2: Commit and push upstream

1. In the upstream Checkout, confirm `git status` is clean and the branch is `main`. Run `git pull --ff-only`. If either fails, stop and report.
2. Confirm `git config user.email` there is not a work address. If it is, stop and report.
3. Transfer the changes: `git -C <this Checkout> diff HEAD | git -C <upstream> apply`. Add untracked files with `cp`. Keep the paths the same.
4. Follow the commit rules in `AGENTS.md`: subject and body only, no attribution trailer. Search the staged diff for Private names and absolute home paths first.
5. Commit in the upstream Checkout. Split unrelated changes into separate commits.
6. Push: `git push origin main` in the upstream Checkout.

Done when: `git status -sb` upstream shows `main...origin/main` with no ahead count, and `git log -1 --format='%an <%ae>'` shows the personal identity.

## Step 3: Sync this fork

1. `gh repo sync platorilla/dotfiles --branch main`. The local-only commits are not on `origin`, so this sync does not see them.
2. If the sync fails because the fork has commits that upstream does not have, show them with `git log` and ask the user before you use `--force`. `--force` is a hard reset of the fork.
3. In this Checkout: `git fetch origin`. Run `git restore` on only the paths that Step 2 transferred. Their content is now upstream. If other changes remain, stop and ask the user.
4. `git pull --rebase`. This replays the local-only commits on top of the synced `main`. If a conflict occurs, stop and ask the user. Never push the local-only commits.

Done when: `git status -sb` here shows a clean tree. It is ahead of `origin/main` by exactly the number of local-only commits and not behind. `git log origin/main..HEAD` lists only the local-only commits.
