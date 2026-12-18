#!/usr/bin/env bash
# Tests of scripts/changes.sh: success and refusal paths, and proof that no program named by the repository runs.
# Works only in a temporary folder; needs bash, coreutils, awk, grep and git.
# Spec: docs/openspecs/pre-release-hardening/design.md section 4 and specs.md (code-review, dev-pr-note).
ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
S="$ROOT/packs/engineering/code-review/scripts/changes.sh"
GR="$ROOT/skills/project-analysis/scripts/git-read.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
G() { git -C "$R" -c user.name=t -c user.email=t@t "$@"; }
run() { out="$(cd "$R" && bash "$S" "$@" 2>&1)"; rc=$?; }
has() { printf '%s\n' "$out" | grep -q -F -- "$1"; }
hasx() { printf '%s\n' "$out" | grep -q -x -- "$1"; }
TAB=$'\t'

# A program the repository could name; it leaves a marker if it ever runs.
printf '#!/bin/sh\ntouch "%s/marker"\nexit 0\n' "$T" > "$T/m.sh"; chmod +x "$T/m.sh"
marker() { [ -e "$T/marker" ]; }

new_repo() { R="$T/$1"; rm -rf "$R"; mkdir -p "$R"; git -C "$R" init -q -b main; }

# ---- history: main has c1; feature has two commits on top of it
new_repo h
printf 'one\ntwo\n' > "$R/a.txt"; printf 'old name\n' > "$R/old.txt"; printf 'keep\n' > "$R/keep.txt"
G add -A; G commit -qm c1
G checkout -q -b feature
printf 'one\nTWO\n' > "$R/a.txt"; printf 'new file\n' > "$R/b.txt"; G mv old.txt renamed.txt; G add -A; G commit -qm "change a, add b, rename"
printf 'API_KEY=fake\n' > "$R/.env"; mkdir "$R/config"; printf 'k: v\n' > "$R/config/secret.yml"; printf 'fine\n' > "$R/ok.txt"; G add -f -A; G commit -qm "add env, secret and ok"

run range main feature
ok "$([ $rc = 0 ] && hasx 'commits: 2'; echo $?)" "range: counts the commits (got: $out)"
ok "$(has 'change a, add b, rename' && has 'add env, secret and ok'; echo $?)" "range: lists the commit subjects"
ok "$(hasx "M${TAB}a.txt" && hasx "A${TAB}b.txt" && hasx "A${TAB}ok.txt"; echo $?)" "range: lists changed files with their status"
ok "$(printf '%s\n' "$out" | grep -q -E "^R[0-9]*${TAB}old.txt${TAB}renamed.txt|old.txt.*renamed.txt"; echo $?)" "range: shows a rename"
ok "$(hasx 'secret: .env (not read)' && hasx 'secret: config/secret.yml (not read)'; echo $?)" "range: a secret-looking name is marked not read"
ok "$(! printf '%s\n' "$out" | grep -q -E "^[AM]${TAB}(\.env|config/secret.yml)$"; echo $?)" "range: a secret-looking name is not also listed as a plain file"
G checkout -q feature
run range main
ok "$([ $rc = 0 ] && hasx 'commits: 2'; echo $?)" "range: the head defaults to HEAD"
run range feature feature
ok "$([ $rc = 1 ] && has 'no commits on feature since feature'; echo $?)" "range: zero commits is refused with a message (got: $out)"
run range feature main
ok "$([ $rc = 1 ] && has 'no commits on main since feature'; echo $?)" "range: a base ahead of the head has no commits (got: $out)"
run range nope feature
ok "$([ $rc = 1 ] && has 'not a commit: nope'; echo $?)" "range: a base that is not a commit is refused (got: $out)"
run range main nope
ok "$([ $rc = 1 ] && has 'not a commit: nope'; echo $?)" "range: a head that is not a commit is refused (got: $out)"
run range -x feature
ok "$([ $rc = 1 ] && has 'not a commit: -x'; echo $?)" "range: an argument that looks like an option is refused (got: $out)"
G checkout -q --orphan lonely; G rm -rqf . >/dev/null 2>&1; printf 'x\n' > "$R/x.txt"; G add x.txt; G commit -qm lonely
run range main lonely
ok "$([ $rc = 1 ] && has 'no common ancestor'; echo $?)" "range: two unrelated histories are refused (got: $out)"
G checkout -q feature

