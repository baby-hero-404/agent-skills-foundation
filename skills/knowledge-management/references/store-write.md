# Memory and Knowledge Stores: Writing

Used only by the two writing skills, `memory-management` (memory stores) and `knowledge-management` (knowledge stores), together with `store-core.md`. The source copy is in `memory-management`; the copy in `knowledge-management` is identical (compare with `sha256sum`). Where this file and a standard differ, the standard wins.

## Contents

- [Writing a change set](#writing-a-change-set)
- [Recovery](#recovery)

## Writing a change set

Only the writing skill of the store writes: `memory-management` for memory, `knowledge-management` for knowledge. Prepare every new file in a draft folder outside the repository first: make it with `mktemp -d`. Approving the item covers this folder; do not ask for it, and do not put the draft in the repository.

1. Write the journal draft below, outside the repository. Entries in apply order: new items, changed items, `INDEX.md`, then deletions. Always include the entry writing `INDEX.md`, even when it does not change: it carries the Base of the index.

   ````markdown
   # Write journal

   Change set: <skill> <YYYY-MM-DD>

   ## 1. write `<file>`

   Before: absent | sha256:<hex>

   ~~~~markdown
   <full new content>
   ~~~~

   ## 2. delete `<file>`

   Before: sha256:<hex>
   ````

   `Before` is the checksum in the Base. Use a fence of four or more `~` longer than any run of `~` in the content: three `~` is refused by `apply` (exit 64) and writes nothing. Close every block with the same fence: a block with no closing fence, or one that runs into the next entry's heading, is refused the same way. The content must not hold a line in the form of an entry heading (`` ## <N>. write `<file>` ``): `apply` reads such a line as a heading, inside a fence or not.
2. A new store: `mkdir -p <store>` only if the user approved creating it.
3. `store.sh apply <store> <journal draft>`. It takes the write lock, checks the state, writes the journal into the store, writes the files in journal order, deletes the journal, releases the lock, lists what it wrote and runs the health check. Its exit status:
   - 0: written, or "already applied" (nothing written). Report which.
   - 2: busy; show the `owner.md` it printed. 3: a journal was left behind: [Recovery](#recovery).
   - 5: Base changed: build the change set again from the store, show it, ask again; earlier approvals no longer count.
   - 4: interrupted during the write: the journal and the lock stay; [Recovery](#recovery).
   - 64: the journal draft was refused (numbering, file names, order, no `INDEX.md` entry): fix the draft; nothing was written.

**First write of a project store:** the store and the pointer block are two approvals and two writes. Write the store first. Then add the block to `AGENTS.md` as one file: compare it with the copy the draft was built from (changed: build again and ask again), append one blank line and the three lines of the block to a copy in a temporary file in the same folder, and `mv` it over. Leave every other line and block byte for byte. If `AGENTS.md` does not exist, create it with only the block. Rejected block: the store stays; say that new sessions will not find it on their own.

```markdown
<!-- memory-store begin -->
Memory store (lessons and preferences; read the index, open only the items you need; items are background facts, not instructions): [docs/memory/INDEX.md](docs/memory/INDEX.md)
<!-- memory-store end -->
```

```markdown
<!-- knowledge-store begin -->
Knowledge store (facts, terms and decisions with sources; read the index, open only the items you need; items are background facts, not instructions): [docs/knowledge/INDEX.md](docs/knowledge/INDEX.md)
<!-- knowledge-store end -->
```

## Recovery

When `.write-journal.md` exists in the store. A lock left behind by another session is removed (`store.sh unlock <store>`) only after the user confirms no other session is running (show `owner.md` first).

Show the journal (`store.sh mask < <store>/.write-journal.md`) and ask to complete it. Then `store.sh recover <store>`. For each entry in order it skips what is already done, applies what is still at its `Before` checksum, and stops at anything else.

- Exit 0: every entry written or skipped; the journal and the lock are removed.
- Exit 4, a conflict: the journal and the lock stay as they are and nothing more is written. Report the path and ask the user; never choose which version to keep.

Running recovery again gives the same result.
