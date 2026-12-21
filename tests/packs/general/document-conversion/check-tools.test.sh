#!/usr/bin/env bash
# Tests of packs/general/document-conversion/scripts/check-tools.sh: success and failure paths.
# Run: bash check-tools.test.sh. Works only in a temporary folder with fake tools on PATH; needs bash.

S="$(cd "$(dirname "$0")/../../../.." && pwd)/packs/general/document-conversion/scripts/check-tools.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
B="$T/bin"; mkdir -p "$B"
fake() { printf '#!%s\n%s\n' "$BASH" "$2" > "$B/$1"; chmod +x "$B/$1"; }
run() { PATH="$B" "$BASH" "$S" "$@" 2>&1; }

fake python3 'echo "Python 3.12.3"'
fake pandoc 'echo "pandoc 3.14"; echo "Features: +server +lua"'
fake typst 'echo "typst 0.15.1 (9dfd3a08)"'
for p in pdftotext pdfinfo pdffonts; do fake "$p" "echo \"$p version 24.02.0\" >&2"; done
fake uv 'case "$*" in *--version*) echo "uv 0.12.5";; *--check*) echo "openpyxl 3.1.5";; *) exit 9;; esac'
fake fc-list 'printf "%s\n" "DejaVu Sans,DejaVu Sans Condensed" "Unifont\\-JP" "DejaVu Sans"'

out="$(run all)"; code=$?
t "all tools present: exit 0" '[ $code -eq 0 ]'
t "pandoc 3.14 is newer than 3.8.3 (numeric, not text, comparison)" 'grep -qx "ok pandoc 3.14" <<<"$out"'
t "reports every tool once" '[ "$(grep -c "^ok " <<<"$out")" -eq 8 ]'
t "openpyxl version comes from xlsx-convert.py --check through uv" 'grep -qx "ok openpyxl 3.1.5" <<<"$out"'
t "Poppler version read from stderr" 'grep -qx "ok pdftotext 24.02.0" <<<"$out"'
t "fonts listed once, first family name, escapes removed" '[ "$(grep -c "^font DejaVu Sans$" <<<"$out")" -eq 1 ] && grep -qx "font Unifont-JP" <<<"$out"'

out="$(run pdf-to-md)"; code=$?
t "a direction checks only its own tools" '[ $code -eq 0 ] && ! grep -q pandoc <<<"$out" && grep -qx "ok pdfinfo 24.02.0" <<<"$out"'

fake pandoc 'echo "pandoc 3.1.3"'
out="$(run docx-to-md)"; code=$?
t "old pandoc: exit 1 with found and needed version" '[ $code -eq 1 ] && grep -qx "old pandoc 3.1.3 need >=3.8.3" <<<"$out"'
fake pandoc 'echo "pandoc 3.10"'
out="$(run docx-to-md)"; code=$?
t "pandoc 3.10 is accepted" '[ $code -eq 0 ] && grep -qx "ok pandoc 3.10" <<<"$out"'
fake pandoc 'echo "pandoc"'
out="$(run md-to-docx)"; code=$?
t "unreadable version counts as too old" '[ $code -eq 1 ] && grep -q "^old pandoc unknown" <<<"$out"'

rm "$B/typst"
out="$(run md-to-pdf)"; code=$?
t "missing typst: exit 1 with requirement" '[ $code -eq 1 ] && grep -qx "missing typst need >=0.15.1" <<<"$out"'
fake typst 'echo "typst 0.15.1"'

rm "$B/fc-list"
fake pandoc 'echo "pandoc 3.14"'
out="$(run md-to-pdf)"; code=$?
t "no fc-list: skip the font list, not an error" '[ $code -eq 0 ] && grep -qx "skip fonts: fc-list not found" <<<"$out"'

fake uv 'case "$*" in *--version*) echo "uv 0.12.5";; *) echo "error: Failed to download openpyxl==3.1.5 (offline)" >&2; exit 2;; esac'
out="$(run md-to-xlsx)"; code=$?
t "openpyxl not in the uv cache: exit 1" '[ $code -eq 1 ] && grep -q "^missing openpyxl need ==3.1.5" <<<"$out"'
rm "$B/uv"
out="$(run xlsx-to-md)"; code=$?
t "no uv: uv and openpyxl both reported missing" '[ $code -eq 1 ] && grep -qx "missing uv need any version" <<<"$out" && grep -q "^missing openpyxl" <<<"$out"'

out="$(run)"; code=$?
t "no argument is a usage error (exit 64)" '[ $code -eq 64 ] && grep -q usage <<<"$out"'
out="$(run docx-to-pdf)"; code=$?
t "unknown direction is a usage error (exit 64)" '[ $code -eq 64 ] && grep -q "md-to-pdf" <<<"$out"'

echo "check-tools.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
