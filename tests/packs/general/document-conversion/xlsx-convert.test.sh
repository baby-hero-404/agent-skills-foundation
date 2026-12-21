#!/usr/bin/env bash
# Tests of packs/general/document-conversion/scripts/xlsx-convert.py: success and failure paths.
# Run: bash xlsx-convert.test.sh. Works only in a temporary folder; needs bash and python3. Conversion tests need
# uv with openpyxl 3.1.5 in its cache and run `uv run --offline` (no download); without it they print SKIP.

S="$(cd "$(dirname "$0")/../../../.." && pwd)/packs/general/document-conversion/scripts/xlsx-convert.py"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0; skip=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
bare() { python3 -I -S "$S" "$@" 2>&1; }   # -S: no site-packages, so openpyxl is never importable

# --- paths that must work without openpyxl ---
out="$(bare)"; code=$?
t "no argument: usage (exit 64)" '[ $code -eq 64 ] && grep -q usage <<<"$out"'
out="$(bare to-md "$T/a.md" "$T/b.xlsx")"; code=$?
t "wrong extensions for the mode: usage (exit 64)" '[ $code -eq 64 ] && grep -q "to-md reads .xlsx/.xlsm and writes .md" <<<"$out"'
printf 'x' > "$T/exists.md"
touch "$T/exists.xlsx"
out="$(bare from-md "$T/in.md" "$T/exists.xlsx")"; code=$?
t "output exists without --force: exit 5, file untouched" '[ $code -eq 5 ] && [ ! -s "$T/exists.xlsx" ] && grep -q "exists" <<<"$out"'
out="$(bare from-md "$T/none.md" "$T/new.xlsx")"; code=$?
t "missing input: exit 4" '[ $code -eq 4 ] && grep -q "input not found" <<<"$out"'
out="$(bare from-md "$T/exists.md" "$T/nodir/new.xlsx")"; code=$?
t "missing output folder: exit 4" '[ $code -eq 4 ] && grep -q "output folder does not exist" <<<"$out"'
out="$(bare from-md "$T/exists.md" "$T/new.xlsx")"; code=$?
t "openpyxl missing: exit 3 naming check-tools.sh" '[ $code -eq 3 ] && grep -q "openpyxl is not installed; run check-tools.sh" <<<"$out" && [ ! -e "$T/new.xlsx" ]'

# --- conversions (need openpyxl through the uv cache) ---
UV=(uv run --quiet --offline --script)
if command -v uv >/dev/null && out="$("${UV[@]}" "$S" --check 2>&1)" && [ "$out" = "openpyxl 3.1.5" ]; then
  cv() { "${UV[@]}" "$S" "$@" 2>&1; }
  py() { "${UV[@]}" "$T/read.py" "$@" 2>&1; }
  cat > "$T/read.py" <<'PY'
# /// script
# dependencies = ["openpyxl==3.1.5"]
# ///
import sys, openpyxl
wb = openpyxl.load_workbook(sys.argv[1])
for ws in wb.worksheets:
    print("sheet", ws.title)
    for row in ws.iter_rows():
        for c in row:
            if c.value is not None:
                print(c.coordinate, type(c.value).__name__, c.value, c.number_format if c.number_format != "General" else "")
PY
  cat > "$T/in.md" <<'EOF'
---
title: không phải bảng | có gạch
---

| Mã | Số |
| --- | --- |
| 0123 | 7 |

# Doanh thu quý IV / 2026

| Tháng | Doanh thu | Tỷ lệ | Ghi chú |
| :--- | ---: | --- | --- |
| Tháng 10 | 120 | 12.5% | a \| b |
| Tháng 11 | 135.5 | 1e3 | 1,234 |
| Tổng | =SUM(B2:B3) |  | **đậm** |

| Thêm | bảng |
| --- | --- |
| x | -4 |

