# Memory and Knowledge Stores: Evidence

Used, together with `store-core.md`, by the skills that check a source again (`knowledge-management`, `knowledge-validation`, `knowledge-maintenance`) or count lessons (`session-reflection`, `memory-consolidation`). The source copy is in `memory-management`; every other copy is identical (compare with `sha256sum`). Where this file and a standard differ, the standard wins.

## Contents

- [Sources and checking them again](#sources-and-checking-them-again)
- [Lessons and seen](#lessons-and-seen)

## Sources and checking them again

| Source | Check |
| --- | --- |
| `file <path>:<line>@<commit>` | `git -c core.quotePath=false diff --name-status -M --no-ext-diff --no-textconv <commit> HEAD -- <path>`: no line → unchanged. Otherwise find the quote at `HEAD`: `git cat-file -p HEAD:<new path> \| grep -n -F -- '<quote>'`. Renamed (`R`): use the new path. Deleted (`D`): ask the user |
| `file <path>:<line> sha256:<hex>` | `store.sh sum <path>`: same → unchanged. Otherwise `grep -n -F -- '<quote>' <path>`. File gone: ask the user |
| `conversation …`, or a URL | Cannot be checked again. Never call it wrong; list it for the user to confirm |

Before reading a source file, check its name against the credential list and that it is not a link leading elsewhere. Mask both sides of every comparison. A `sha256` source whose file is now committed with the same content may become `@<commit>` (`git cat-file -e HEAD:<path>` and the same checksum of `git cat-file -p HEAD:<path>`).

## Lessons and seen

Evidence fingerprint (M3): the command as run, and the first output line that states the failure (or the user's correcting sentence), trimmed, each run of whitespace collapsed, joined by one newline, secrets masked. `store.sh fingerprint "<command>" "<output line>"` prints its first 8 hex characters.

Session id: only one the host gives as is; otherwise `no-id`. Never guess or derive one.

| Situation | Row |
| --- | --- |
| The fingerprint is already among the lesson's sources | `none` |
| New fingerprint, and a session id different from every one recorded for the lesson | `update`: add the source, `seen` + 1 |
| New fingerprint, with `no-id` or an id already recorded | `update`: add the source, `seen` unchanged |
| Another session, but no evidence seen in it (only words, or only a summary after compression) | nothing |
| The user says in their own words that the evidence is from another session | `update`: `seen` + 1, their sentence as a `conversation` source |

A new lesson starts at `seen: 1`. At `seen` 3, `memory-consolidation` may propose a promotion; the item stays.
