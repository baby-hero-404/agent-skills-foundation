# Working with the Project Context File

Shared by `project-bootstrap` (the source copy), `project-sync` and `context-audit`. Every copy is identical: change the source in `project-bootstrap`, then copy it to the others. The rules behind these commands are C1–C4 in [project-context.md](project-context.md).

Run every command from the repository root. Keep temporary files outside the repository (`mktemp`), and remove them at the end.

## Contents

- [Find the file](#find-the-file)
- [Check the markers](#check-the-markers)
- [Read the anchor](#read-the-anchor)
- [Read a section](#read-a-section)
- [Build a new version](#build-a-new-version)
- [Write and check](#write-and-check)
- [The pointer block](#the-pointer-block)

## Find the file

The context file is read in the working tree: it is the file that will be written. Every path is checked with `safe_path` before it is read or written, `AGENTS.md` included (C1):

```bash
root="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)"
safe_path() {   # safe_path <path from the root>: exit 0 only when it may be read and written
  case "$1" in
    ''|/*|~*|..|../*|*/..|*/../*|.git|.git/*|*/.git|*/.git/*) return 1 ;;
    *.md) ;;
    *) return 1 ;;
  esac
  [ -L "$root/$1" ] && return 1                      # the file itself is a link
  d="$(dirname "$1")"
  while [ ! -d "$root/$d" ]; do                      # the nearest folder that exists
    [ -L "$root/$d" ] && return 1
    d="$(dirname "$d")"
  done
  real="$(cd "$root/$d" && pwd -P)" || return 1
  case "$real/" in
    "$root/.git/"*) return 1 ;;
    "$root/"*) return 0 ;;
    *) return 1 ;;
  esac
}
safe_path AGENTS.md || echo "unsafe: AGENTS.md"     # before the first read of AGENTS.md
safe_path "$file" || echo "unsafe: $file"           # before the first read of the context file
```

Exit 1: do not read or write the file. Report the path and where it leads (`ls -ld <path>`, never its content), and stop.

Then, in this order:

1. Run `safe_path AGENTS.md` **before reading `AGENTS.md`**. Exit 1 (for example `AGENTS.md` is a link to a file outside the repository): stop without reading it. An agent host may have loaded `AGENTS.md` at the start of the session; that is not a read by this run, and its content is still not used.
2. Read `AGENTS.md`, if it exists. A block between `<!-- project-context begin -->` and `<!-- project-context end -->` holds a Markdown link to the context file. Run `safe_path` on that path, then use it.
3. No pointer block: use `docs/project-context.md`, after `safe_path`, if it exists.
4. **The pointer names a file that does not exist:** the repository has no project context. Report the pointer and the missing path.
5. Neither: the repository has no project context. If a search finds another file holding `<!-- context:anchor begin -->`, report its path, and ask before treating it as the context.

## Check the markers

A marker line is exactly the marker text: no space before or after it, no carriage return, nothing else on the line. Every line that looks like a marker must be one of the 12 expected lines, in order:

```bash
markers_ok() {   # markers_ok <file>: exit 0 only when the marker lines are exactly the 12 expected lines, in order
  expected="$(for k in anchor stack commands structure rules boundaries; do printf '<!-- context:%s begin -->\n<!-- context:%s end -->\n' "$k" "$k"; done)"
  [ "$(grep -E '<!--[[:space:]]*context:[a-z]+[[:space:]]+(begin|end)' "$1")" = "$expected" ]
}
markers_ok "$file" || grep -n -E '<!--[[:space:]]*context:[a-z]+[[:space:]]+(begin|end)' "$file" | cat -A   # shows each marker line, with $ at its end
```

The order is `begin` then `end` for each key: `anchor`, `stack`, `commands`, `structure`, `rules`, `boundaries`. Exit 1 means a missing marker, a `begin` with no `end`, a duplicated marker, an `end` before its `begin`, an unknown key, or a marker line with anything else on it (a trailing space shows before the `$`, a carriage return as `^M`). Stop, write nothing, and report the line (C3). Never guess where a section ends. The commands below match marker lines exactly, so they work only after this check passes.

## Read the anchor

```bash
anchor="$(awk '$0 == "<!-- context:anchor begin -->" {f=1; next} $0 == "<!-- context:anchor end -->" {f=0} f' "$file" | grep -oE '\b[0-9a-f]{40}\b' | head -1)"
git rev-parse --verify --quiet "$anchor^{commit}"      # exit 1: the commit is not in this repository
git merge-base --is-ancestor "$anchor" "$sha"          # exit 1: not an ancestor of the target commit
git rev-list --count --no-show-signature "$anchor..$sha"   # commits since the anchor
```

No 40-character SHA in the block, a commit that does not exist, or a commit that is not an ancestor of the target (after a rebase or a squash): the anchor is lost.

## Read a section

```bash
section() { awk -v k="$1" '$0 == "<!-- context:" k " begin -->" {f=1; next} $0 == "<!-- context:" k " end -->" {f=0} f' "$2"; }
section rules "$file"            # the content of one section
section rules "$file" | wc -l    # its size in lines
outside() { awk '/^<!-- context:[a-z]+ begin -->$/ {print; f=1; next} /^<!-- context:[a-z]+ end -->$/ {f=0} !f' "$1"; }
outside "$file"                  # everything people wrote, with the marker lines
inside() { awk '/^<!-- context:[a-z]+ begin -->$/ {f=1} f; /^<!-- context:[a-z]+ end -->$/ {f=0}' "$1"; }
inside "$file"                   # everything skills wrote: the anchor and the six sections, with their markers
```

Limits in lines (C2): `anchor` 2, `stack` 15, `commands` 25, `structure` 40, `rules` 120, `boundaries` 20. The whole file should stay under 250 lines.

## Build a new version

Never edit the context file in place. Build the new version in a temporary file, show it, and replace the file only after approval. Keep `$before`: it is the version the draft was built from, and the write checks against it.

```bash
before="$(mktemp)"; draft="$(mktemp)"
cp "$file" "$before"; cp "$file" "$draft"     # a new context starts from the template instead, and $before stays unset
splice() {   # splice <key> <file with the new content>: replace one section of the draft
  awk -v k="$1" -v src="$2" '
    $0 == "<!-- context:" k " begin -->" {print; while ((getline line < src) > 0) print line; skip=1; next}
    $0 == "<!-- context:" k " end -->" {skip=0}
    !skip' "$draft" > "$draft.tmp" && mv "$draft.tmp" "$draft"
}
```

Write the content of each changed section to its own temporary file, then `splice <key> <that file>`. Splice the anchor last, with two lines: ``Commit: `<full sha>` `` and `Written: <YYYY-MM-DD>`.

Before showing the draft, run both checks, and paste their output into the reply (C3):

```bash
diff -u <(section stack "$before") <(section stack "$draft")    # one per section; no output: unchanged
diff <(outside "$before") <(outside "$draft")                    # text people wrote: must print nothing
```

If the second command prints anything, a line people wrote outside the markers would be lost or changed: do not show the draft as ready and do not write it. Report the lines it prints, and build the draft again from `$before`. For a new context there is no `$before`: compare with the template instead.

## Write and check

Only after the user approved the draft, replace the file in one step (C3). `replace` writes nothing if the file changed since the draft was built, and renames a complete file over the old one, so a failure leaves the old file whole:

```bash
replace() {   # replace <file> <new version> <copy the draft was built from | new>
  f="$1"; new="$2"; seen="$3"
  if [ "$seen" = new ]; then
    { [ -e "$f" ] || [ -L "$f" ]; } && return 2          # a file appeared since the draft
  else
    cmp -s "$seen" "$f" || return 2                       # the file changed since the draft
  fi
  tmp="$(mktemp "$(dirname "$f")/.project-context.XXXXXX")" || return 1
  if [ "$seen" = new ]; then
    cat "$new" > "$tmp" && chmod 644 "$tmp" && ln "$tmp" "$f"       # ln never overwrites a file
  else
    cp -p "$f" "$tmp" && cat "$new" > "$tmp" && mv -f "$tmp" "$f"   # keeps the file's mode; one rename
  fi
  rc=$?; rm -f "$tmp"; return "$rc"
}
safe_path "$file" && replace "$file" "$draft" "$before"      # a new file: replace "$file" "$draft" new
```

For a new file, run `safe_path` first, then create its folder (`mkdir -p "$(dirname "$file")"`).

- **Exit 0:** written. This is the only write to the context file.
- **Exit 2:** the file changed (or appeared) after the draft was built. Nothing was written. Never write on the old approval. Find out what changed:

  ```bash
  cmp -s <(inside "$before") <(inside "$file") && echo "only text people wrote changed"
  ```

  - **Only text people wrote changed** (for example a note added while the draft waited): copy the current file to `$before` again, build the draft again from it with the same section files, show the diffs again (including text outside the markers), and ask again.
  - **The anchor or a generated section changed**, or the markers are broken, or a file appeared where there was none (another sync or a regeneration wrote it meanwhile): the section files describe a base that is gone. Do not rebuild with them: the result would mix two commits. Write nothing, report it, and start again from Step 1 of the calling skill (read the anchor again, list the changes again), or stop if the user prefers.
- **Any other exit:** nothing was replaced. Report it and stop.

Never write the context file with `cp`, `>` or an editor: those write through a link, and a failure halfway leaves half a file. Then check, and report each result:

- The markers, as in [Check the markers](#check-the-markers).
- The anchor block holds the target commit.
- Every section is within its limit.
- `diff <(outside "$before") <(outside "$file")` prints nothing: the text outside the markers is the text of the file just before it was replaced. For a new file, compare with the template instead.
- No `.project-context.*` temporary file is left next to the context file.
- The list of uncommitted changes (the `status` command of `git-reading.md`, when it is allowed) shows only the files this run wrote, plus those that were changed before the run.

Then remove the temporary files outside the repository.

## The pointer block

```markdown
<!-- project-context begin -->
Project context (generated, read before changing structure, commands or rules): [docs/project-context.md](docs/project-context.md)
<!-- project-context end -->
```

- First run `safe_path AGENTS.md`. Exit 1 (for example `AGENTS.md` is a link): do not write it. Show the three lines, and ask the user to add them.
- `AGENTS.md` exists without the block: build the new version in a temporary file (a copy of `AGENTS.md`, one blank line, the block), and write it with `replace AGENTS.md <new version> <copy taken when the draft was built>`. Change nothing else in the file. Exit 2 (`AGENTS.md` changed while the draft waited): run `safe_path AGENTS.md` and read it again. If the block is there now, add nothing; otherwise build the new version again from the current file, show it, and ask again.
- `AGENTS.md` does not exist: `replace AGENTS.md <file holding only the block> new`.
- The block exists: leave it as it is, and use the path it names, after `safe_path`.
