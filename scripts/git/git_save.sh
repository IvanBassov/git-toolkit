#!/bin/bash

set -euo pipefail

# Commit all tracked changes with an optional custom message.
#
# Usage:
#   git save [<message>]
# Defaults:
#   message = "Saving my work, just in case"

case $# in
    0)
        git commit -am "Saving my work, just in case"
        ;;
    1)
        git commit -am "$1"
        ;;
    *)
        echo "Usage: git save [<message>]" >&2
        exit 1
        ;;
esac
