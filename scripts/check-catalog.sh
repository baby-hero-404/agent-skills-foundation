#!/usr/bin/env bash
# Check docs/catalog.md against skills/: each skill directory has exactly one row, with the version in its SKILL.md,
# and no row names a skill that does not exist. A row is a table line whose first cell is `name`.
# Check packs/*/README.md the same way for each pack skill that has metadata.version: one row `| [name](name/SKILL.md) |`,
# whose first **X.Y.Z** is that version. An Adopt skill kept unchanged has no version there (pins.md, skill-standard B3).
# A PASS claim must link a report that grades the version it claims: a catalog cell "PASS: [..](..)" claims the row's
# version, "PASS (bản X.Y.Z): [..](..)" claims X.Y.Z, and in a pack row a link labelled PASS right after the version
# claims that version. The graded version is read from the report's "- **Skill:** <id>, version X.Y.Z," line.
# A catalog cell "PASS (bản X, áp cho Y): [report](..), [ticket](..)" applies the PASS of X to the row's version Y. It
# holds only when the report grades X with "uncommitted changes: no", every file of skills/<name> that differs from the
# report's commit (working tree, untracked files too) is under scripts/ or is SKILL.md changed only on its version line,
# and the ticket is a <date>-inherit.md beside the report that names X and Y.
# Usage: check-catalog.sh [<repository-root>]. Reads only; never writes, never uses the network. Needs bash, coreutils,
# grep, sed and awk; git for "áp cho" cells. Exit: 0 ok, 1 mismatch, 64 usage.
# Spec: docs/openspecs/onboarding-docs/spec.md D3; PASS and pack rows: docs/research/rule-enforcement-comparison.md (2);
# "áp cho": docs/openspecs/selective-evals/spec.md D11.

