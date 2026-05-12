#!/bin/bash

set -euo pipefail

# Pull the target ref and synchronize submodules recursively.

git pull "$@"
git submodule sync --recursive
git submodule update --init --recursive