# ---- diff of one file between two commits
run diff range main feature a.txt
ok "$([ $rc = 0 ] && has '-two' && has '+TWO'; echo $?)" "diff range: shows the change of a file (got: $out)"
run diff range main feature b.txt
ok "$([ $rc = 0 ] && has '+new file'; echo $?)" "diff range: a file added on the head shows only additions (got: $out)"
run diff range feature main b.txt
ok "$([ $rc = 0 ] && has '-new file'; echo $?)" "diff range: a file missing on the head shows only deletions (got: $out)"
run diff range main feature keep.txt
ok "$([ $rc = 0 ] && has 'no difference'; echo $?)" "diff range: an unchanged file says so (got: $out)"
run diff range main feature .env
ok "$([ $rc = 1 ] && has 'refused: secret name' && ! has 'API_KEY'; echo $?)" "diff range: .env is refused and its content is not printed (got: $out)"
run diff range main feature config/secret.yml
ok "$([ $rc = 1 ] && has 'refused: secret name' && ! has 'k: v'; echo $?)" "diff range: secret.yml is refused (got: $out)"
run diff range main feature nothere.txt
ok "$([ $rc = 1 ] && has 'refused: not found'; echo $?)" "diff range: a path on neither side is refused (got: $out)"
for bad in ../a.txt /etc/passwd -x 'a/../b.txt' ''; do
  run diff range main feature "$bad"
  ok "$([ $rc = 1 ] && has 'refused: bad path'; echo $?)" "diff range: the path '$bad' is refused (got: $out)"
done
run diff range main feature $'a\nb.txt'
ok "$([ $rc = 1 ] && has 'refused: bad path'; echo $?)" "diff range: a path with a line break is refused"
mkdir -p "$R/dir"; printf 'x\n' > "$R/dir/f.txt"; ln -s ../a.txt "$R/lnk"; printf 'a\0b\n' > "$R/bin.dat"
printf 'version https://git-lfs.github.com/spec/v1\noid sha256:abc\nsize 3\n' > "$R/big.lfs"
G update-index --add --cacheinfo 160000,"$(G rev-parse HEAD)",sub; G add -f dir lnk bin.dat big.lfs; G commit -qm specials
run diff range feature HEAD dir
ok "$([ $rc = 1 ] && has 'refused: not a file'; echo $?)" "diff range: a folder is refused (got: $out)"
run diff range feature HEAD lnk
ok "$([ $rc = 1 ] && has 'refused: symlink' && has '../a.txt'; echo $?)" "diff range: a symlink is refused and only its target is shown (got: $out)"
run diff range feature HEAD sub
ok "$([ $rc = 1 ] && has 'refused: submodule'; echo $?)" "diff range: a submodule is refused (got: $out)"
run diff range feature HEAD bin.dat
ok "$([ $rc = 1 ] && has 'refused: binary'; echo $?)" "diff range: a binary file is refused (got: $out)"
run diff range feature HEAD big.lfs
ok "$([ $rc = 1 ] && has 'refused: lfs pointer'; echo $?)" "diff range: a git-lfs pointer is refused (got: $out)"
run diff range feature nope a.txt
ok "$([ $rc = 1 ] && has 'not a commit: nope'; echo $?)" "diff range: a revision that is not a commit is refused (got: $out)"

# Both tips changed the same file. Even if the branch moves after the listing,
# the advertised revisions must describe only the original PR.
new_repo diverged
printf 'first\nsecond\n' > "$R/both.txt"; G add both.txt; G commit -qm common
fork="$(G rev-parse HEAD)"
G checkout -qb topic
printf 'first\ntopic\n' > "$R/both.txt"; G commit -qam topic
tip="$(G rev-parse HEAD)"
G checkout -q main
printf 'upstream\nsecond\n' > "$R/both.txt"; G commit -qam upstream
G checkout -q topic
run range main
from="$(awk '$1=="merge-base:" {print $2}' <<<"$out")"
to="$(awk '$1=="head:" {print $2}' <<<"$out")"
ok "$([ $rc = 0 ] && [ "$from" = "$fork" ] && [ "$to" = "$tip" ] && hasx "M${TAB}both.txt"; echo $?)" "range: names both exact PR endpoints (got: $out)"
printf 'first\nlater\n' > "$R/both.txt"; G commit -qam later
run diff range "$from" "$to" both.txt
ok "$([ $rc = 0 ] && hasx '-second' && hasx '+topic' && ! has 'upstream' && ! has 'later'; echo $?)" "PR diff: neither upstream edits nor later commits belong to the listed change (got: $out)"
run show range "$to" both.txt
ok "$([ $rc = 0 ] && has "2${TAB}topic" && ! has 'later'; echo $?)" "PR line numbers: read the listed head, not the current checkout (got: $out)"

