#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
. lib/slug.sh
actual=$(slugify 'Hello World')
if [[ "$actual" != hello-world ]]; then
  printf 'test_slug: expected hello-world; got %s\n' "$actual" >&2
  exit 1
fi
printf 'test_slug passed\n'
