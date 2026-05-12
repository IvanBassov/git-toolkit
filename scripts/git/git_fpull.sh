#!/bin/bash

set -euo pipefail

# Force-fetch a branch and fast-forward it to the remote tip.
# If you run this outside the target branch, the branch ref is
# simply reset; if you run it inside the branch, the working tree
# is hard-reset after the fetch.
#
# Usage:
#   git fpull [<remote> [<branch>]]
# Defaults:
#   remote = bitbucket
#   branch = current branch

if [ $# -gt 2 ]; then
    echo "Usage: git fpull [<remote> [<branch>]]" >&2
    exit 1
fi

REMOTE=${1:-bitbucket}

CURRENT_BRANCH=$(git branch --show-current)
PULL_BRANCH=${2:-$CURRENT_BRANCH}

if [ -z "$PULL_BRANCH" ]; then
    echo "Branch name cannot be determined" >&2
    exit 1
fi

if [ -z "$CURRENT_BRANCH" ] || [ "$PULL_BRANCH" != "$CURRENT_BRANCH" ]; then
    git fetch "$REMOTE" "$PULL_BRANCH" &&
    git branch -f "$PULL_BRANCH" FETCH_HEAD &&
    git log "$PULL_BRANCH" -n 1 --pretty=format:"$PULL_BRANCH is now at %h %s"
else
    git fetch "$REMOTE" "$PULL_BRANCH" &&
    git reset --hard FETCH_HEAD
fi

# Refresh permissions for dotfiles when synchronizing the $HOME bare repo.
if [ "$(git rev-parse --show-toplevel)" = "$HOME" ]; then
    "$HOME/scripts/various/chmod600.sh"
fi
