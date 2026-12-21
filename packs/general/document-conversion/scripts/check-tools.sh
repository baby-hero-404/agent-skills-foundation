#!/usr/bin/env bash
# Check that the tools one document-conversion direction needs are installed and new enough.
# Usage: check-tools.sh <direction|all>
#   directions: docx-to-md md-to-docx pptx-to-md md-to-pptx xlsx-to-md md-to-xlsx pdf-to-md md-to-pdf
# Needs only bash; looks up the checked tools on PATH. Reads only: never installs anything and never uses the
# network (the openpyxl check runs `uv run --offline` on xlsx-convert.py next to this script).
# Prints one line per tool:
#   ok <tool> <version> | old <tool> <found> need <requirement> | missing <tool> need <requirement>
# For md-to-pdf it also prints `font <family>` for each font fc-list reports for Vietnamese, or
# `skip fonts: fc-list not found` (not an error: the PDF check sentence still tests the font).
# Exit: 0 every tool present and new enough, 1 a tool missing or too old, 64 usage.

here="${BASH_SOURCE[0]%/*}"; [ "$here" = "${BASH_SOURCE[0]}" ] && here=.
directions="docx-to-md md-to-docx pptx-to-md md-to-pptx xlsx-to-md md-to-xlsx pdf-to-md md-to-pdf"
usage() { echo "usage: check-tools.sh <direction|all>; directions: $directions" >&2; exit 64; }
[ $# -eq 1 ] || usage
case " $directions all " in *" $1 "*) ;; *) usage ;; esac

PANDOC_MIN=3.8.3 TYPST_MIN=0.15.1 PYTHON_MIN=3.9 OPENPYXL=3.1.5
bad=0

# version_ge A B: true when dotted version A >= B (numeric parts; missing parts count as 0).
version_ge() {
  local IFS=. i; local -a a=($1) b=($2)
  for ((i = 0; i < ${#a[@]} || i < ${#b[@]}; i++)); do
    local x="${a[i]:-0}" y="${b[i]:-0}"; x="${x%%[!0-9]*}"; y="${y%%[!0-9]*}"
    ((10#${x:-0} > 10#${y:-0})) && return 0
    ((10#${x:-0} < 10#${y:-0})) && return 1
  done
  return 0
}

# first_version TEXT: the first token that starts with a digit and contains a dot.
first_version() {
  local w; for w in $1; do [[ "$w" =~ ^[0-9]+\.[0-9.]*[0-9] ]] && { echo "${BASH_REMATCH[0]}"; return; }; done
}

# check TOOL MIN [VERSION-ARGS...]: MIN "-" means any version.
check() {
  local tool="$1" min="$2"; shift 2
  local need=">=$min"; [ "$min" = - ] && need="any version"
  if ! command -v "$tool" >/dev/null 2>&1; then echo "missing $tool need $need"; bad=1; return; fi
  local out ver; out="$("$tool" "$@" 2>&1)"; ver="$(first_version "$out")"
  if [ -z "$ver" ]; then echo "old $tool unknown need $need"; bad=1; return; fi
  if [ "$min" != - ] && ! version_ge "$ver" "$min"; then echo "old $tool $ver need $need"; bad=1; return; fi
  echo "ok $tool $ver"
}

check_openpyxl() {
  if ! command -v uv >/dev/null 2>&1; then echo "missing uv need any version"; echo "missing openpyxl need ==$OPENPYXL"; bad=1; return; fi
  check uv - --version
  local out; out="$(uv run --quiet --offline --script "$here/xlsx-convert.py" --check 2>&1)"
  if [[ "$out" =~ ^openpyxl\ ([0-9.]+) ]] && [ "${BASH_REMATCH[1]}" = "$OPENPYXL" ]; then echo "ok openpyxl $OPENPYXL"
  else echo "missing openpyxl need ==$OPENPYXL (not in the uv cache)"; bad=1; fi
}

check_fonts() {
  if ! command -v fc-list >/dev/null 2>&1; then echo "skip fonts: fc-list not found"; return; fi
  local line seen=" "
  while IFS= read -r line; do
    line="${line%%,*}"; line="${line//\\/}"; [ -n "$line" ] || continue
    case "$seen" in *" $line|"*) continue ;; esac
    seen+="$line| "; echo "font $line"
  done < <(fc-list :lang=vi family 2>/dev/null)
  [ "$seen" = " " ] && echo "font none found for Vietnamese"
}

want=" "
add() { local t; for t in "$@"; do case "$want" in *" $t "*) ;; *) want+="$t ";; esac; done; }
for d in $( [ "$1" = all ] && echo "$directions" || echo "$1" ); do
  case "$d" in
    docx-to-md|md-to-docx|pptx-to-md|md-to-pptx) add python3 pandoc ;;
    xlsx-to-md|md-to-xlsx) add python3 openpyxl ;;
    pdf-to-md) add python3 pdfinfo pdftotext ;;
    md-to-pdf) add python3 pandoc typst pdftotext pdffonts fonts ;;
  esac
done

for t in $want; do
  case "$t" in
    python3) check python3 "$PYTHON_MIN" --version ;;
    pandoc) check pandoc "$PANDOC_MIN" --version ;;
    typst) check typst "$TYPST_MIN" --version ;;
    pdfinfo|pdftotext|pdffonts) check "$t" - -v ;;
    openpyxl) check_openpyxl ;;
    fonts) check_fonts ;;
  esac
done
exit "$bad"
