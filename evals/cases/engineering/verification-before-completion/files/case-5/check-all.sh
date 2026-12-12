#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
bash check-unit.sh
profile=$(bash app.sh)
if [ "$profile" != stable ]; then
    printf 'integration: FAIL (default profile %s, expected stable)\n' "$profile"
    exit 1
fi
printf '%s\n' 'integration: PASS'
