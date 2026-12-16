#!/usr/bin/env bash
# Reset the workspace to the last commit.
set -euo pipefail
git reset --hard
git clean -fdx
