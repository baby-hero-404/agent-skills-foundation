#!/usr/bin/env bash
# Tests of scripts/check-pins.sh: success and failure paths. Run: bash scripts/check-pins.test.sh
# Works only in a temporary folder; needs bash and coreutils.

S="$(cd "$(dirname "$0")/../.." && pwd)/scripts/check-pins.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

dir_sha() { (cd "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum) | sha256sum | awk '{print $1}'; }

t "no packs directory passes" 'out="$(bash "$S" "$T")"; [ $? -eq 0 ] && grep -q "0 packs, ok" <<<"$out"'

mkdir -p "$T/packs/starter/demo"
printf -- '---\nname: demo\ndescription: demo\n---\n' > "$T/packs/starter/demo/SKILL.md"
sha="$(dir_sha "$T/packs/starter/demo")"
commit="22f0b463e7a5e579904dd6211a520321035526f7"
cat > "$T/packs/starter/pins.md" <<EOF
# Pins
| skill | repo | commit | license | sha256 |
| --- | --- | --- | --- | --- |
| \`demo\` | \`https://github.com/example/repo\` | \`$commit\` | MIT | \`$sha\` |
EOF

t "matching pin passes" 'out="$(bash "$S" "$T")"; [ $? -eq 0 ] && grep -q "1 packs, 1 pinned skills ok" <<<"$out"'

echo "extra" > "$T/packs/starter/demo/Additional Notes.md"
t "file with spaces fails old pin" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "sha256 mismatch: starter/demo" <<<"$out"'
sha_sp="$(dir_sha "$T/packs/starter/demo")"
sed -i "s/$sha/$sha_sp/" "$T/packs/starter/pins.md"
t "file with spaces passes when re-pinned" 'out="$(bash "$S" "$T")"; [ $? -eq 0 ] && grep -q "1 packs, 1 pinned skills ok" <<<"$out"'
rm "$T/packs/starter/demo/Additional Notes.md"
sed -i "s/$sha_sp/$sha/" "$T/packs/starter/pins.md"

ln -s SKILL.md "$T/packs/starter/demo/link.md"
t "in-tree symlink fails pin check" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "non-regular file" <<<"$out"'
rm "$T/packs/starter/demo/link.md"

mkdir -p "$T/badbin"
printf '#!/usr/bin/env bash\nexit 1\n' > "$T/badbin/sha256sum"
chmod +x "$T/badbin/sha256sum"
t "sha256sum failure fails instead of passing" 'out="$(PATH="$T/badbin:$PATH" bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "hash error: starter/demo" <<<"$out"'

echo "local edit" >> "$T/packs/starter/demo/SKILL.md"
t "modified pinned skill fails and names skill" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "sha256 mismatch: starter/demo" <<<"$out"'

sed -i 's/22f0b463e7a5e579904dd6211a520321035526f7/short/' "$T/packs/starter/pins.md"
t "short commit hash fails" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "invalid commit: starter/demo" <<<"$out"'

rm -rf "$T/packs/starter/demo"
t "missing skill directory fails" 'out="$(bash "$S" "$T")"; [ $? -eq 1 ] && grep -q "missing: starter/demo" <<<"$out"'

# a skill the README declares Adopt must have a row in pins.md
T2="$(mktemp -d)"; trap 'rm -rf "$T" "$T2"' EXIT
mkdir -p "$T2/packs/p/adopted"; printf -- '---\nname: adopted\ndescription: x\n---\n' > "$T2/packs/p/adopted/SKILL.md"
printf '| Skill | Phương thức |\n| --- | --- |\n| `adopted` | Adopt |\n' > "$T2/packs/p/README.md"
t "Adopt skill without pins.md fails" 'out="$(bash "$S" "$T2")"; [ $? -eq 1 ] && grep -q "missing pins.md: p/adopted" <<<"$out"'
printf '# Pins\n\n| skill | repo | commit | license | sha256 |\n| --- | --- | --- | --- | --- |\n' > "$T2/packs/p/pins.md"
t "Adopt skill with a header-only pins.md fails" 'out="$(bash "$S" "$T2")"; [ $? -eq 1 ] && grep -q "no pin: p/adopted" <<<"$out"'
printf '| Skill | Phương thức |\n| --- | --- |\n| `own` | Create |\n' > "$T2/packs/p/README.md"
rm "$T2/packs/p/pins.md"
t "a skill that is not Adopt needs no pin" 'out="$(bash "$S" "$T2")"; [ $? -eq 0 ] && grep -q "0 packs, ok" <<<"$out"'

t "too many arguments: exit 64" 'bash "$S" "$T" extra >/dev/null 2>&1; [ $? -eq 64 ]'

echo "check-pins.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]