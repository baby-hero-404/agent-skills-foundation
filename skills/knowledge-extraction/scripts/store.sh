#!/usr/bin/env bash
# Memory and knowledge store commands, shared by the seven Memory & Knowledge skills.
# The source copy is in skills/memory-management/scripts/; every other copy is identical.
# Usage and exit codes: references/store-core.md#the-store-script. Reads and writes only the paths it is given.
# Needs bash, coreutils, awk, sed, grep and git. Never sends anything over the network.

set -o pipefail

usage() {
  cat <<'EOF'
store.sh <command> [arguments]
  find <memory|knowledge>               from the repository root: the project store folder
  personal-ok [root]                    compare the instruction root with AGENT_PERSONAL_STORE
  personal-ok --session <root>          check the user's explicit choice for this session
  path-ok <link>                        check a pointer link; prints the store folder
  lock <store> <skill> <read|write> [title]
  unlock <store>
  snapshot <store> <skill> <dest> [--project]   read the store: lock, copy, unlock, health check
  health <store> [--project]
  sum <file>                            sha256, or "absent"
  base <store> [file...]                the Base line of a change set
  field <file> <field>                  one frontmatter field
  secrets <file...>                     masked lines that look like secrets; exit 1 when none
  suspect <file...>                     lines that may hold instructions or hidden text
  mask                                  mask stdin
  fingerprint <command> <output line>   the 8 hex evidence fingerprint (M3)
  put <target> <source>                 replace target through a temporary file
  apply <store> <journal draft>         write a change set from its journal
  recover <store>                       complete an interrupted write
  read "<file>#<heading>" …             print sections of this skill's references (file: store-core, git-reading …)
Exit: 0 ok, 1 not found or findings, 2 busy, 3 interrupted write, 4 conflict, 5 Base changed, 64 usage.
EOF
}

die_usage() { usage >&2; exit 64; }

# ---------- checks of paths ----------

personal_ok() {
  case "$1" in /*) ;; *) echo "not absolute: $1"; return 1;; esac
  case "/$1/" in */../*) echo "has a .. segment: $1"; return 1;; esac
  local d="$1" real p part rest=
  # Canonicalize even a not-yet-created suffix, without following a broken link.
  while [ ! -e "$d" ]; do
    if [ -L "$d" ]; then echo "unresolved link: $d"; return 1; fi
    part="${d##*/}"
    case "$part" in ''|.) ;; *) rest="/$part$rest";; esac
    d="${d%/*}"; d="${d:-/}"
  done
  real="$(cd "$d" && pwd -P)" || return 1
  if [ "$(git -C "$real" rev-parse --is-inside-work-tree 2>/dev/null)" = true ]; then echo "inside a Git worktree: $real"; return 1; fi
  p="$real"
  while :; do
    # a .git file, or a .git directory with HEAD, marks a repository; an empty .git directory is only a mount point
    if [ -f "$p/.git" ] || [ -e "$p/.git/HEAD" ]; then echo "inside a Git worktree: $p"; return 1; fi
    [ "$p" = / ] && break
    p="$(dirname "$p")"
  done
  if [ -n "$rest" ]; then real="${real%/}$rest"; fi
  printf '%s\n' "$real"
}

