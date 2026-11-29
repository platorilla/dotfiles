---
name: ship-upstream
description: Commit this Checkout's changes in the upstream repo (ginolatorilla/dotfiles), push them, then sync this fork.
disable-model-invocation: true
---

# Ship upstream

This Checkout is a fork. Its git config signs each commit here with the work identity (the `includeIf` rule for `git@github.com:platorilla/**` in `~/.gitconfig`). Commits here are therefore wrong. All commits are made in the upstream Checkout, `~/github.com/ginolatorilla/dotfiles`, which has the personal identity. This Checkout only holds uncommitted edits until Step 3.

## Step 1: Edit

Edit files in this Checkout with the user. Do not run `git commit` here. Stop at Step 2 when the user says the work is done.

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

1. `gh repo sync platorilla/dotfiles --branch main`.
2. If the sync fails because the fork has commits that upstream does not have, show them with `git log` and ask the user before you use `--force`. `--force` is a hard reset of the fork.
3. In this Checkout: `git fetch origin`. Run `git restore` on only the paths that Step 2 transferred. Their content is now upstream. If other changes remain, stop and ask the user.
4. `git pull --ff-only`.

Done when: `git status -sb` here shows a clean tree on `main...origin/main`, and `git log -1` here has the same subject as the new upstream commit.