```
| not | a table |
| --- | --- |
```
EOF
  out="$(cv from-md "$T/in.md" "$T/out.xlsx")"; code=$?
  t "from-md: exit 0 and one summary line per table" '[ $code -eq 0 ] && [ "$(grep -c "^sheet:" <<<"$out")" -eq 3 ] && grep -q "^wrote: " <<<"$out"'
  t "from-md: reports formulas without cached values" 'grep -qx "formulas without cached values: 1 (computed when the file is opened in Excel or LibreOffice)" <<<"$out"'
  out="$(py "$T/out.xlsx")"
  t "sheet names: Table 1 before any heading, heading with / removed, Table 3 for a second table under one heading" \
    '[ "$(grep "^sheet " <<<"$out" | tr "\n" ";")" = "sheet Table 1;sheet Doanh thu quý IV  2026;sheet Table 3;" ]'
  t "leading-zero code stays text; integers become int" 'grep -qx "A2 str 0123 " <<<"$out" && grep -qx "B2 int 7 " <<<"$out"'
  t "decimal, exponent and percent become numbers" 'grep -qx "B3 float 135.5 " <<<"$out" && grep -qEx "C3 (int|float) 1000(\.0)? " <<<"$out" && grep -qx "C2 float 0.125 0.0#%" <<<"$out"'
  t "= text becomes a formula; escaped pipe and 1,234 stay text" 'grep -qx "B4 str =SUM(B2:B3) " <<<"$out" && grep -qx "D2 str a | b " <<<"$out" && grep -qx "D3 str 1,234 " <<<"$out"'
  t "negative number in the last table; fenced code is not a table" 'grep -qx "B2 int -4 " <<<"$out" && ! grep -q "not" <<<"$out"'

  out="$(cv to-md "$T/out.xlsx" "$T/back.md")"; code=$?
  t "to-md: exit 0 with per-sheet summary" '[ $code -eq 0 ] && grep -qx "sheet: Doanh thu quý IV  2026 rows 4 cols 4 formulas 1 not-computed 1 merged 0" <<<"$out"'
  back="$(cat "$T/back.md")"
  t "to-md: formula without cached value shows (not computed) and is listed" 'grep -qF "| Tổng | (not computed) |  | **đậm** |" <<<"$back" && grep -qF -- "- \`B4\`: \`=SUM(B2:B3)\`" <<<"$back"'
  t "to-md: pipe in a value is escaped" 'grep -qF "| Tháng 10 | 120 | 0.125 | a \\| b |" <<<"$back"'

  cat > "$T/mk.py" <<'PY'
# /// script
# dependencies = ["openpyxl==3.1.5"]
# ///
import sys, openpyxl
wb = openpyxl.Workbook(); ws = wb.active; ws.title = "Nhân sự"
ws.append(["Phòng", "Quý IV", None]); ws.merge_cells("B1:C1")
ws.append(["Kinh doanh", 5, "=B2+1"])
wb.save(sys.argv[1])
open(sys.argv[2], "w").write("not a workbook")
PY
  "${UV[@]}" "$T/mk.py" "$T/merged.xlsx" "$T/broken.xlsx" >/dev/null 2>&1
  out="$(cv to-md "$T/merged.xlsx" "$T/merged.md")"; code=$?
  t "merged range: value in the first cell, range listed" '[ $code -eq 0 ] && grep -qF "| Phòng | Quý IV |  |" "$T/merged.md" && grep -qF -- "- \`B1:C1\`" "$T/merged.md" && grep -q "merged 1" <<<"$out"'

  out="$(cv to-md "$T/merged.xlsx" "$T/merged.md")"; code=$?
  t "to-md does not overwrite without --force (exit 5)" '[ $code -eq 5 ]'
  out="$(cv to-md "$T/merged.xlsx" "$T/merged.md" --force)"; code=$?
  t "--force overwrites" '[ $code -eq 0 ]'
  out="$(cv to-md "$T/broken.xlsx" "$T/broken.md")"; code=$?
  t "damaged workbook: exit 4, no output" '[ $code -eq 4 ] && grep -q "cannot read workbook" <<<"$out" && [ ! -e "$T/broken.md" ]'

  printf '# A\n\n| a | b |\n| --- | --- |\n| 1 | 2 | 3 |\n' > "$T/ragged.md"
  out="$(cv from-md "$T/ragged.md" "$T/ragged.xlsx")"; code=$?
  t "uneven row: exit 4 with line number, no output left behind" '[ $code -eq 4 ] && grep -q "line 5: row has 3 cells, header has 2" <<<"$out" && [ -z "$(ls "$T" | grep -e ragged.xlsx -e "^.xlsx-convert-")" ]'
  printf '# Chỉ văn bản\n\nKhông có bảng.\n' > "$T/plain.md"
  out="$(cv from-md "$T/plain.md" "$T/plain.xlsx")"; code=$?
  t "no table: exit 4" '[ $code -eq 4 ] && grep -q "no GFM table" <<<"$out"'
else
  echo "SKIP: conversion tests (uv with openpyxl 3.1.5 in its cache not available)"; skip=15
fi

echo "xlsx-convert.py tests: $pass passed, $fail failed, $skip skipped"
[ "$fail" -eq 0 ]
