#!/bin/bash

set -euo pipefail

# Interactive undo helper for the working tree, index, or last commit.
# With paths, it restores or unstages the specified files; without paths
# it steps through cleanup options for the repository state.
#
# Usage:
#   git undo [<file>...]

# cd to the directory from which the script was called.
# Otherwise, git aliases that run an external command are executed
# from the repository root.
cd "${GIT_PREFIX:-.}"

if [ $# -ge 1 ]; then
    # Use the basename of the first argument for quick status checks.
    set +e
    fname="$(basename "$1" 2>/dev/null)"
    set -e

    if [ -z "$fname" ]; then
        echo "Usage: git undo [<file>...]" >&2
        exit 1
    fi

    git_status="$(git status "$@")"
    if [[ "$git_status" =~ nothing\ to\ commit ]]; then
        git status
        echo
        echo "The specified file(s) are neither modified nor staged."
        exit 0
    fi

    git status "$@"
    echo

    if git diff --name-only | grep -F --quiet -- "$fname"; then
        read -r -p "Restore the specified file(s) in the working tree? (y/n): " yn
        if [[ "$yn" =~ [yY] ]]; then
            git restore "$@"
            echo "The specified file(s) were successfully restored."
            exit 0
        fi
    else
        echo "The specified file(s) are not modified in the working tree."
    fi

    if git diff --staged --name-only | grep -F --quiet -- "$fname"; then
        read -r -p "Unstage the specified file(s) from the index? (y/n): " yn
        if [[ "$yn" =~ [yY] ]]; then
            git restore --staged "$@"
            echo "The specified file(s) were successfully unstaged."
            exit 0
        fi
    else
        echo "The specified file(s) are not staged in the index."
    fi

    exit 0
fi

git status
echo

git log HEAD -n 1 --pretty=format:"HEAD is at %h %s"
echo

# Remove untracked files, if any.
if [ "$(git rev-parse --show-toplevel)" != "$HOME" ] && \
   git clean -n :/ | grep -vq 'Would skip repository'; then
    read -r -p "Remove all untracked files? (y/n): " yn
    if [[ "$yn" =~ [yY] ]]; then
        git clean -f :/
        echo "All untracked files were successfully removed."
        exit 0
    fi
else
    echo "No untracked files found."
fi

# Restore working tree if there are changes.
if ! git diff --quiet --ignore-submodules HEAD --; then
    read -r -p "Restore the working tree? (y/n): " yn
    if [[ "$yn" =~ [yY] ]]; then
        git restore :/
        # old school: git reset --hard
        # (cannot do hard reset with paths)
        echo "The working tree was successfully restored."
        exit 0
    fi
else
    echo "No modified files found."
fi

# Unstage all staged files, if any.
if ! git diff --staged --quiet; then
    read -r -p "Unstage all files? (y/n): " yn
    if [[ "$yn" =~ [yY] ]]; then
        git restore --staged :/
        # old school: git reset [--mixed] [-- <path>]
        # (if <mode> is omitted, defaults to --mixed)
        echo "All staged files were successfully unstaged."
        exit 0
    fi
else
    echo "No staged files found."
fi

# And finally, revert the last commit, but keep the changes staged.
read -r -p "Undo the last commit? (y/n): " yn
if [[ "$yn" =~ [yY] ]]; then
    git reset --soft HEAD^
    git log HEAD -n 1 --pretty=format:"HEAD is now at %h %s"
    # (cannot do soft reset with paths)
    echo "Reverted the last commit, but kept the changes staged."
    exit 0
fi
