#!/bin/bash

set -euo pipefail

# List every tracked file for the specified ref (defaults to HEAD).
#
# Usage:
#   git ls [<ref>]

case $# in
    0)
        git ls-tree --full-tree -r --name-only HEAD
        ;;
    1)
        git ls-tree --full-tree -r --name-only "$1"
        ;;
    *)
        echo "Usage: git ls [<ref>]" >&2
        exit 1
        ;;
esac
