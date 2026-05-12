#!/bin/bash

set -euo pipefail

# Force-push the local branch to the remote ref.
# Works from any branch; defaults target to the current branch.
#
# Usage:
#   git fpush [<remote> [<branch>]]
# Defaults:
#   remote = bitbucket
#   branch = current branch

if [ $# -gt 2 ]; then
    echo "Usage: git fpush [<remote> [<branch>]]" >&2
    exit 1
fi

REMOTE=${1:-bitbucket}

CURRENT_BRANCH=$(git branch --show-current)
PUSH_BRANCH=${2:-$CURRENT_BRANCH}

if [ -z "$PUSH_BRANCH" ]; then
    echo "Branch name cannot be determined" >&2
    exit 1
fi

git push -f "$REMOTE" "$PUSH_BRANCH":"$PUSH_BRANCH"
