#!/bin/bash

set -euo pipefail

# Force-sync the target branch and refresh all submodules recursively.

git fpull "$@"
git submodule sync --recursive
git submodule update --init --recursive
