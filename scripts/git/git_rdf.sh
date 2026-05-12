#!/bin/bash

set -euo pipefail

# Compare the names of files touched by two commit ranges.
# Unlike `git range-diff`, this highlights the resulting file-level
# changes rather than the commit metadata.
#
# Usage:
#   git rdf <range1> <range2>
#   git rdf branch1~..branch1 branch2~..branch2

if [ $# -ne 2 ]; then
    echo "Usage: git rdf <range1> <range2>" >&2
    exit 1
fi

# Let git validate the ranges first; any error aborts the script.
git range-diff "$1" "$2" >/dev/null

# -M detects renames, --name-only lists just the paths.
diff <(git diff -M --name-only "$1") \
     <(git diff -M --name-only "$2") \
     | less