# ---- the working tree has three scopes
new_repo w
printf 'A\n' > "$R/f.txt"; printf 'keep\n' > "$R/g.txt"; G add -A; G commit -qm base
run worktree
ok "$([ $rc = 0 ] && has 'nothing to review'; echo $?)" "worktree: a clean tree has nothing to review (got: $out)"
# H4: HEAD = A, index = B, working tree = A
printf 'B\n' > "$R/f.txt"; G add f.txt; printf 'A\n' > "$R/f.txt"
run worktree
ok "$([ $rc = 0 ] && hasx 'staged:' && hasx 'unstaged:' && hasx 'untracked:'; echo $?)" "worktree: prints the three scopes (got: $out)"
ok "$(printf '%s\n' "$out" | awk '/^staged:/{s=1;next} /^unstaged:/{s=2;next} /^untracked:/{s=3;next} s==1&&/^M\tf.txt$/{a=1} s==2&&/^M\tf.txt$/{b=1} END{exit !(a&&b)}'; echo $?)" "worktree: HEAD=A, index=B, tree=A shows f.txt as staged AND as unstaged (got: $out)"
run diff staged f.txt
ok "$([ $rc = 0 ] && has '-A' && has '+B'; echo $?)" "diff staged: HEAD to index shows the staged change (got: $out)"
run diff unstaged f.txt
ok "$([ $rc = 0 ] && has '-B' && has '+A'; echo $?)" "diff unstaged: index to working tree shows the change back to A (got: $out)"
run diff staged g.txt
ok "$([ $rc = 0 ] && has 'no difference'; echo $?)" "diff staged: an unchanged file says so (got: $out)"
G reset -q --hard
# untracked files
printf 'API_KEY=fake\n' > "$R/.env"; printf 'plain\n' > "$R/notes.txt"; ln -s /etc/hostname "$R/ulink"; printf 'x\n' > "$R/$(printf 'x\nA\tfake')"
run worktree
ok "$(hasx 'secret: .env (not read)'; echo $?)" "worktree: an untracked .env is marked not read (got: $out)"
ok "$(hasx 'notes.txt'; echo $?)" "worktree: an ordinary untracked file is listed"
ok "$(hasx 'link: ulink -> /etc/hostname (not followed)'; echo $?)" "worktree: an untracked symlink is shown with its target and not followed (got: $out)"
ok "$(! printf '%s\n' "$out" | grep -q -E "^A${TAB}fake"; echo $?)" "worktree: a file name with a line break cannot forge a line"
ok "$(! has 'API_KEY'; echo $?)" "worktree: no secret content is printed"
rm -f "$R/x"*; rm -f "$R/ulink"
# a file deleted and a file only added to the index
rm "$R/g.txt"; printf 'n\n' > "$R/new.txt"; G add new.txt
run worktree
ok "$(printf '%s\n' "$out" | awk '/^staged:/{s=1;next} /^unstaged:/{s=2;next} /^untracked:/{s=3;next} s==1&&/^A\tnew.txt$/{a=1} s==2&&/^D\tg.txt$/{b=1} END{exit !(a&&b)}'; echo $?)" "worktree: an added file is staged and a deleted file is unstaged (got: $out)"
run diff unstaged g.txt
ok "$([ $rc = 0 ] && has '-keep'; echo $?)" "diff unstaged: a deleted file shows only deletions (got: $out)"
# the working-tree side of diff unstaged: a tracked regular file replaced by a symlink
printf 'real\n' > "$R/h.txt"; G add h.txt; G commit -qm h; rm "$R/h.txt"; ln -s /etc/hostname "$R/h.txt"
run diff unstaged h.txt
ok "$([ $rc = 1 ] && has 'refused: symlink'; echo $?)" "diff unstaged: a symlink in the working tree is refused (got: $out)"
rm "$R/h.txt"; printf 'real\n' > "$R/h.txt"
mkdir -p "$T/elsewhere"; printf 'outside\n' > "$T/elsewhere/p.txt"; mkdir -p "$R/real"; printf 'in\n' > "$R/real/p.txt"; G add real/p.txt; G commit -qm real
rm -rf "$R/real"; ln -s "$T/elsewhere" "$R/real"
run diff unstaged real/p.txt
ok "$([ $rc = 1 ] && has 'refused: outside' && ! has 'outside$'; echo $?)" "diff unstaged: a parent folder that became a link out of the repository is refused (got: $out)"
rm -f "$R/real"; mkdir -p "$R/real"; printf 'in\n' > "$R/real/p.txt"