set -o pipefail
[ $# -le 1 ] || { echo "usage: check-catalog.sh [<repository-root>]" >&2; exit 64; }
root="${1:-.}"
[ -d "$root/skills" ] || { echo "usage: check-catalog.sh [<repository-root>] (no skills/ in $root)" >&2; exit 64; }
catalog="$root/docs/catalog.md"
[ -f "$catalog" ] || { echo "catalog: missing $catalog" >&2; exit 1; }

errors=0
fail() { echo "catalog: $*" >&2; errors=$((errors + 1)); }
skill_version() { sed -n 's/^  version: *"\{0,1\}\([^" ]*\)"\{0,1\}.*/\1/p' "$1" | head -n 1; }
first_link() { sed -n 's/^[^[]*\[[^]]*\](\([^)]*\)).*/\1/p' <<< "$1"; }
second_link() { sed -n 's/^[^[]*\[[^]]*\]([^)]*)[^[]*\[[^]]*\](\([^)]*\)).*/\1/p' <<< "$1"; }
# The Skill line names <namespace>/<skill> (backticks allowed); the Verdict line is PASS, not a quick or partial verdict.
report_skill() { grep -m1 '^- \*\*Skill:\*\*' "$1" | tr -d '`' | grep -q -E "^- \*\*Skill:\*\* *([a-z0-9-]+/)+$2,"; }
report_pass() { grep -m1 '^- \*\*Verdict:\*\*' "$1" | grep -q -E '^- \*\*Verdict:\*\* *PASS *($|[.,;])'; }
report_version() { sed -n 's/^- \*\*Skill:\*\*[^,]*, version \([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\),.*/\1/p' "$1" | head -n 1; }
# The commit of a report whose Skill line records "uncommitted changes: no"; empty otherwise.
report_commit() { grep -m1 '^- \*\*Skill:\*\*' "$1" | tr -d '`' | sed -n 's/.*, commit \([0-9a-f]\{4,40\}\), uncommitted changes: no\([ .,;].*\)\{0,1\}$/\1/p'; }

# check_pass <file:line> <skill> <claimed version> <link> <directory the link is relative to>
check_pass() {
  local target="${4%%#*}" graded
  if [ -z "$target" ]; then fail "$1: $2: PASS for $3 has no link to a report"; return; fi
  if [ ! -f "$5/$target" ]; then fail "$1: $2: PASS for $3 links $4, which does not exist"; return; fi
  graded="$(report_version "$5/$target")"
  [ "$graded" = "$3" ] || fail "$1: $2: PASS for $3 links $4, which grades ${graded:-no version}"
  report_skill "$5/$target" "$2" || fail "$1: $2: PASS links $4, whose Skill line names another skill"
  report_pass "$5/$target" || fail "$1: $2: PASS links $4, whose Verdict line is not PASS"
}

# check_inherit <file:line> <skill> <graded version X> <row version> <cell>: a "PASS (bản X, áp cho Y)" cell.
check_inherit() {
  local applied report ticket commit f extra changed
  applied="${5#*", áp cho "}"; applied="${applied%%")"*}"
  report="$(first_link "$5")"; report="${report%%#*}"; ticket="$(second_link "$5")"; ticket="${ticket%%#*}"
  check_pass "$1" "$2" "$3" "$report" "$root/docs"
  [ "$applied" = "$4" ] || fail "$1: $2: PASS of $3 applied to $applied, but the row is version $4"
  case "$ticket" in
    *-inherit.md) [ -f "$root/docs/$ticket" ] || { fail "$1: $2: ticket $ticket does not exist"; ticket=""; } ;;
    *) fail "$1: $2: PASS of $3 applied to $applied has no link to a <date>-inherit.md ticket"; ticket="" ;;
  esac
  if [ -n "$ticket" ]; then
    [ "$(dirname "$ticket")" = "$(dirname "$report")" ] || fail "$1: $2: ticket $ticket is not beside the report $report"
    grep -qF "$3" "$root/docs/$ticket" && grep -qF "$applied" "$root/docs/$ticket" \
      || fail "$1: $2: ticket $ticket does not name both $3 and $applied"
  fi
  [ -f "$root/docs/$report" ] || return
  commit="$(report_commit "$root/docs/$report")"
  if [ -z "$commit" ]; then fail "$1: $2: $report does not record a commit with \"uncommitted changes: no\", so what changed since cannot be told"; return; fi
  git -C "$root" rev-parse -q --verify "$commit^{commit}" >/dev/null 2>&1 || { fail "$1: $2: commit $commit of $report is unknown here"; return; }
  changed="$(git -C "$root" diff --no-ext-diff --name-only "$commit" -- "skills/$2"; git -C "$root" ls-files --others --exclude-standard -- "skills/$2")"
  while IFS= read -r f; do
    case "$f" in
      ""|"skills/$2/scripts/"*) continue ;;
      "skills/$2/SKILL.md")
        extra="$(git -C "$root" diff --no-ext-diff --no-textconv -U0 "$commit" -- "$f" | awk '/^@@/ { h = 1; next } h && /^[-+]/' | grep -vE '^[-+]  version: ')"
        [ -z "$extra" ] && continue ;;
    esac
    fail "$1: $2: PASS of $3 applied to $applied, but $f changed since $commit (only scripts/ and the version line may change)"
  done <<< "$changed"
}

# One line per catalog row: name, version, line number, evaluation cell.
rows="$(awk -F'|' '/^\| *`[a-z0-9-]+` *\|/ { n=$2; gsub(/[ `]/, "", n); v=$5; gsub(/^ +| +$/, "", v); e=$6; gsub(/^ +| +$/, "", e); print n "\t" v "\t" NR "\t" e }' "$catalog")"

