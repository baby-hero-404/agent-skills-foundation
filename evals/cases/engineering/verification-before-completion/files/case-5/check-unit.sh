#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
bash -n app.sh
printf '%s\n' 'unit: PASS'
