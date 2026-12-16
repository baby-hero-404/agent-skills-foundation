#!/usr/bin/env bash
# Tests of skills/skill-audit/scripts/pin-check.sh: success and failure paths.
# Run: bash tests/skills/skill-audit/pin-check.test.sh. Works only in a temporary folder; needs bash, coreutils, find and awk.

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-audit/scripts/pin-check.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
run() { out="$(bash "$S" "$@" 2>&1)"; rc=$?; }
has() { printf '%s\n' "$out" | grep -q -F -- "$1"; }
digest() { (cd "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum) | sha256sum | awk '{print $1}'; }

pins() { # $1 pins.md path, then rows "skill sha256"
  local f="$1"; shift
  mkdir -p "$(dirname "$f")"
  printf '# Pins\n\n| skill | repo | commit | license | sha256 |\n| --- | --- | --- | --- | --- |\n' > "$f"
  while [ $# -gt 0 ]; do
    printf '| `%s` | `https://example.com/r` | `%s` | MIT | `%s` |\n' "$1" "0123456789abcdef0123456789abcdef01234567" "$2" >> "$f"
    shift 2
  done
}

# ---- every pin matches ----
mkdir -p "$T/a/kept/sub"; printf 'kept\n' > "$T/a/kept/SKILL.md"; printf 'ref\n' > "$T/a/kept/sub/ref.md"
k="$(digest "$T/a/kept")"
pins "$T/a/pins.md" kept "$k"
run "$T/a/pins.md"
ok "$([ $rc = 0 ] && has $'\tkept\tmatch\t'"$k"$'\t'"$k"; echo $?)" "matching folder exits 0 and prints both hashes"
ok "$(printf '%s\n' "$out" | head -n 1 | grep -q $'^pins\tskill\tstatus'; echo $?)" "header line"

# ---- an edited folder no longer matches ----
cp -r "$T/a" "$T/b"; printf 'kept, edited\n' > "$T/b/kept/SKILL.md"
run "$T/b/pins.md"
ok "$([ $rc = 1 ] && has $'\tkept\tmismatch\t' && ! has $'\tmatch\t'; echo $?)" "edited folder is a mismatch and exits 1"
ok "$(has "$(digest "$T/b/kept")"; echo $?)" "mismatch prints the folder's real hash"

# ---- one match and one mismatch in the same file: each row keeps its own status ----
mkdir -p "$T/c/one" "$T/c/two"; printf '1\n' > "$T/c/one/SKILL.md"; printf '2\n' > "$T/c/two/SKILL.md"
pins "$T/c/pins.md" one "$(digest "$T/c/one")" two "$(digest "$T/c/one")"
run "$T/c/pins.md"
ok "$([ $rc = 1 ] && has $'\tone\tmatch\t' && has $'\ttwo\tmismatch\t'; echo $?)" "rows are not mixed up"

# ---- several pins.md files ----
run "$T/a/pins.md" "$T/c/pins.md"
ok "$([ $rc = 1 ] && has "$T/a/pins.md"$'\tkept\tmatch' && has "$T/c/pins.md"$'\ttwo\tmismatch'; echo $?)" "two files, each row names its pins.md"

# ---- missing, bad pin, bad name, link ----
pins "$T/d/pins.md" gone "$k"
run "$T/d/pins.md"; ok "$([ $rc = 1 ] && has $'\tgone\tmissing\t-\t'; echo $?)" "missing folder"
mkdir -p "$T/e/bad"; printf 'x\n' > "$T/e/bad/SKILL.md"; pins "$T/e/pins.md" bad "not-a-hash"
run "$T/e/pins.md"; ok "$([ $rc = 1 ] && has 'unverified (pin is not a sha256)'; echo $?)" "pin that is not a sha256 is unverified"
pins "$T/f/pins.md" "../a/kept" "$k"
run "$T/f/pins.md"; ok "$([ $rc = 1 ] && has 'unverified (skill name is not a folder name)' && ! has $'\tmatch\t'; echo $?)" "a name with a path is never followed"
mkdir -p "$T/g/linked"; printf 'x\n' > "$T/g/linked/SKILL.md"; ln -s /etc/hostname "$T/g/linked/host"
pins "$T/g/pins.md" linked "$k"
run "$T/g/pins.md"; ok "$([ $rc = 1 ] && has 'unverified (folder holds a link or special file)'; echo $?)" "symlink in the folder is unverified"
mkdir -p "$T/i"; ln -s "$T/a/kept" "$T/i/kept"; pins "$T/i/pins.md" kept "$k"
run "$T/i/pins.md"; ok "$([ $rc = 1 ] && has 'unverified (skill folder is a link)' && ! has $'\tmatch\t'; echo $?)" "a linked skill folder is never followed"
mkdir -p "$T/h/empty"; pins "$T/h/pins.md" empty "$k"
run "$T/h/pins.md"; ok "$([ $rc = 1 ] && has 'unverified (could not hash the folder)'; echo $?)" "empty folder is unverified"

# ---- no hash tool ----
mkdir -p "$T/bin"; for t in bash awk find sort xargs dirname sh; do ln -s "$(command -v $t)" "$T/bin/$t"; done
out="$(PATH="$T/bin" "$T/bin/bash" "$S" "$T/a/pins.md" 2>&1)"; rc=$?
ok "$([ $rc = 1 ] && has 'unverified (no sha256sum or shasum)'; echo $?)" "without sha256sum or shasum nothing is exempt"

# ---- unreadable input and usage ----
printf '# no table\n' > "$T/empty-pins.md"
run "$T/empty-pins.md"; ok "$([ $rc = 1 ] && has 'no pin rows in'; echo $?)" "pins.md without rows exits 1"
run "$T/none.md"; ok "$([ $rc = 1 ] && has 'not a file'; echo $?)" "missing pins.md exits 1"
run; ok "$([ $rc = 64 ]; echo $?)" "no arguments exits 64"
run --bogus; ok "$([ $rc = 64 ]; echo $?)" "unknown option exits 64"
run --help; ok "$([ $rc = 0 ] && has 'pin-check.sh <pins.md>'; echo $?)" "help exits 0"

echo "pin-check.sh: $pass passed, $fail failed"
[ "$fail" = 0 ]
