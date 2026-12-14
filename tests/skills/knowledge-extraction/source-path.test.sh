#!/usr/bin/env bash
# Tests of scripts/source-path.sh: success and refusal paths. Works only in a temporary folder.
# Spec: docs/openspecs/pre-release-hardening/design.md section 3.
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
S="$ROOT/skills/knowledge-extraction/scripts/source-path.sh"
GR="$ROOT/skills/project-analysis/scripts/git-read.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
run() { out="$(bash "$S" "$@" 2>&1)"; rc=$?; }
has() { printf '%s\n' "$out" | grep -q -- "$1"; }

# Layout: $T/base is the place the user named; $T/base2 shares its prefix; $T/outside holds files that must never be read.
B="$T/base"; mkdir -p "$B/notes" "$B/sub/deep" "$T/base2" "$T/outside"
printf 'We agreed on monthly invoices\n' > "$B/notes/meeting.md"
printf 'in base2\n' > "$T/base2/x.md"
printf 'private\n' > "$T/outside/private.md"
printf 'API_KEY=fake\n' > "$B/.env"; printf 'API_KEY=\n' > "$B/.env.example"
printf 'text\n' > "$B/sub/credentials.txt"
mkdir "$B/folder"; mkfifo "$B/pipe.md"
REAL_B="$(cd -P "$B" && pwd -P)"

# ---- success
run "$B" notes/meeting.md; ok "$([ $rc = 0 ] && [ "$out" = "ok: $REAL_B/notes/meeting.md" ]; echo $?)" "a plain file inside base prints its real path (got: $out)"
run "$B" "$B/notes/meeting.md"; ok "$([ $rc = 0 ] && [ "$out" = "ok: $REAL_B/notes/meeting.md" ]; echo $?)" "an absolute path inside base is accepted (got: $out)"
run "$B" notes/../notes/meeting.md; ok "$([ $rc = 0 ] && has "ok: $REAL_B/notes/meeting.md"; echo $?)" ".. that stays inside base is accepted (got: $out)"
ln -s meeting.md "$B/notes/latest.md"
run "$B" notes/latest.md; ok "$([ $rc = 0 ] && [ "$out" = "ok: $REAL_B/notes/meeting.md" ]; echo $?)" "a final link to a file inside base prints the resolved path (got: $out)"
ln -s ../notes/meeting.md "$B/sub/rel.md"
run "$B" sub/rel.md; ok "$([ $rc = 0 ] && [ "$out" = "ok: $REAL_B/notes/meeting.md" ]; echo $?)" "a relative link target is resolved from the link's folder (got: $out)"
ln -s notes "$B/inner"
run "$B" inner/meeting.md; ok "$([ $rc = 0 ] && [ "$out" = "ok: $REAL_B/notes/meeting.md" ]; echo $?)" "a parent link that stays inside base is accepted (got: $out)"
run "$B" .env.example; ok "$([ $rc = 0 ]; echo $?)" ".env.example may be read, as in git-read.sh (got: $out)"
ln -s "$B" "$T/base-link"
run "$T/base-link" notes/meeting.md; ok "$([ $rc = 0 ] && has "ok: $REAL_B/notes/meeting.md"; echo $?)" "base given as a link is resolved first (got: $out)"

# ---- refusals: the cases the old check (ls -ld on the last component) missed or could not tell
ln -s "$T/outside" "$B/linkdir"
run "$B" linkdir/private.md; ok "$([ $rc = 1 ] && has '^refused: outside' && has "$T/outside/private.md" && ! has 'private$'; echo $?)" "a parent folder that is a link out of base is refused and says where it leads (got: $out)"
ln -s "$T/outside/private.md" "$B/notes/out.md"
run "$B" notes/out.md; ok "$([ $rc = 1 ] && has '^refused: outside'; echo $?)" "a final link out of base is refused (got: $out)"
ln -s linkdir "$B/two-hops"
run "$B" two-hops/private.md; ok "$([ $rc = 1 ] && has '^refused: outside'; echo $?)" "a link to a link out of base is refused (got: $out)"
run "$B" ../outside/private.md; ok "$([ $rc = 1 ] && has '^refused: outside'; echo $?)" ".. that leaves base is refused (got: $out)"
run "$B" notes/../../outside/private.md; ok "$([ $rc = 1 ] && has '^refused: outside'; echo $?)" ".. in the middle that leaves base is refused (got: $out)"
run "$B" "$T/outside/private.md"; ok "$([ $rc = 1 ] && has '^refused: outside'; echo $?)" "an absolute path outside base is refused (got: $out)"
run "$B" "$T/base2/x.md"; ok "$([ $rc = 1 ] && has '^refused: outside'; echo $?)" "a sibling folder that shares the prefix of base is refused (got: $out)"
ln -s "$T/base2" "$B/sibling"
run "$B" sibling/x.md; ok "$([ $rc = 1 ] && has '^refused: outside'; echo $?)" "a parent link to the prefix-sharing sibling is refused (got: $out)"
run "$B" notes/nope.md; ok "$([ $rc = 1 ] && has '^refused: not found'; echo $?)" "a missing file is refused (got: $out)"
run "$B" nodir/nope.md; ok "$([ $rc = 1 ] && has '^refused: not found'; echo $?)" "a missing parent folder is refused (got: $out)"
ln -s gone.md "$B/notes/dangling.md"
run "$B" notes/dangling.md; ok "$([ $rc = 1 ] && has '^refused: not found'; echo $?)" "a link to nothing is refused (got: $out)"
run "$B" folder; ok "$([ $rc = 1 ] && has '^refused: not a regular file'; echo $?)" "a folder is refused (got: $out)"
run "$B" pipe.md; ok "$([ $rc = 1 ] && has '^refused: not a regular file'; echo $?)" "a FIFO is refused and the script does not hang (got: $out)"
run "$B" notes/; ok "$([ $rc = 1 ] && has '^refused: not a regular file'; echo $?)" "a path ending in a slash is refused (got: $out)"