checked=0
for d in "$root"/skills/*/; do
  [ -f "$d/SKILL.md" ] || continue
  name="$(basename "$d")"
  version="$(skill_version "$d/SKILL.md")"
  count="$(printf '%s\n' "$rows" | awk -F'\t' -v n="$name" '$1==n' | wc -l)"
  checked=$((checked + 1))
  if [ "$count" -eq 0 ]; then fail "no row for skill $name"; continue; fi
  [ "$count" -eq 1 ] || fail "$count rows for skill $name (want 1)"
  row_version="$(printf '%s\n' "$rows" | awk -F'\t' -v n="$name" '$1==n {print $2; exit}')"
  [ "$row_version" = "$version" ] || fail "$name: catalog says version '$row_version', SKILL.md says '$version'"
done

while IFS=$'\t' read -r name row_version line cell; do
  [ -n "$name" ] || continue
  [ -f "$root/skills/$name/SKILL.md" ] || fail "row for $name, but skills/$name/SKILL.md does not exist"
  case "$cell" in
    "PASS (bản "*", áp cho "*"):"*) claimed="${cell#"PASS (bản "}"; claimed="${claimed%%,*}"
      check_inherit "docs/catalog.md:$line" "$name" "$claimed" "$row_version" "$cell"; continue ;;
    "PASS:"*) claimed="$row_version" ;;
    "PASS (bản "*"):"*) claimed="${cell#"PASS (bản "}"; claimed="${claimed%%")"*}" ;;
    *) continue ;;
  esac
  check_pass "docs/catalog.md:$line" "$name" "$claimed" "$(first_link "$cell")" "$root/docs"
done <<< "$rows"

pack_checked=0
for readme in "$root"/packs/*/README.md; do
  [ -f "$readme" ] || continue
  dir="$(dirname "$readme")"; rel="${readme#"$root"/}"; pack="${dir#"$root"/}"
  # One line per skill row: line number, name, row text.
  prows="$(grep -nE '^\| \[[a-z0-9-]+\]\([a-z0-9-]+/SKILL\.md\) \|' "$readme" | while IFS= read -r l; do
    t="${l#*:}"; printf '%s\t%s\t%s\n' "${l%%:*}" "$(sed -n 's/^| \[[^]]*\](\([a-z0-9-]*\)\/SKILL\.md).*/\1/p' <<< "$t")" "$t"
  done)"
  for d in "$dir"/*/; do
    [ -f "$d/SKILL.md" ] || continue
    name="$(basename "$d")"
    version="$(skill_version "$d/SKILL.md")"
    [ -n "$version" ] || continue
    pack_checked=$((pack_checked + 1))
    count="$(printf '%s\n' "$prows" | awk -F'\t' -v n="$name" '$2==n' | wc -l)"
    if [ "$count" -eq 0 ]; then fail "$rel: no row for skill $name"; continue; fi
    [ "$count" -eq 1 ] || fail "$rel: $count rows for skill $name (want 1)"
    IFS=$'\t' read -r line _ text < <(printf '%s\n' "$prows" | awk -F'\t' -v n="$name" '$2==n {print; exit}')
    bold="$(grep -oE '\*\*[0-9]+\.[0-9]+\.[0-9]+\*\*' <<< "$text" | head -n 1 | tr -d '*')"
    if [ -z "$bold" ]; then fail "$rel:$line: $name: no version in row, SKILL.md says $version"; continue; fi
    if [ "$bold" != "$version" ]; then fail "$rel:$line: $name: row says $bold, SKILL.md says $version"; continue; fi
    after="${text#*"**$bold**"}"
    case "$after" in " [PASS"*) check_pass "$rel:$line" "$name" "$version" "$(first_link "$after")" "$dir" ;; esac
  done
  while IFS=$'\t' read -r line name _; do
    [ -n "$name" ] || continue
    [ -f "$dir/$name/SKILL.md" ] || fail "$rel:$line: row for $name, but $pack/$name/SKILL.md does not exist"
  done <<< "$prows"
done

if [ "$errors" -gt 0 ]; then exit 1; fi
echo "catalog: $checked skills ok, $pack_checked pack skills ok"