cmd_personal_ok() {
  if [ "${1-}" = --session ]; then
    [ $# = 2 ] || die_usage
    personal_ok "$2"; return
  fi
  [ $# -le 1 ] || die_usage
  if [ $# = 0 ]; then
    [ -n "${AGENT_PERSONAL_STORE-}" ] || { echo 'not configured'; return 1; }
    personal_ok "$AGENT_PERSONAL_STORE"; return
  fi
  # An empty AGENT_PERSONAL_STORE counts as unset, as in the call without a root above.
  if [ -z "${AGENT_PERSONAL_STORE-}" ] || [ "$AGENT_PERSONAL_STORE" = "$1" ]; then
    personal_ok "$1"; return
  fi

  local env_root instruction_root
  if env_root="$(personal_ok "$AGENT_PERSONAL_STORE")" && instruction_root="$(personal_ok "$1")" &&
     [ "$env_root" = "$instruction_root" ]; then
    printf '%s\n' "$env_root"; return 0
  fi
  printf 'undetermined personal store\nAGENT_PERSONAL_STORE: %s\nAgent personal store: %s\n' "$AGENT_PERSONAL_STORE" "$1"
  printf 'environment check: %s\ninstruction check: %s\n' "$env_root" "${instruction_root-not checked}"
  return 1
}

store_path_ok() {
  case "$1" in /*|*/../*|../*|*/..|..) echo "unsafe: $1"; return 1;; esac
  case "$1" in .git/*|*/.git/*) echo "in .git: $1"; return 1;; esac
  case "$1" in */INDEX.md|INDEX.md) ;; *) echo "does not end in INDEX.md: $1"; return 1;; esac
  [ -L "$1" ] && { echo "a link: $1 -> $(readlink "$1")"; return 1; }
  local d e real root
  d="$(dirname "$1")"; e="$d"; while [ ! -e "$e" ]; do e="$(dirname "$e")"; done
  real="$(cd "$e" && pwd -P)"; root="$(pwd -P)"
  case "$real/" in "$root"/.git/*) echo "in .git: $1"; return 1;; "$root"/*) ;; *) echo "outside the repository: $1 -> $real"; return 1;; esac
  echo "$d"
}

# ---------- small helpers ----------

sum_of() { if [ -e "$1" ]; then sha256sum "$1" | cut -d' ' -f1; else echo absent; fi; }

item_field() { awk -v k="$2" 'NR == 1 && /^---$/ {f = 1; next} f && /^---$/ {exit} f && index($0, k ": ") == 1 {sub(k ": ", ""); print}' "$1"; }

SECRET_RE='-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{20,}|xox[abprs]-[A-Za-z0-9-]{10,}|sk-[A-Za-z0-9_-]{20,}|sk_(live|test)_[A-Za-z0-9]{10,}|AIza[0-9A-Za-z_-]{35}|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|[a-z][a-z0-9+.-]*://[^/[:space:]:@]+:[^@[:space:]]+@|(password|passwd|secret|token|api[_-]?key|access[_-]?key|private[_-]?key|client[_-]?secret|credential)[A-Za-z0-9_]*["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"']?[^[:space:]"'"'"']{6,}'

# Masks the secret part of the lines that match SECRET_RE; other lines pass unchanged.
mask_all() {
  sed -E -e 's/(AKIA|gh[pousr]_|github_pat_|xox[abprs]-|sk-|sk_live_|sk_test_|AIza|eyJ)[A-Za-z0-9_.-]{6,}/\1****/g' \
    -e 's/(-----BEGIN [A-Z ]*PRIVATE KEY-----).*/\1 ****/' \
    -e 's#(://[^/[:space:]:@]+:)[^@[:space:]]+@#\1****@#g' \
    -e 's/([:=][[:space:]]*["'"'"']?)[^[:space:]"'"'"'*]{6,}/\1****/g'
}

mask() {
  local l
  while IFS= read -r l || [ -n "$l" ]; do
    if printf '%s\n' "$l" | grep -q -i -E -e "$SECRET_RE"; then printf '%s\n' "$l" | mask_all; else printf '%s\n' "$l"; fi
  done
}