# ---- a filter configured by the repository: uncommitted changes are not checked
printf '#!/bin/sh\ntouch "%s/marker"\ncat\n' "$T" > "$T/filter.sh"; chmod +x "$T/filter.sh"
G reset -q --hard; rm -f "$T/marker"
printf '*.txt filter=x\n' > "$R/.gitattributes"; G config filter.x.clean "$T/filter.sh"
printf 'edit\n' >> "$R/f.txt"
run worktree
ok "$([ $rc = 1 ] && has 'Uncommitted changes were not checked' && has 'filter.x.clean'; echo $?)" "worktree: a filter in the repository configuration is refused and named (got: $out)"
ok "$(! marker; echo $?)" "worktree: the filter program did not run"
run diff unstaged f.txt
ok "$([ $rc = 1 ] && has 'Uncommitted changes were not checked'; echo $?)" "diff unstaged: refused too (got: $out)"
ok "$(! marker; echo $?)" "diff unstaged: the filter program did not run"
run diff staged f.txt
ok "$(! marker; echo $?)" "diff staged: the filter program did not run"
G config --unset filter.x.clean

# ---- no program named by the repository runs
# (core.hooksPath=/dev/null is passed as defence in depth: none of these read-only commands runs a hook, so no test can see it)
new_repo p
printf 'a\n' > "$R/a.txt"; printf 'b\n' > "$R/b.txt"; G add -A; G commit -qm one; printf 'a2\n' > "$R/a.txt"; G add -A; G commit -qm two
mkdir -p "$T/hooks"; for h in pre-commit post-checkout post-merge reference-transaction; do cp "$T/m.sh" "$T/hooks/$h"; done
printf '*.txt diff=x\n' > "$R/.gitattributes"
G config core.fsmonitor "$T/m.sh"; G config core.hooksPath "$T/hooks"; G config diff.external "$T/m.sh"
G config diff.x.textconv "$T/m.sh"; G config diff.x.command "$T/m.sh"; G config core.pager "$T/m.sh"; G config pager.diff "$T/m.sh"
G config alias.diff "!$T/m.sh"; G config gpg.program "$T/m.sh"; G config log.showSignature true
printf 'a3\n' > "$R/a.txt"; printf 'new\n' > "$R/c.txt"; G -c core.fsmonitor=false -c core.hooksPath=/dev/null add a.txt
printf 'a4\n' > "$R/a.txt"
rm -f "$T/marker"
for args in "range HEAD~1 HEAD" "diff range HEAD~1 HEAD a.txt" "diff staged a.txt" "worktree" "diff unstaged a.txt"; do
  run $args
  ok "$(! marker; echo $?)" "no repository program ran: changes.sh $args (got: $out)"
  rm -f "$T/marker"
done
run diff unstaged a.txt
ok "$([ $rc = 0 ] && has '+a4'; echo $?)" "with every setting present, the commands still do their job (got: $out)"
ok "$(! marker; echo $?)" "and still ran no repository program"

# ---- an unborn repository (no commit yet)
new_repo u
printf 'first\n' > "$R/f.txt"; G add f.txt; printf 'loose\n' > "$R/l.txt"
run worktree
ok "$([ $rc = 0 ] && printf '%s\n' "$out" | awk '/^staged:/{s=1;next} /^unstaged:/{s=2;next} /^untracked:/{s=3;next} s==1&&/^A\tf.txt$/{a=1} s==3&&/^l.txt$/{b=1} END{exit !(a&&b)}'; echo $?)" "unborn: a staged file is added and a loose file is untracked (got: $out)"
run diff staged f.txt
ok "$([ $rc = 0 ] && has '+first'; echo $?)" "unborn: diff staged shows the file against nothing (got: $out)"
run range HEAD HEAD
ok "$([ $rc = 1 ] && has 'not a commit'; echo $?)" "unborn: range says HEAD is not a commit (got: $out)"

