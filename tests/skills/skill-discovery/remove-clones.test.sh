#!/usr/bin/env bash
# Tests of skills/skill-discovery/scripts/remove-clones.sh. Everything it may remove stands in a temporary folder of its own ($T/tmp,
# given as TMPDIR). Needs bash, coreutils, find and git.
# Run from anywhere: bash tests/skills/skill-discovery/remove-clones.test.sh

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-discovery/scripts/remove-clones.sh"
T="$(cd -P "$(mktemp -d)" && pwd)"; trap 'chmod -R u+rwx "$T"; rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
has() { grep -q -F -- "$1" <<<"$out"; }
last() { [ "$(tail -n 1 <<<"$out")" = "**Temporary clones removed:** $1" ]; }
mkdir -p "$T/tmp" "$T/ws" "$T/home"
G() { git -c user.name=t -c user.email=t@example.org -c commit.gpgsign=false "$@"; }
# A published source, and clones of it whose origin is then written as an address on another machine.
git init -q "$T/src"; mkdir "$T/src/skills"; echo x > "$T/src/skills/SKILL.md"; ln -s skills "$T/src/link"; echo '*.log' > "$T/src/.gitignore"
G -C "$T/src" add -A; G -C "$T/src" commit -q --no-verify -m one; echo y >> "$T/src/skills/SKILL.md"; G -C "$T/src" commit -q --no-verify -am two
clone() { mkdir -p "$(dirname "$1")"; git clone -q --depth 1 "file://$T/src" "$1"; git -C "$1" remote set-url origin "${2:-https://github.com/own/one.git}"; }
run() { out="$(cd "$T/ws" && HOME="$T/home" TMPDIR="$T/tmp" bash "$S" "$@" 2>&1)"; rc=$?; }

