#!/bin/bash

set -euo pipefail

# Squash all commits on the current branch down to a single commit
# based on the merge-base with a target branch, then rebase onto it.
#
# Usage:
#   git squash [<branch> [<message>]]
# Defaults:
#   branch  = master
#   message = message from the first commit being squashed

if [ $# -gt 2 ]; then
    echo "Usage: git squash [<branch> [<message>]]" >&2
    exit 1
fi

CURRENT_BRANCH=$(git branch --show-current)

if [ -z "$CURRENT_BRANCH" ]; then
    echo "Detached HEAD; switch to a branch before squashing." >&2
    exit 1
fi

if ! git diff --quiet --ignore-submodules HEAD --; then
    echo "Please commit or stash all changes before squashing." >&2
    exit 1
fi

REBASE_BRANCH=${1:-master}

# Find the shared base between the target branch and the current branch.
BASE_COMMIT=$(git merge-base "$REBASE_BRANCH" "$CURRENT_BRANCH")

# Record the current tip so we can roll back on failure.
LAST_COMMIT=$(git rev-parse "$CURRENT_BRANCH")

# Identify the first commit that will become part of the squash.
FIRST_COMMIT=$(git rev-list --ancestry-path "$BASE_COMMIT".."$LAST_COMMIT" | tail -1 || true)
if [ -z "$FIRST_COMMIT" ]; then
    echo "Nothing to squash; the branch matches $REBASE_BRANCH." >&2
    exit 0
fi

# Default to the first commit's message when none is provided.
COMMIT_MSG=$(git log -1 --format=%B "$FIRST_COMMIT")

# Move HEAD back to the base while keeping the diff staged.
git reset --soft "$BASE_COMMIT"

# Create the squashed commit, allowing an override message when supplied.
if [ $# -lt 2 ]; then
    if ! git commit --edit -m "$COMMIT_MSG"; then
        git reset --hard "$LAST_COMMIT"
        echo "Aborting squash due to commit error(s)." >&2
        exit 1
    fi
else
    if ! git commit -m "$2"; then
        git reset --hard "$LAST_COMMIT"
        echo "Aborting squash due to commit error(s)." >&2
        exit 1
    fi
fi

# Replay the squashed commit on top of the target branch.
git rebase "$REBASE_BRANCH"