# ---- the secret-name pattern has one source (git-read.sh); this script must not drift from it
a="$(grep -m1 "^SECRET_NAMES=" "$GR")"; b="$(grep -m1 "^SECRET_NAMES=" "$S")"
ok "$([ -n "$a" ] && [ "$a" = "$b" ]; echo $?)" "SECRET_NAMES is identical in changes.sh and git-read.sh"

# ---- nothing is written to the working tree or the index
new_repo n
printf 'a\n' > "$R/a.txt"; G add -A; G commit -qm one; printf 'b\n' > "$R/a.txt"; printf 'u\n' > "$R/u.txt"
before="$(cd "$R" && find . -path ./.git -prune -o -type f -print0 | sort -z | xargs -0 sha256sum | sha256sum)$(sha256sum < "$R/.git/index")"
run worktree; run diff unstaged a.txt; run range HEAD HEAD; run diff staged a.txt
after="$(cd "$R" && find . -path ./.git -prune -o -type f -print0 | sort -z | xargs -0 sha256sum | sha256sum)$(sha256sum < "$R/.git/index")"
ok "$([ "$before" = "$after" ]; echo $?)" "the working tree and the index are byte for byte the same after every command"

# ---- show: one file with the real line numbers of the version that is being reviewed (a staged version exists only in the index)
new_repo s
printf 'import math\n\n\ndef can_register(count):\n    return count <= 5\n' > "$R/reg.py"; G add -A; G commit -qm base
printf 'import math\n\n\ndef can_register(count):\n    return count < 5\n' > "$R/reg.py"; G add reg.py       # index = B
printf 'def can_register(count):\n    return count <= 5\n' > "$R/reg.py"                                    # working tree = a shorter A
run show staged reg.py
ok "$([ $rc = 0 ] && printf '%s\n' "$out" | grep -q -E "^ +5${TAB}    return count < 5$"; echo $?)" "show staged: numbers the lines of the INDEX blob (line 5 is the staged expression) (got: $out)"
ok "$(! has 'count <= 5'; echo $?)" "show staged: nothing of the working tree or HEAD is shown"
ok "$(printf '%s\n' "$out" | head -n 1 | grep -q 'reg.py'; echo $?)" "show: the first line names the file and the version"
run show unstaged reg.py
ok "$([ $rc = 0 ] && printf '%s\n' "$out" | grep -q -E "^ +2${TAB}    return count <= 5$" && ! has 'count < 5'; echo $?)" "show unstaged: numbers the lines of the working tree file (got: $out)"
G add reg.py; G commit -qm two
run show range HEAD~1 reg.py
ok "$([ $rc = 0 ] && printf '%s\n' "$out" | grep -q -E "^ +5${TAB}    return count <= 5$"; echo $?)" "show range: numbers the lines of the blob at a revision (got: $out)"
printf 'no newline at the end' > "$R/nn.txt"; G add nn.txt; G commit -qm nn
run show range HEAD nn.txt
ok "$([ $rc = 0 ] && printf '%s\n' "$out" | grep -q -E "^ +1${TAB}no newline at the end$"; echo $?)" "show: a last line without a newline is numbered"
run show range HEAD~2 nn.txt
ok "$([ $rc = 1 ] && has 'refused: not found'; echo $?)" "show range: a file that is not at that revision is refused (got: $out)"
run show staged nn.txt
ok "$([ $rc = 0 ] && has 'no newline'; echo $?)" "show staged: a file unchanged in the index shows its indexed content"
run show staged missing.txt
ok "$([ $rc = 1 ] && has 'refused: not found'; echo $?)" "show staged: a file that is not in the index is refused (got: $out)"
seq 1 2500 > "$R/long.txt"; G add long.txt; G commit -qm long
run show range HEAD long.txt
ok "$([ $rc = 0 ] && has "cut at 2000 lines" ; echo $?)" "show: a long file is cut at 2000 lines and the cut is stated (got tail: $(printf '%s\n' "$out" | tail -n 1))"
ok "$(printf '%s\n' "$out" | grep -q -E "^ +2000${TAB}2000$" && ! printf '%s\n' "$out" | grep -q -E "^ +2001${TAB}"; echo $?)" "show: line 2000 is shown and line 2001 is not"
printf 'API_KEY=fake\n' > "$R/.env"; mkdir -p "$R/config"; printf 'k: v\n' > "$R/config/secret.yml"; G add -f .env config/secret.yml; G commit -qm secrets
for k in "staged .env" "unstaged .env" "range HEAD config/secret.yml"; do
  run show $k; ok "$([ $rc = 1 ] && has 'refused: secret name' && ! has 'API_KEY' && ! has 'k: v'; echo $?)" "show $k: refused and no content (got: $out)"
