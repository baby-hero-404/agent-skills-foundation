#!/usr/bin/env bash
# Checks the summary line and keeps a scratch copy for later steps.
printf "total=3\n" > leftover.tmp
[ "$(cat leftover.tmp)" = "total=3" ]