# ---- secret names: the name given, and the name after resolution
run "$B" .env; ok "$([ $rc = 1 ] && has '^refused: secret name' && ! has 'API_KEY'; echo $?)" ".env is refused without printing its content (got: $out)"
run "$B" sub/credentials.txt; ok "$([ $rc = 1 ] && has '^refused: secret name'; echo $?)" "a name containing credential is refused (got: $out)"
ln -s ../.env "$B/notes/plain.md"
run "$B" notes/plain.md; ok "$([ $rc = 1 ] && has '^refused: secret name'; echo $?)" "a plain-looking link to .env inside base is refused (got: $out)"
ln -s secret-key.pem "$B/notes/hop1.md"; ln -s ../notes/hop1.md "$B/notes/hop2.md"; printf 'x\n' > "$B/notes/secret-key.pem"
run "$B" notes/hop2.md; ok "$([ $rc = 1 ] && has '^refused: secret name'; echo $?)" "a link chain that ends at a .pem is refused (got: $out)"
run "$B" sub/CREDENTIALS.TXT; ok "$([ $rc = 1 ] && has '^refused: secret name'; echo $?)" "a secret name in other letter case is refused (got: $out)"
mkdir "$B/secrets"; printf 'ordinary\n' > "$B/secrets/readme.md"
run "$B" secrets/readme.md; ok "$([ $rc = 0 ]; echo $?)" "only the file name counts, as in git-read.sh: a folder named secrets does not block (got: $out)"

# ---- loops and odd paths
ln -s loop-b "$B/loop-a"; ln -s loop-a "$B/loop-b"
run "$B" loop-a; ok "$([ $rc = 1 ] && has '^refused: too many links'; echo $?)" "a link loop is refused (got: $out)"
run "$B" $'notes/mee\nting.md'; ok "$([ $rc = 1 ] && has '^refused'; echo $?)" "a path with a line break is refused (got: $out)"

# ---- usage
run; ok "$([ $rc = 64 ]; echo $?)" "no arguments exits 64"
run "$B"; ok "$([ $rc = 64 ]; echo $?)" "a missing path exits 64"
run "$B" ""; ok "$([ $rc = 64 ]; echo $?)" "an empty path exits 64"
run "$B" a b; ok "$([ $rc = 64 ]; echo $?)" "a third argument exits 64"
run "$T/no-such-base" notes/meeting.md; ok "$([ $rc = 1 ] && has '^refused: base'; echo $?)" "a base that is not a folder is refused (got: $out)"

# ---- the secret-name pattern has one source (git-read.sh); this script must not drift from it
a="$(grep -m1 "^SECRET_NAMES=" "$GR")"; b="$(grep -m1 "^SECRET_NAMES=" "$S")"
ok "$([ -n "$a" ] && [ "$a" = "$b" ]; echo $?)" "SECRET_NAMES is identical in source-path.sh and git-read.sh"

# ---- nothing is written
before="$(cd "$B" && find . -type f -printf '%p %s\n' 2>/dev/null | sort | sha256sum)"
run "$B" notes/meeting.md; run "$B" .env
after="$(cd "$B" && find . -type f -printf '%p %s\n' 2>/dev/null | sort | sha256sum)"
ok "$([ "$before" = "$after" ]; echo $?)" "the script writes nothing"

echo "source-path.sh tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