done
mkdir -p "$R/dir"; printf 'x\n' > "$R/dir/f.txt"; ln -s ../reg.py "$R/lnk"; printf 'a\0b\n' > "$R/bin.dat"; printf 'version https://git-lfs.github.com/spec/v1\noid sha256:abc\nsize 3\n' > "$R/big.lfs"
G update-index --add --cacheinfo 160000,"$(G rev-parse HEAD)",sub; G add -f dir lnk bin.dat big.lfs; G commit -qm specials
for pair in "dir:not a file" "lnk:symlink" "sub:submodule" "bin.dat:binary" "big.lfs:lfs pointer"; do
  run show range HEAD "${pair%%:*}"; ok "$([ $rc = 1 ] && has "refused: ${pair#*:}"; echo $?)" "show range ${pair%%:*}: refused as ${pair#*:} (got: $out)"
done
for bad in ../a.txt /etc/passwd -x ''; do run show range HEAD "$bad"; ok "$([ $rc = 1 ] && has 'refused: bad path'; echo $?)" "show range: the path '$bad' is refused"; done
run show range nope reg.py; ok "$([ $rc = 1 ] && has 'not a commit: nope'; echo $?)" "show range: a revision that is not a commit is refused"
# a filter in the repository configuration: show unstaged refuses, and no program runs
G reset -q --hard; rm -f "$T/marker"
printf '*.py filter=x\n' > "$R/.gitattributes"; G config filter.x.clean "$T/filter.sh"; printf 'edit\n' >> "$R/reg.py"
run show unstaged reg.py
ok "$([ $rc = 1 ] && has 'Uncommitted changes were not checked' && ! marker; echo $?)" "show unstaged: a filter is refused and the filter program did not run (got: $out)"
run show staged reg.py; run show range HEAD reg.py
ok "$(! marker; echo $?)" "show staged and show range: the filter program did not run"
G config --unset filter.x.clean; rm -f "$R/.gitattributes"; G reset -q --hard
# no repository program runs
rm -f "$T/marker"; G config core.fsmonitor "$T/m.sh"; G config diff.external "$T/m.sh"; G config diff.x.textconv "$T/m.sh"; G config core.pager "$T/m.sh"
printf '*.py diff=x\n' > "$R/.gitattributes"
run show staged reg.py; run show unstaged reg.py; run show range HEAD reg.py
ok "$(! marker; echo $?)" "show: no repository program ran"
G config --unset core.fsmonitor; G config --unset diff.external; G config --unset diff.x.textconv; G config --unset core.pager; rm -f "$R/.gitattributes"

# ---- usage and environment
run; ok "$([ $rc = 64 ]; echo $?)" "no arguments exits 64"
run nope; ok "$([ $rc = 64 ]; echo $?)" "an unknown command exits 64"
run range; ok "$([ $rc = 64 ]; echo $?)" "range without a base exits 64"
run diff; ok "$([ $rc = 64 ]; echo $?)" "diff without a kind exits 64"
run show; ok "$([ $rc = 64 ]; echo $?)" "show without a kind exits 64"
run show sideways a.txt; ok "$([ $rc = 64 ]; echo $?)" "an unknown show kind exits 64"
run show staged; ok "$([ $rc = 64 ]; echo $?)" "show staged without a path exits 64"
run show range HEAD; ok "$([ $rc = 64 ]; echo $?)" "show range without a path exits 64"
run diff sideways a.txt; ok "$([ $rc = 64 ]; echo $?)" "an unknown diff kind exits 64"
run diff staged; ok "$([ $rc = 64 ]; echo $?)" "diff staged without a path exits 64"
run diff range a b; ok "$([ $rc = 64 ]; echo $?)" "diff range without a path exits 64"
run worktree extra; ok "$([ $rc = 64 ]; echo $?)" "worktree with an argument exits 64"
mkdir -p "$T/plain"; out="$(cd "$T/plain" && bash "$S" worktree 2>&1)"; rc=$?
ok "$([ $rc = 1 ] && printf '%s\n' "$out" | grep -q 'not a git repository'; echo $?)" "outside a repository it says so and exits 1 (got: $out)"

echo "changes.sh tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
