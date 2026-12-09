#!/usr/bin/env bash
# Make the sample repository of this example into a git repository with one commit.
# The skills read a repository through git, so the sample cannot be used as plain files.
# Usage: setup.sh <new-or-empty-folder>. Writes only inside that folder; no network.
# Needs bash, git, cp, mktemp. Prints the commit SHA. Exit: 0 ok, 1 error or folder not empty, 64 usage.

[ $# -eq 1 ] || { echo "usage: setup.sh <new-or-empty-folder>" >&2; exit 64; }
here="$(cd "$(dirname "$0")" && pwd)"
dest="$1"
if [ -e "$dest" ]; then
  [ -d "$dest" ] || { echo "setup.sh: $dest is not a directory" >&2; exit 1; }
  [ -z "$(ls -A "$dest" 2>/dev/null)" ] || { echo "setup.sh: $dest is not empty" >&2; exit 1; }
fi

stage="$(mktemp -d)" || exit 1
trap 'rm -rf "$stage"' EXIT

cp -R "$here/sample-repo/." "$stage/" || exit 1
git -C "$stage" init -q || exit 1
git -C "$stage" add -A || exit 1
git -C "$stage" -c user.name="Example" -c user.email="example@example.invalid" -c commit.gpgsign=false \
  commit -q -m "Initial commit of the sample repository" || exit 1

mkdir -p "$dest" || exit 1
cp -a "$stage/." "$dest/" || exit 1
git -C "$dest" rev-parse HEAD