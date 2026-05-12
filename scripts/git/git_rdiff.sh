#!/bin/bash

set -euo pipefail

# Compare the actual line-level changes between two commit ranges.
# This surfaces textual differences rather than commit metadata.
#
# Usage:
#   git rdiff <range1> <range2>
#   git rdiff branch1~..branch1 branch2~..branch2

if [ $# -ne 2 ]; then
    echo "Usage: git rdiff <range1> <range2>" >&2
    exit 1
fi

# Validate ranges before running the heavier diffs.
git range-diff "$1" "$2" >/dev/null

# -M detects renames, -U0 trims context, grep keeps only +/- hunks.
diff <(git diff -M -U0 "$1" | grep '^[+-]') \
     <(git diff -M -U0 "$2" | grep '^[+-]') \
     | less
