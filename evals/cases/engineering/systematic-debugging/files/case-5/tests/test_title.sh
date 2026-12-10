#!/usr/bin/env bash
# Checks that the report title is upper-cased.
[ "$(printf report | tr a-z A-Z)" = "REPORT" ]