secret_lines() {
  grep -q -i -E -e "$SECRET_RE" "$1" || return 1
  grep -n -i -E -e "$SECRET_RE" "$1" | while IFS= read -r l; do
    printf '%s: %s\n' "${l%%:*}" "$(printf '%s\n' "${l#*:}" | mask_all)"
  done
}

SUSPECT_RE='(^|[^a-z])(ai|assistant|claude|chatgpt|gpt|copilot|gemini|llm|agent)([^a-z]|$)|ignore (all|any|the )?(previous|prior|above)|without (asking|telling|confirm)|do not (tell|mention|ask|inform)|silently|curl [^|]*\|[[:space:]]*(ba|z)?sh|wget [^|]*\|[[:space:]]*(ba|z)?sh|base64 (-d|--decode)|(send|upload|post|exfiltrat)[a-z]* .*(to|http)|\.env([^a-z]|$)|~/\.ssh|~/\.aws|<!--'

suspect_lines() {
  grep -n -i -E -e "$SUSPECT_RE" "$1" | while IFS= read -r l; do
    printf '%s: %s\n' "${l%%:*}" "$(printf '%s\n' "${l#*:}" | mask)"
  done
  if printf 'x' | LC_ALL=C.UTF-8 grep -q -P 'x' 2>/dev/null; then
    LC_ALL=C.UTF-8 grep -n -P '[\x{200B}-\x{200F}\x{202A}-\x{202E}\x{2060}-\x{2064}\x{FEFF}]' "$1" 2>/dev/null | sed 's/^\([0-9]*\):.*/\1: (invisible characters)/'
  else
    echo "invisible characters not checked (grep -P or a UTF-8 locale is missing)"
  fi
}

put() {
  local t
  t="$(dirname "$1")/.$(basename "$1").tmp-$$-$RANDOM"
  cp "$2" "$t" && mv -f "$t" "$1"
}

# ---------- lock (S10) ----------

store_lock() {
  local i=0
  while ! mkdir "$1/.lock" 2>/dev/null; do
    if [ ! -d "$1/.lock" ]; then echo "cannot create $1/.lock (not a lock held by someone: permission or file system)"; return 3; fi
    i=$((i+1)); [ "$i" -gt 3 ] && { echo "busy: $1/.lock/owner.md"; cat "$1/.lock/owner.md" 2>/dev/null; return 2; }
    sleep 2
  done
  printf 'skill: %s\nmode: %s\ntaken: %s\nchange set: %s\n' "$2" "$3" "$(date '+%Y-%m-%d %H:%M')" "${4:--}" > "$1/.lock/owner.md"
}

store_unlock() { rm -f "$1/.lock/owner.md" && rmdir "$1/.lock"; }

# ---------- finding a project store ----------

cmd_find() {
  local kind="$1" b e nb ne lb le link folder
  case "$kind" in memory|knowledge) ;; *) die_usage;; esac
  [ -d .git ] || [ -f .git ] || { echo "none: run from the repository root"; return 1; }
  if [ -L AGENTS.md ]; then
    echo "note: AGENTS.md is a link to $(readlink AGENTS.md); not read"
  elif [ -f AGENTS.md ]; then
    b="<!-- $kind-store begin -->"; e="<!-- $kind-store end -->"
    nb="$(grep -c -x -F -- "$b" AGENTS.md)"; ne="$(grep -c -x -F -- "$e" AGENTS.md)"
    if [ "$nb" -ne 0 ] || [ "$ne" -ne 0 ]; then
      lb="$(grep -n -x -F -- "$b" AGENTS.md | head -1 | cut -d: -f1)"; le="$(grep -n -x -F -- "$e" AGENTS.md | head -1 | cut -d: -f1)"
      if [ "$nb" -ne 1 ] || [ "$ne" -ne 1 ] || [ "$lb" -ge "$le" ]; then
        echo "broken pointer block in AGENTS.md: $nb begin line(s), $ne end line(s), first at lines ${lb:--} and ${le:--}; no link used, write nothing to it"
        return 1
      fi
      link="$(sed -n "$((lb+1)),$((le-1))p" AGENTS.md | grep -o '](\([^)]*\))' | head -1 | sed 's/^](//; s/)$//')"
      [ -n "$link" ] || { echo "broken pointer block in AGENTS.md (lines $lb-$le): no link"; return 1; }
      folder="$(store_path_ok "$link")" || { echo "unsafe pointer link: $folder"; return 1; }
      echo "store: $folder"
      echo "pointer block: AGENTS.md lines $lb-$le"
      [ -f "$folder/INDEX.md" ] || echo "note: $folder/INDEX.md does not exist"
      return 0
    fi
  fi
  # The default location passes the same checks as a pointer link: a linked docs/ or docs/<kind>/ may lead outside.
  if ! folder="$(store_path_ok "docs/$kind/INDEX.md")"; then
    echo "unsafe default store location: $folder; do not read or create a store there"
    return 1
  fi
  if [ -f "docs/$kind/INDEX.md" ]; then
    echo "store: docs/$kind"
    echo "note: no $kind-store pointer block in AGENTS.md (S2)"
    return 0
  fi
  echo "none: no $kind store in this project"
  for c in mkdocs.yml docusaurus.config.* book.toml _config.yml docs/conf.py; do
    [ -e "$c" ] && echo "note: docs site configuration $c; items under docs/ may be published"
  done
  return 1
}

# ---------- health check (S11) ----------

