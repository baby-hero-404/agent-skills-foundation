#!/usr/bin/env bash
echo "check 1 (format): ok"
echo "check 2 (schema): FAIL missing required field 'id'" >&2
exit 1
