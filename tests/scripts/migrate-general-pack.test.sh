#!/usr/bin/env bash
# D10: a project that installed the old pack before updating Foundation.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd -P)
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
foundation="$temp/foundation"
mkdir -p "$foundation/scripts" "$foundation/packs/engineering" "$foundation/packs/general"
cp -R "$repo/adapters" "$foundation/adapters"
cp "$repo/scripts/migrate-general-pack.py" "$foundation/scripts/"
adapter="$foundation/adapters/adapter.sh"
migration="$foundation/scripts/migrate-general-pack.py"
old="$foundation/packs/engineering"
new="$foundation/packs/general"
for skill in "$old/brainstorm" "$old/grill-me" "$old/verification-before-completion" \
            "$foundation/skills/project-analysis" "$temp/extension/other"; do
    mkdir -p "$skill"
    printf 'old %s\n' "${skill##*/}" > "$skill/SKILL.md"
done

for mode in symlink copy; do
    project="$temp/project $mode"
    mkdir "$project"
    for source in "$foundation/skills" "$old" "$temp/extension"; do
        bash "$adapter" install --agent codex --source "$source" --root "$project" --mode "$mode" --yes
    done
done
copy_root="$temp/project copy"
original="$temp/expected-edit"
printf 'local edit\r\nno trailing newline' > "$original"
cp "$original" "$copy_root/.agents/skills/grill-me/SKILL.md"

mv "$old/brainstorm" "$old/grill-me" "$new/"
printf 'updated in Foundation\n' > "$new/grill-me/SKILL.md"
broken="$temp/project symlink/.agents/skills/grill-me"
[[ -L "$broken" && ! -e "$broken" ]]

# A user who replaced a link since installation keeps that link and its record.
refused="$temp/replaced link"
cp -R "$temp/project symlink" "$refused"
ln -sfn "$temp/extension/other" "$refused/.agents/skills/brainstorm"
cp "$refused/.agents/.foundation-adapter-manifest.json" "$temp/before-refusal.json"
if python3 "$migration" --root "$refused"; then echo "expected refusal" >&2; exit 1; fi
[[ $(readlink "$refused/.agents/skills/brainstorm") == "$temp/extension/other" ]]
cmp "$temp/before-refusal.json" "$refused/.agents/.foundation-adapter-manifest.json"

for mode in symlink copy; do
    project="$temp/project $mode"
    before="$temp/before-$mode.json"
    cp "$project/.agents/.foundation-adapter-manifest.json" "$before"
    python3 "$migration" --root "$project" > "$temp/migration.log"
    if [[ "$mode" == copy ]]; then
        backup="$project/.foundation-general-backup/.agents/skills/grill-me"
        grep -Fx "Backup: $backup" "$temp/migration.log"
        cmp "$original" "$backup/SKILL.md"
    fi
    python3 "$migration" --root "$project"  # retry after completion
    check=$(bash "$adapter" check --root "$project")
    [[ $(grep -c '^OK ' <<< "$check") == 5 ]]
    if grep -qv '^OK ' <<< "$check"; then echo "$check" >&2; exit 1; fi
    for name in brainstorm grill-me; do
        cmp "$new/$name/SKILL.md" "$project/.agents/skills/$name/SKILL.md"
    done
    python3 - "$before" "$project/.agents/.foundation-adapter-manifest.json" "$new" <<'PY'
import json
from pathlib import Path
import sys

before, after = [json.loads(Path(path).read_text())["entries"] for path in sys.argv[1:3]]
assert before.keys() == after.keys()
for key, entry in after.items():
    name = Path(key).name
    if name in ("brainstorm", "grill-me"):
        assert entry["source_dir"] == str(Path(sys.argv[3]) / name)
        for field in ("kind", "adapters", "owner"):
            assert entry[field] == before[key][field]
    else:
        assert entry == before[key]
PY
done
# A run killed after the copy was moved but before the manifest was saved leaves a lock and a half-done state; running again finishes.
mkdir -p "$old/brainstorm"; printf 'old brainstorm\n' > "$old/brainstorm/SKILL.md"
crash="$temp/project crash"
mkdir "$crash"
bash "$adapter" install --agent codex --source "$old" --root "$crash" --skill brainstorm --mode copy --yes
rm -rf "$old/brainstorm"
rc=0
python3 - "$foundation" "$crash" <<'PY' || rc=$?
import importlib.util
import os
from pathlib import Path
import sys

root = Path(sys.argv[1])
spec = importlib.util.spec_from_file_location("migrate_general_pack", root / "scripts/migrate-general-pack.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
module.manifest.save_manifest = lambda *args, **kwargs: os._exit(137)  # the process dies here
module.migrate(Path(sys.argv[2]).resolve())
PY
[[ $rc == 137 ]]
[[ -d "$crash/.agents/.foundation-adapter-manifest.lock" ]]  # the dead process left its lock
python3 "$migration" --root "$crash"
[[ ! -e "$crash/.agents/.foundation-adapter-manifest.lock" ]]
check=$(bash "$adapter" check --root "$crash")
if grep -qv '^OK ' <<< "$check"; then echo "$check" >&2; exit 1; fi
cmp "$new/brainstorm/SKILL.md" "$crash/.agents/skills/brainstorm/SKILL.md"
echo "general pack migration: broken links, edited copies, unrelated installations retry and a run killed before saving the manifest passed"