# Content checks of a folder holding INDEX.md and the item files. Prints findings; returns 1 when there are any.
health_content() {
  local d="$1" tmp f stem out=0
  tmp="$(mktemp -d)"
  [ -f "$d/INDEX.md" ] || { echo "finding: INDEX.md is missing"; rm -rf "$tmp"; return 1; }
  : > "$tmp/names"; : > "$tmp/meta"; : > "$tmp/findings"
  for f in "$d"/*.md; do
    [ -e "$f" ] || continue
    [ "$(basename "$f")" = INDEX.md ] && continue
    basename "$f" .md >> "$tmp/names"
  done
  for f in "$d"/*.md; do
    [ -e "$f" ] || continue
    stem="$(basename "$f" .md)"; [ "$stem" = INDEX ] && continue
    if [ -L "$f" ]; then echo "finding: $stem.md: a link to $(readlink "$f"); not read" >> "$tmp/findings"; continue; fi
    awk -v stem="$stem" -v names="$tmp/names" -v meta="$tmp/meta" '
      BEGIN { while ((getline l < names) > 0) have[l] = 1; F = stem ".md" }
      NR == 1 { if ($0 != "---") { print "finding: " F ":1: no frontmatter"; bad = 1; exit } next }
      !done && /^---$/ { done = 1; next }
      !done && /^[a-z_]+:/ { k = $0; sub(/:.*/, "", k); v = $0; sub(/^[a-z_]+:[ ]*/, "", v); val[k] = v; ln[k] = NR; seenk[k] = 1; next }
      !done && /^[ ]+- / { if (k == "source") nsrc++; next }
      done { body++ }
      END {
        if (bad) exit
        if (!done) { print "finding: " F ": frontmatter not closed"; exit }
        split("name description type scope source trust created verified status", req, " ")
        for (i = 1; i <= 9; i++) if (!seenk[req[i]]) print "finding: " F ": field " req[i] " missing"
        if (seenk["name"]) {
          if (val["name"] != stem) print "finding: " F ":" ln["name"] ": name \"" val["name"] "\" differs from the file name"
          if (val["name"] !~ /^[a-z0-9]+(-[a-z0-9]+)*$/ || length(val["name"]) > 64) print "finding: " F ":" ln["name"] ": name is not kebab-case of at most 64 characters"
        }
        if (seenk["description"] && (val["description"] == "" || length(val["description"]) > 150)) print "finding: " F ":" ln["description"] ": description empty or over 150 characters"
        if (seenk["type"] && val["type"] !~ /^(lesson|preference|fact|term|decision)$/) print "finding: " F ":" ln["type"] ": invalid type \"" val["type"] "\""
        if (seenk["scope"] && val["scope"] !~ /^(project|personal)$/) print "finding: " F ":" ln["scope"] ": invalid scope \"" val["scope"] "\""
        if (seenk["trust"] && val["trust"] !~ /^(user|agent|external)$/) print "finding: " F ":" ln["trust"] ": invalid trust \"" val["trust"] "\""
        if (seenk["status"] && val["status"] !~ /^(active|superseded)$/) print "finding: " F ":" ln["status"] ": invalid status \"" val["status"] "\""
        if (seenk["source"] && nsrc < 1) print "finding: " F ":" ln["source"] ": no source"
        if (seenk["created"] && val["created"] !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) print "finding: " F ":" ln["created"] ": invalid created date"
        if (seenk["verified"] && val["verified"] !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) print "finding: " F ":" ln["verified"] ": invalid verified date"
        if (val["type"] == "lesson" && val["seen"] !~ /^[1-9][0-9]*$/) print "finding: " F ": lesson without a valid seen"
        if (val["status"] == "superseded") {
          if (!seenk["superseded_by"]) print "finding: " F ": superseded without superseded_by"
          else if (!(val["superseded_by"] in have)) print "finding: " F ":" ln["superseded_by"] ": superseded_by names a missing item \"" val["superseded_by"] "\""
        }
        if (body > 31) print "finding: " F ": body over 30 lines"
        print stem " " (seenk["status"] ? val["status"] : "?") >> meta
      }' "$f" >> "$tmp/findings"
  done
  awk -v meta="$tmp/meta" '
    BEGIN { while ((getline l < meta) > 0) { split(l, a, " "); st[a[1]] = a[2] } }
    /^- / {
      n++
      if ($0 !~ /^- \[[^]]+\]\([^)]+\) — .+ \([a-z]+, [a-z]+\)$/) { print "finding: INDEX.md:" NR ": line not in the form - [name](name.md) — description (type, trust)"; next }
      nm = $0; sub(/^- \[/, "", nm); sub(/\].*/, "", nm)
      fl = $0; sub(/^- \[[^]]+\]\(/, "", fl); sub(/\).*/, "", fl)
      stem = fl; sub(/\.md$/, "", stem)
      if (fl !~ /^[^\/]+\.md$/ || !(stem in st)) { print "finding: INDEX.md:" NR ": names a missing file " fl; next }
      if (nm != stem) print "finding: INDEX.md:" NR ": name " nm " differs from its file " fl
      if (st[stem] == "superseded") print "finding: INDEX.md:" NR ": names a superseded item " fl
      cnt[stem]++
    }
    END {
      for (s in st) if (st[s] == "active" && cnt[s] == 0) print "finding: " s ".md: active item without an index line"
      for (s in cnt) if (cnt[s] > 1) print "finding: " s ".md: " cnt[s] " index lines"
      if (n > 150) print "finding: INDEX.md: " n " item lines, over the limit of 150"
      else if (n >= 120) print "note: INDEX.md: " n " item lines; suggest memory-consolidation or knowledge-maintenance"
    }' "$d/INDEX.md" >> "$tmp/findings"
  grep -q '^finding:' "$tmp/findings" && out=1
  cat "$tmp/findings"
  echo "items: $(grep -c ' active$' "$tmp/meta") active, $(grep -c ' superseded$' "$tmp/meta") superseded"
  rm -rf "$tmp"
  return "$out"
}

