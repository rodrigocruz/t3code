#!/usr/bin/env bash
# Sync this fork with pingdotgg/t3code:
#   1. fast-forward `main` to upstream/main and push it to origin
#   2. rebase the customization branch (default: custom) onto main
#   3. if that branch tracks a remote branch, push it with --force-with-lease
# Usage: scripts/sync-upstream.sh [branch]
set -euo pipefail

branch="${1:-custom}"
cd "$(git rev-parse --show-toplevel)"

if ! git remote get-url upstream >/dev/null 2>&1; then
  echo "error: no 'upstream' remote. Add it with:" >&2
  echo "  git remote add upstream https://github.com/pingdotgg/t3code.git" >&2
  exit 1
fi

if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "error: you have uncommitted changes. Commit or stash them first." >&2
  exit 1
fi

start="$(git branch --show-current)"

echo "==> Fetching upstream"
git fetch upstream main

behind="$(git rev-list --count main..upstream/main)"
if [ "$behind" -eq 0 ]; then
  echo "==> main is already up to date with upstream"
else
  echo "==> Fast-forwarding main by $behind commit(s)"
  git switch --quiet main
  git merge --ff-only upstream/main
  git push origin main
fi

echo "==> Rebasing $branch onto main"
git switch --quiet "$branch"
if ! git rebase main; then
  echo >&2
  echo "Rebase stopped on a conflict. Fix the files, then run:" >&2
  echo "  git add <files> && git rebase --continue" >&2
  echo "Or undo the rebase with: git rebase --abort" >&2
  exit 1
fi

if git rev-parse --abbrev-ref "$branch@{upstream}" >/dev/null 2>&1; then
  echo "==> Pushing $branch"
  git push --force-with-lease origin "$branch"
fi

if [ -n "$start" ] && [ "$start" != "$branch" ]; then
  git switch --quiet "$start"
fi

echo "==> Done. Reinstall dependencies if the lockfile changed: vp i"