D="$T/tmp/s"; clone "$D/one"; clone "$D/two" git@github.com:own/two.git
run "$D"; t "two clones and their folder are removed, also with links in them" '[ $rc = 0 ] && [ ! -e "$D" ] && last "$D" && has "in place of the last line"'
run "$D"; t "a second run does not say that they are still there" '[ $rc = 1 ] && last "Not found, so not checked: $D." && has "use the line of that run"'
clone "$D/repo"; run "$D/repo"; t "the folder of mktemp around one clone" '[ $rc = 0 ] && [ ! -e "$D" ] && last "$D/repo"'
clone "$T/tmp/repo"; run "$T/tmp/repo"; t "the temporary folder itself stays, also when it is empty" '[ $rc = 0 ] && [ ! -e "$T/tmp/repo" ] && [ -d "$T/tmp" ]'
clone "$D/one"; git -C "$D/one" remote set-url origin "file://$T/src"; git -C "$D/one" fetch -q --depth 1 origin "$(git -C "$T/src" rev-parse HEAD~1)"; git -C "$D/one" checkout -q FETCH_HEAD; git -C "$D/one" remote set-url origin https://github.com/own/one
run "$D"; t "a clone at a commit that was fetched by its hash" '[ $rc = 0 ] && [ ! -e "$D" ]'
git clone -q "file://$T/src" "$D/one"; git -C "$D/one" remote set-url origin https://github.com/own/one; git -C "$D/one" checkout -q HEAD~1; run "$D"; t "a full clone at an older commit" '[ $rc = 0 ] && [ ! -e "$D" ]'
git clone -q --no-checkout --depth 1 "file://$T/src" "$D/one"; git -C "$D/one" remote set-url origin https://github.com/own/one; run "$D"; t "a clone without its files" '[ $rc = 0 ] && [ ! -e "$D" ]'
clone "$D/one"; rm "$D/one/skills/SKILL.md"; run "$D"; t "a deleted file is no loss" '[ $rc = 0 ] && [ ! -e "$D" ]'
for a in "$D $D" "$D/one $D" "$D $D/one" "$D/ $D/."; do clone "$D/one"; run $a; t "a folder given twice, or with one in it: ${a//$T/}" '[ $rc = 0 ] && [ ! -e "$D" ] && last "$D"'; done
clone "$D/one"; echo x > "$D/a.json"; run "$D/one" "$D"; t "a clone and its folder, with another file" '[ $rc = 0 ] && last "$D (clones gone; other files that are still there: a.json)"'
clone "$D/one"; touch "$D"/{b,c,d,e,f,g}.json; run "$D"; t "more than five other files are counted" '[ $rc = 0 ] && last "$D (clones gone; other files that are still there: a.json, b.json, c.json, d.json, e.json and 2 more)"'
rm "$D"/*.json; rmdir "$D"
clone "$D"; run "$D"; t "the folder is the clone" '[ $rc = 0 ] && [ ! -e "$D" ] && last "$D"'
clone "$D/own/one"; run "$D/"; t "a clone one level deeper" '[ $rc = 0 ] && [ ! -e "$D" ] && last "$D"'
clone "$D/a b"; clone "$T/tmp/z/one"; run "$D" "$T/tmp/z"; t "two folders, and a name with a space" '[ $rc = 0 ] && [ ! -e "$D" ] && [ ! -e "$T/tmp/z" ] && last "$D; $T/tmp/z"'
clone "$D/one"; echo '{}' > "$D/search.json"; run "$D"; t "other files stay and are named" '[ $rc = 0 ] && [ ! -e "$D/one" ] && [ -e "$D/search.json" ] && last "$D (clones gone; other files that are still there: search.json)"'
rm "$D/search.json"; rmdir "$D"

# kept <reason>: exit 1, the clone is whole, the line says that it is still there
kept() { [ $rc = 1 ] && [ -e "$C/skills/SKILL.md" ] && [ -d "$C/.git" ] && has "Do not force it" && last "NO, still on this machine: $C ($1)."; }
OWN="it has a commit that no branch of its origin has"; SET="its settings could run a program, so it was not checked for changes"
new() { n=$((${n:-0}+1)); C="$T/tmp/k$n/one"; clone "$C" "$@"; }
new; echo mine > "$C/notes.md"; run "$T/tmp/k$n"; t "a new file" 'kept "it has files that its origin does not have, or changed files"'
new; echo mine >> "$C/skills/SKILL.md"; run "$T/tmp/k$n"; t "a changed file" 'kept "it has files that its origin does not have, or changed files"'
new; git -C "$C" config status.showUntrackedFiles no; echo mine > "$C/notes.md"; run "$T/tmp/k$n"; t "a new file that the settings hide" 'kept "it has files that its origin does not have, or changed files"'
new; echo mine > "$C/my.log"; run "$T/tmp/k$n"; t "an ignored file" 'kept "it has files that its origin does not have, or changed files"'
new; echo mine >> "$C/skills/SKILL.md"; G -C "$C" commit -q --no-verify -am mine; run "$T/tmp/k$n"; t "a commit of your own" 'kept "$OWN"'
new; git -C "$C" checkout -q -b side; echo mine >> "$C/skills/SKILL.md"; G -C "$C" commit -q --no-verify -am mine; git -C "$C" checkout -q -; run "$T/tmp/k$n"; t "a commit on another branch" 'kept "$OWN"'
detached() { new; git -C "$C" checkout -q --detach; echo mine >> "$C/skills/SKILL.md"; G -C "$C" commit -q --no-verify -am mine; }
detached; git -C "$C" tag keep; git -C "$C" checkout -q -; run "$T/tmp/k$n"; t "a commit that only a tag names" 'kept "$OWN"'
detached; git -C "$C" checkout -q -; run "$T/tmp/k$n"; t "a commit that only the log names" 'kept "$OWN"'
new; git -C "$C" config filter.evil.clean "touch $T/ran; cat"; echo '*.md filter=evil' > "$C/.git/info/attributes"; sed 's/x/z/' "$C/skills/SKILL.md" > "$T/s"; cat "$T/s" > "$C/skills/SKILL.md"
run "$T/tmp/k$n"; t "a filter in its settings is not run" 'kept "$SET" && [ ! -e "$T/ran" ]'
new; git -C "$C" config extensions.worktreeConfig true; git -C "$C" config --worktree filter.evil.clean cat; run "$T/tmp/k$n"; t "a filter in the settings of the worktree" 'kept "$SET"'
clone "$D/one"; git -C "$D/one" sparse-checkout set docs; run "$D"; t "a sparse clone" '[ $rc = 0 ] && [ ! -e "$D" ]'
new; git -C "$C" config include.path "$T/more"; run "$T/tmp/k$n"; t "settings that include others" 'kept "$SET"'
new; git init -q "$C/skills/in"; run "$T/tmp/k$n"; t "a repository in the clone" 'kept "it holds another repository"'
for k in file link; do new; mv "$C/.git" "$T/git$n"
  if [ $k = file ]; then echo "gitdir: $T/git$n" > "$C/.git"; else ln -s "$T/git$n" "$C/.git"; fi
  run "$T/tmp/k$n"; t "a .git that is a $k" '[ $rc = 1 ] && [ -e "$C/skills/SKILL.md" ] && [ -d "$T/git$n/objects" ] && last "NO, still on this machine: $C (its .git is not a folder)."'; done
run "$C" "$T/tmp/k$n"; t "what stays is named once" '[ $rc = 1 ] && last "NO, still on this machine: $C (its .git is not a folder)."'
new; echo mine >> "$C/skills/SKILL.md"; G -C "$C" stash -q; run "$T/tmp/k$n"; t "a stash" 'kept "it has a stash"'
new "$T/src"; run "$T/tmp/k$n"; t "an origin on this machine" 'kept "its origin is on this machine"'
new "file://$T/src"; run "$T/tmp/k$n"; t "an origin on this machine, as an address" 'kept "its origin is on this machine"'
new; git -C "$C" remote remove origin; run "$T/tmp/k$n"; t "no origin" 'kept "it has no origin"'
new; out="$(cd "$C/skills" && HOME="$T/home" TMPDIR="$T/tmp" bash "$S" "$C" 2>&1)"; rc=$?; t "the current folder is in the clone" 'kept "it holds the current folder"'
new; clone "$T/tmp/k$n/two"; echo mine > "$C/notes.md"; run "$T/tmp/k$n"; t "one clone goes, the other stays" '[ $rc = 1 ] && [ ! -e "$T/tmp/k$n/two" ] && kept "it has files that its origin does not have, or changed files"'
new; run "$T/tmp/none" "$T/tmp/k$n"; t "one folder is wrong, the other is removed" '[ $rc = 1 ] && [ ! -e "$C" ] && last "Not found, so not checked: $T/tmp/none. Removed: $T/tmp/k$n."'
if [ "$(id -u)" != 0 ]; then # root removes everything
  new; chmod 500 "$C/skills"; run "$T/tmp/k$n"; t "a removal that fails is not reported as done" '[ $rc = 1 ] && [ -e "$C" ] && last "NO, still on this machine: $C (the removal failed)."'
fi

# Folders that are never touched
O="$T/outside/one"; clone "$O"
C="$O"; run "$T/outside"; t "outside the temporary folder" '[ $rc = 1 ] && [ -e "$O/skills/SKILL.md" ] && last "NO, still on this machine: $T/outside (not inside the temporary folder of this machine)."'
run "$T/tmp"; t "the temporary folder itself" '[ $rc = 1 ] && [ -d "$T/tmp" ] && has "not inside the temporary folder"'
run "$T/tmp/../outside"; t "a path that leaves the temporary folder" '[ $rc = 1 ] && [ -e "$O/skills/SKILL.md" ] && has "not inside the temporary folder"'
ln -s "$T/outside" "$T/tmp/ln"; run "$T/tmp/ln"; t "a link to a folder outside" '[ $rc = 1 ] && [ -e "$O/skills/SKILL.md" ] && has "a link, not a folder"'
new; ln -s "$T/tmp/k$n" "$T/tmp/lk"; for a in "$T/tmp/lk" "$T/tmp/lk/" "$T/tmp/lk//" "$T/tmp/lk/./"; do run "$a"; t "a link to a folder inside: ${a#"$T"}" '[ $rc = 1 ] && [ -e "$C/skills/SKILL.md" ] && has "a link, not a folder"'; done
mkdir "$T/tmp/l2"; ln -s "$O" "$T/tmp/l2/one"; ln -s "$T/outside" "$T/tmp/l2/deep"; run "$T/tmp/l2"; t "links to clones outside, in a folder inside" '[ $rc = 1 ] && [ -e "$O/skills/SKILL.md" ] && has "no clone in it"'
mkdir "$T/tmp/plain"; echo mine > "$T/tmp/plain/a.txt"; run "$T/tmp/plain"; t "a folder without a clone" '[ $rc = 1 ] && [ -e "$T/tmp/plain/a.txt" ] && has "no clone in it"'
out="$(cd "$T/ws" && HOME="$T/outside/one" TMPDIR="$T/outside" bash "$S" "$O" 2>&1)"; rc=$?; t "a TMPDIR that holds the home folder is not used" '[ $rc = 1 ] && [ -e "$O/skills/SKILL.md" ] && has "not inside the temporary folder"'
out="$(cd "$T/ws" && HOME="$T/home" TMPDIR=/ bash "$S" "$S/../../../.." 2>&1)"; rc=$?; t "a TMPDIR that is the root is not used" '[ $rc = 1 ] && [ -e "$S" ]'

for a in '' '--force' '-r'; do run ${a:+"$a"}; t "usage: ${a:-no folder}" '[ $rc = 64 ] && has "usage:"'; done
run --help; t "help" '[ $rc = 0 ] && has "Usage: remove-clones.sh"'

echo "remove-clones.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