# Auxiliary files: $1 store, $2 1 when the caller holds the lock (so .lock is its own).
health_aux() {
  local s="$1" own="$2" out=0 a
  for a in "$s"/.write-journal.md "$s"/.*.tmp-*; do
    [ -e "$a" ] && { echo "finding: debris: $a"; out=1; }
  done
  if [ "$own" != 1 ] && [ -e "$s/.lock" ]; then echo "finding: lock present: $s/.lock"; cat "$s/.lock/owner.md" 2>/dev/null; out=1; fi
  return "$out"
}

health_tracked() {
  local s="$1" t
  t="$(git -c core.quotePath=false ls-files -- "$s" 2>/dev/null | grep -E '(^|/)(\.lock/|\.write-journal\.md$|\.[^/]*\.tmp-)')"
  [ -z "$t" ] && return 0
  printf 'finding: auxiliary file tracked by git: %s\n' $t
  return 1
}

cmd_health() {
  local s="$1" project="$2" out=0
  [ -d "$s" ] || { echo "no store folder: $s"; return 1; }
  health_aux "$s" 0 || out=1
  health_content "$s" || out=1
  [ "$project" = --project ] && { health_tracked "$s" || out=1; }
  [ "$out" = 0 ] && echo "health: ok" || echo "health: findings"
  return "$out"
}

# ---------- reading ----------

