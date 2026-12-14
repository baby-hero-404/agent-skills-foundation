#!/usr/bin/env bash
# Tests of scripts/check-copies.sh: success and failure paths. Run: bash scripts/check-copies.test.sh
# Works only in a temporary folder; needs bash and coreutils.

S="$(cd "$(dirname "$0")/../.." && pwd)/scripts/check-copies.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

mkdir -p "$T/skills/a/scripts" "$T/skills/b/scripts" "$T/skills/a/references" "$T/skills/b/references" "$T/skills/c/references"
echo 'same' > "$T/skills/a/scripts/x.sh"; cp "$T/skills/a/scripts/x.sh" "$T/skills/b/scripts/x.sh"
echo 'doc' > "$T/skills/a/references/d.md"; cp "$T/skills/a/references/d.md" "$T/skills/b/references/d.md"
echo 'only one' > "$T/skills/c/references/own.md"

t "identical copies pass" 'out="$(bash "$S" "$T")"; [ $? -eq 0 ] && grep -q "2 groups, all identical" <<<"$out"'
echo 'drift' >> "$T/skills/b/references/d.md"
t "a drifted copy fails and is named" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "differs: d.md" <<<"$out" && grep -q "skills/b/references/d.md" <<<"$out"'
t "the unchanged group is not reported" '! grep -q "differs: x.sh" <<<"$out"'
echo 'one' > "$T/skills/a/references/my doc.md"
echo 'two' > "$T/skills/b/references/my doc.md"
t "divergent filename with spaces is reported intact" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "differs: my doc.md" <<<"$out"'
rm "$T/skills/a/references/my doc.md" "$T/skills/b/references/my doc.md"
cp "$T/skills/a/references/d.md" "$T/skills/b/references/d.md"   # undo the drift of the tests above
# ---- copies outside skills/: packs, example profiles and extensions (pre-release-hardening D5)
mkdir -p "$T/packs/p/s1/scripts" "$T/examples/e/skills/s2/scripts" "$T/extensions/x/skills/s3/scripts"
echo 'git' > "$T/packs/p/s1/scripts/g.sh"; cp "$T/packs/p/s1/scripts/g.sh" "$T/examples/e/skills/s2/scripts/g.sh"; cp "$T/packs/p/s1/scripts/g.sh" "$T/extensions/x/skills/s3/scripts/g.sh"
t "identical copies across packs, examples and extensions pass and are counted" 'out="$(bash "$S" "$T")"; [ $? -eq 0 ] && grep -q "3 groups, all identical" <<<"$out"'
echo 'drift' >> "$T/packs/p/s1/scripts/g.sh"
t "a drifted copy in packs/ fails and is named" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "differs: g.sh" <<<"$out" && grep -q "packs/p/s1/scripts/g.sh" <<<"$out"'
cp "$T/examples/e/skills/s2/scripts/g.sh" "$T/packs/p/s1/scripts/g.sh"
echo 'drift' >> "$T/examples/e/skills/s2/scripts/g.sh"
t "a drifted copy in examples/ fails and is named" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "examples/e/skills/s2/scripts/g.sh" <<<"$out"'
cp "$T/packs/p/s1/scripts/g.sh" "$T/examples/e/skills/s2/scripts/g.sh"
echo 'drift' >> "$T/extensions/x/skills/s3/scripts/g.sh"
t "a drifted copy in extensions/ fails and is named" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "extensions/x/skills/s3/scripts/g.sh" <<<"$out"'
cp "$T/packs/p/s1/scripts/g.sh" "$T/extensions/x/skills/s3/scripts/g.sh"
echo 'other' > "$T/packs/p/s1/scripts/x.sh"
t "a pack file with the name of a skills/ file but other content fails" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "differs: x.sh" <<<"$out"'
rm "$T/packs/p/s1/scripts/x.sh"
mkdir -p "$T/packs/p/s1/assets"; echo 'a' > "$T/packs/p/s1/assets/z.txt"; mkdir -p "$T/examples/e/skills/s2/assets"; echo 'b' > "$T/examples/e/skills/s2/assets/z.txt"
t "only scripts/ and references/ count: other folders may share a name" 'out="$(bash "$S" "$T")"; [ $? -eq 0 ]'
mkdir -p "$T/examples/e/not-a-skill/scripts"; echo 'a' > "$T/examples/e/not-a-skill/scripts/q.sh"; mkdir -p "$T/examples/e/other/scripts"; echo 'b' > "$T/examples/e/other/scripts/q.sh"
t "examples/ files outside skills/ are not skill copies" 'out="$(bash "$S" "$T")"; [ $? -eq 0 ]'
rm -rf "$T/packs" "$T/examples" "$T/extensions"
t "a repository with only skills/ still works" 'out="$(bash "$S" "$T")"; [ $? -eq 0 ] && grep -q "2 groups, all identical" <<<"$out"'
t "no skills folder: exit 64" 'bash "$S" "$T/skills/a" >/dev/null 2>&1; [ $? -eq 64 ]'
t "too many arguments: exit 64" 'bash "$S" "$T" extra >/dev/null 2>&1; [ $? -eq 64 ]'

mkdir -p "$T/badbin"
printf '#!/usr/bin/env bash\nexit 1\n' > "$T/badbin/sha256sum"
chmod +x "$T/badbin/sha256sum"
t "sha256sum failure exits 1 and does not report success" 'out="$(PATH="$T/badbin:$PATH" bash "$S" "$T" 2>&1)"; [ $? -eq 1 ] && ! grep -q "all identical" <<<"$out"'

echo "check-copies.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
