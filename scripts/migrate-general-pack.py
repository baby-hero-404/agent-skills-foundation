"""One-time D10 migration for installations from this Foundation checkout."""
import argparse
import os
from pathlib import Path
import sys
import tempfile

FOUNDATION = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True
sys.path.insert(0, str(FOUNDATION / "adapters/lib"))
import manifest


def migrate_copy(root, rel, dest, source):
    # Keep the entire old directory, including edits, extra files and deletions.
    backup_root = root / ".foundation-general-backup"
    backup = backup_root / rel
    if backup.is_symlink() or any(p.is_symlink() for p in backup.parents if p.is_relative_to(root)):
        raise ValueError(f"unsafe backup path: {backup}")
    if dest.is_symlink() or (dest.exists() and not dest.is_dir()):
        raise ValueError(f"expected an installed directory: {dest}")
    if backup.exists() and not backup.is_dir():
        raise ValueError(f"expected a backup directory: {backup}")
    if not backup.exists() and not dest.is_dir():
        raise ValueError(f"installed copy missing: {dest}")

    with tempfile.TemporaryDirectory(dir=dest.parent) as stage:
        fresh = Path(stage) / "copy"
        hashes = manifest.copy_skill_tree(source, fresh)
        if backup.exists() and dest.exists():
            # A prior run may have installed the new copy before saving its manifest.
            if manifest.tree_hashes(dest) != hashes:
                raise ValueError(f"both installed copy and backup exist; inspect {dest} and {backup}")
        else:
            if dest.exists():
                backup_root.mkdir(mode=0o700, exist_ok=True)
                backup.parent.mkdir(parents=True, exist_ok=True)
                dest.rename(backup)
            print(f"Backup: {backup}", flush=True)
            fresh.rename(dest)
    return hashes


def migrate(root):
    mpath = root / manifest.MANIFEST_REL
    if mpath.parent.is_symlink() or mpath.is_symlink() or not mpath.is_file():
        raise ValueError(f"expected a local adapter manifest: {mpath}")
    with manifest.ManifestLock(root):
        data = manifest.load_manifest(root, require_exists=True)
        moved = 0
        for rel, entry in data["entries"].items():
            name = Path(rel).name
            if name not in ("brainstorm", "grill-me"):
                continue
            old = FOUNDATION / "packs/engineering" / name
            if entry.get("source_dir") != str(old):
                continue
            if Path(rel).parent not in (Path(".agents/skills"), Path(".claude/skills"), Path(".gemini/config/skills")):
                raise ValueError(f"unexpected install location: {rel}")
            dest = root / rel
            source = FOUNDATION / "packs/general" / name
            for ok, message in (manifest.check_dest_in_root(root, dest),
                                manifest.check_source_skill(source.parent, source)):
                if not ok:
                    raise ValueError(message)
            if entry["kind"] == "symlink":
                if entry.get("target") != str(old) or not dest.is_symlink() or dest.resolve() not in (old, source):
                    raise ValueError(f"link no longer matches installation: {dest}")
                with tempfile.TemporaryDirectory(dir=dest.parent) as stage:
                    link = Path(stage) / name
                    link.symlink_to(source)
                    os.replace(link, dest)
                entry["target"] = str(source)
            elif entry["kind"] == "dir_copy":
                entry["sha256"] = migrate_copy(root, rel, dest, source)
            else:
                raise ValueError(f"unexpected installation kind at {dest}")
            entry["source_dir"] = str(source)
            manifest.save_manifest(root, data)
            moved += 1
            print(f"Moved: {rel} -> {source}")
        if not moved:
            print("No entries from this checkout's old engineering pack to migrate.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, required=True, help="existing installation root")
    try:
        migrate(parser.parse_args().root.resolve(strict=True))
    except (OSError, ValueError, manifest.AdapterError) as error:
        sys.exit(str(error))