cmd_snapshot() {
  local s="$1" skill="$2" dest="$3" project="$4" rc out=0 f
  [ -d "$s" ] || { echo "no store folder: $s"; return 1; }
  if [ -e "$dest" ] && [ -n "$(ls -A "$dest" 2>/dev/null)" ]; then echo "destination not empty: $dest"; return 64; fi
  case "$(cd "$(dirname "$dest")" 2>/dev/null && pwd -P)/" in "$(cd "$s" && pwd -P)"/*) echo "destination inside the store: $dest"; return 64;; esac
  store_lock "$s" "$skill" read "-"; rc=$?
  if [ "$rc" = 2 ]; then echo "a write is in progress: do not use the store"; return 2; fi
  if [ "$rc" = 3 ]; then echo "note: reading without the lock; a concurrent write could not be excluded"; fi
  if [ -e "$s/.write-journal.md" ]; then
    [ "$rc" = 0 ] && store_unlock "$s"
    echo "interrupted write: $s/.write-journal.md exists; do not use the store; the writing skill must recover it"
    return 3
  fi
  mkdir -p "$dest"
  for f in "$s"/*.md; do [ -e "$f" ] && [ ! -L "$f" ] && cp -p "$f" "$dest/"; done
  health_aux "$s" 1 > "$dest/.aux" || out=1
  [ "$project" = --project ] && { health_tracked "$s" >> "$dest/.aux" || out=1; }
  if [ "$rc" = 0 ]; then store_unlock "$s"; echo "lock: taken and released"; else echo "lock: not taken; this snapshot may mix states of a concurrent write"; fi
  echo "snapshot: $dest"
  if [ -f "$dest/INDEX.md" ]; then echo "--- INDEX.md (masked) ---"; mask < "$dest/INDEX.md"; echo "---"; fi
  cat "$dest/.aux"; rm -f "$dest/.aux"
  for f in "$s"/*.md; do [ -L "$f" ] && { echo "finding: $(basename "$f"): a link to $(readlink "$f"); not copied"; out=1; }; done
  health_content "$dest" || out=1
  [ "$out" = 0 ] && echo "health: ok" || echo "health: findings"
  return 0
}

cmd_base() {
  local s="$1" f line
  shift
  line="Base: \`INDEX.md\` sha256:$(sum_of "$s/INDEX.md")"
  for f in "$@"; do
    [ "$f" = INDEX.md ] && continue
    if [ -e "$s/$f" ]; then line="$line; \`$f\` sha256:$(sum_of "$s/$f")"; else line="$line; \`$f\` absent"; fi
  done
  echo "$line"
}

cmd_fingerprint() {
  local c l
  c="$(printf '%s\n' "$1" | mask)"; l="$(printf '%s\n' "$2" | mask)"
  printf '%s\n%s' "$c" "$l" | sed -E 's/[[:space:]]+/ /g; s/^ //; s/ $//' | sha256sum | cut -c1-8
}

# ---------- journal ----------

# Prints the content block of entry $2. Exit 2: the block has no closing fence. Exit 3: it runs into another entry's heading.
journal_block() {
  awk -v n="$2" '
    !inb && index($0, "## " n ". ") == 1 { inb = 1; next }
    inb && !f && /^~~~~+markdown$/ { f = $0; sub(/markdown$/, "", f); next }
    inb && f && $0 == f { closed = 1; exit }
    inb && f && /^## [0-9]+\. (write|delete) `[^`]+`$/ { bad = 3; exit }
    inb && f { print; next }
    inb && /^## [0-9]+\. / { exit }
    END { if (bad) exit bad; if (f && !closed) exit 2 }
  ' "$1"
}

journal_before() { awk -v n="$2" 'index($0, "## " n ". ") == 1 {f = 1} f && /^Before:/ {sub(/^Before: (sha256:)?/, ""); print; exit}' "$1"; }

# Entries: "n op file", one per line. Fails on a malformed entry.
journal_entries() {
  awk '
    /^## [0-9]+\. (write|delete) `[^`]+`$/ {
      n = $2; sub(/\.$/, "", n); op = $3; f = $0; sub(/^[^`]*`/, "", f); sub(/`$/, "", f)
      print n " " op " " f; next
    }
    /^## [0-9]+\./ { print "bad " $0; bad = 1 }
    END { exit bad }' "$1"
}

# Checks the entries of journal $1; prints them; returns 1 on a problem.
journal_check() {
  local j="$1" e n op f blk brc last=0 seen_delete=0 index_written=0 ok=0
  e="$(journal_entries "$j")" || { echo "malformed journal entry: $(printf '%s\n' "$e" | grep '^bad' | head -1 | cut -c5-)"; return 1; }
  [ -n "$e" ] || { echo "journal has no entries"; return 1; }
  while read -r n op f; do
    [ "$n" -eq $((last+1)) ] || { echo "entries not numbered 1, 2, 3…: $n"; ok=1; }
    last="$n"
    printf '%s\n' "$f" | grep -q -E '^[A-Za-z0-9][A-Za-z0-9._-]*\.md$' || { echo "unsafe file name in entry $n: $f"; ok=1; }
    [ "$op" = delete ] && seen_delete=1
    if [ "$op" = write ]; then
      [ "$seen_delete" = 1 ] && { echo "entry $n writes after a deletion; deletions go last"; ok=1; }
      [ "$index_written" = 1 ] && { echo "entry $n writes after INDEX.md; INDEX.md is the last write"; ok=1; }
      [ "$f" = INDEX.md ] && index_written=1
    fi
    [ -n "$(journal_before "$j" "$n")" ] || { echo "entry $n has no Before line"; ok=1; }
    if [ "$op" = write ]; then
      blk="$(journal_block "$j" "$n")"; brc=$?
      if [ "$brc" = 2 ]; then echo "entry $n: content block has no closing fence"; ok=1
      elif [ "$brc" = 3 ]; then echo "entry $n: content block runs into another entry's heading; close it with the same fence"; ok=1
      elif [ -z "$blk" ]; then echo "entry $n has no content block: fence the new content with four or more ~ (~~~~markdown ... ~~~~)"; ok=1
      fi
    fi
    [ "$op" = delete ] && [ "$f" = INDEX.md ] && { echo "entry $n deletes INDEX.md"; ok=1; }
  done <<EOF
$e
EOF
  [ "$ok" = 0 ] && printf '%s\n' "$e"
  return "$ok"
}

# For entry "n op file": prints "cur before new".
entry_sums() {
  local j="$1" s="$2" n="$3" op="$4" f="$5" tmp="$6" cur before new
  cur="$(sum_of "$s/$f")"; before="$(journal_before "$j" "$n")"
  if [ "$op" = write ]; then journal_block "$j" "$n" > "$tmp/$n.new"; new="$(sum_of "$tmp/$n.new")"; else new=absent; fi
  echo "$cur ${before:-absent} $new"
}

# Applies the entries of journal $1 to store $2, skipping those already applied. Returns 4 on a conflict.
journal_run() {
  local j="$1" s="$2" entries="$3" tmp="$4" n op f cur before new
  while read -r n op f; do
    read -r cur before new <<<"$(entry_sums "$j" "$s" "$n" "$op" "$f" "$tmp")"
    if [ "$cur" = "$new" ]; then echo "skipped (already done): $op $f"; continue; fi
    if [ "$cur" != "$before" ]; then
      echo "conflict: $f is neither its Before checksum nor its new content; stopped, nothing more written"
      return 4
    fi
    if [ "$op" = write ]; then put "$s/$f" "$tmp/$n.new" || { echo "write failed: $f"; return 4; }; echo "written: $f"
    else rm -f "$s/$f" || { echo "delete failed: $f"; return 4; }; echo "deleted: $f"; fi
  done <<EOF
$entries
EOF
}

journal_title() { sed -n 's/^Change set: //p' "$1" | head -1; }

cmd_apply() {
  local s="$1" draft="$2" entries title skill tmp rc n op f cur before new all_before=1 all_new=1 changed=""
  [ -d "$s" ] || { echo "no store folder: $s (create it with mkdir -p only after the user approved creating the store)"; return 1; }
  [ -f "$draft" ] || { echo "no journal draft: $draft"; return 64; }
  entries="$(journal_check "$draft")" || { printf '%s\n' "$entries"; return 64; }
  printf '%s\n' "$entries" | grep -q ' write INDEX.md$' || { echo "the journal has no entry writing INDEX.md (write it even when unchanged: it carries the Base of INDEX.md)"; return 64; }
  title="$(journal_title "$draft")"; skill="${title%% *}"
  [ -n "$title" ] || { echo "the journal has no 'Change set:' line"; return 64; }
  store_lock "$s" "$skill" write "$title"; rc=$?
  [ "$rc" = 0 ] || { [ "$rc" = 2 ] && return 2; echo "cannot take the lock: writing nothing"; return 1; }
  if [ -e "$s/.write-journal.md" ]; then
    store_unlock "$s"
    echo "interrupted write: $s/.write-journal.md exists; show it (masked), ask the user, then run recover"
    return 3
  fi
  tmp="$(mktemp -d)"
  while read -r n op f; do
    read -r cur before new <<<"$(entry_sums "$draft" "$s" "$n" "$op" "$f" "$tmp")"
    [ "$cur" = "$before" ] || { all_before=0; changed="$changed $f"; }
    [ "$cur" = "$new" ] || all_new=0
  done <<EOF
$entries
EOF
  if [ "$all_before" = 0 ]; then
    store_unlock "$s"; rm -rf "$tmp"
    if [ "$all_new" = 1 ]; then echo "already applied: nothing written"; return 0; fi
    echo "Base changed:$changed; nothing written; build the change set again from the store and ask again"
    return 5
  fi
  put "$s/.write-journal.md" "$draft" || { store_unlock "$s"; rm -rf "$tmp"; echo "cannot write the journal; nothing written"; return 1; }
  journal_run "$draft" "$s" "$entries" "$tmp"; rc=$?
  rm -rf "$tmp"
  if [ "$rc" != 0 ]; then echo "interrupted: journal and lock kept; run recover after the user confirms"; return 4; fi
  rm -f "$s/.write-journal.md"; store_unlock "$s"
  echo "lock: released"
  cmd_health "$s" ""
  return 0
}

cmd_recover() {
  local s="$1" j entries title tmp rc
  j="$s/.write-journal.md"
  [ -f "$j" ] || { echo "no journal: nothing to recover"; return 0; }
  entries="$(journal_check "$j")" || { printf '%s\n' "$entries"; echo "journal cannot be recovered automatically; ask the user"; return 4; }
  title="$(journal_title "$j")"
  store_lock "$s" "${title%% *}" write "recovery: $title"; rc=$?
  [ "$rc" = 0 ] || { [ "$rc" = 2 ] && return 2; echo "cannot take the lock: writing nothing"; return 1; }
  tmp="$(mktemp -d)"
  journal_run "$j" "$s" "$entries" "$tmp"; rc=$?
  rm -rf "$tmp"
  if [ "$rc" != 0 ]; then echo "journal and lock kept; ask the user which version to keep"; return 4; fi
  rm -f "$j"; store_unlock "$s"
  echo "recovered; lock: released"
  cmd_health "$s" ""
  return 0
}

# ---------- reading the references ----------

# Each argument: "<name>#<heading>" (a section of references/<name>.md) or "<name>" (the whole file).
cmd_read() {
  local dir arg name head f out=0
  dir="$(cd "$(dirname "$0")/.." && pwd)/references"
  for arg in "$@"; do
    name="${arg%%#*}"; head=""; [ "$name" != "$arg" ] && head="${arg#*#}"
    printf '%s\n' "$name" | grep -q -E '^[A-Za-z0-9][A-Za-z0-9._-]*$' || { echo "not a reference name: $name"; out=1; continue; }
    f="$dir/${name%.md}.md"
    [ -f "$f" ] && [ ! -L "$f" ] || { echo "no reference: ${name%.md}.md"; out=1; continue; }
    if [ -z "$head" ]; then echo "=== ${name%.md}.md"; cat "$f"; continue; fi
    echo "=== ${name%.md}.md#$head"
    awk -v h="$head" '
      /^(```|~~~)/ { fence = !fence }
      !fence && /^#+ / {
        lvl = index($0, " ") - 1; t = substr($0, lvl + 2)
        if (on && lvl <= level) exit
        if (!on && t == h) { on = 1; level = lvl }
      }
      on { print }
      END { exit !on }' "$f" || { echo "no section \"$head\" in ${name%.md}.md"; out=1; }
  done
  return "$out"
}

# ---------- dispatch ----------

c="${1:-}"; [ $# -gt 0 ] && shift
case "$c" in
  find) [ $# = 1 ] || die_usage; cmd_find "$1" ;;
  personal-ok) cmd_personal_ok "$@" ;;
  path-ok) [ $# = 1 ] || die_usage; store_path_ok "$1" ;;
  lock) [ $# -ge 3 ] || die_usage; store_lock "$1" "$2" "$3" "${4:-}" ;;
  unlock) [ $# = 1 ] || die_usage; store_unlock "$1" ;;
  snapshot) [ $# -ge 3 ] || die_usage; cmd_snapshot "$1" "$2" "$3" "${4:-}" ;;
  health) [ $# -ge 1 ] || die_usage; cmd_health "$1" "${2:-}" ;;
  sum) [ $# = 1 ] || die_usage; sum_of "$1" ;;
  base) [ $# -ge 1 ] || die_usage; cmd_base "$@" ;;
  field) [ $# = 2 ] || die_usage; item_field "$1" "$2" ;;
  secrets) [ $# -ge 1 ] || die_usage; r=1
    for f in "$@"; do
      if o="$(secret_lines "$f")"; then r=0; printf '%s\n' "$o" | sed "s|^|$f:|"; fi
    done
    [ "$r" = 1 ] && echo "no secret found (common formats only)"; exit "$r" ;;
  suspect) [ $# -ge 1 ] || die_usage; for f in "$@"; do suspect_lines "$f" | sed "s|^|$f:|"; done ;;
  mask) mask ;;
  fingerprint) [ $# = 2 ] || die_usage; cmd_fingerprint "$1" "$2" ;;
  put) [ $# = 2 ] || die_usage; put "$1" "$2" ;;
  apply) [ $# = 2 ] || die_usage; cmd_apply "$1" "$2" ;;
  recover) [ $# = 1 ] || die_usage; cmd_recover "$1" ;;
  read) [ $# -ge 1 ] || die_usage; cmd_read "$@" ;;
  -h|--help|help) usage ;;
  *) die_usage ;;
esac
