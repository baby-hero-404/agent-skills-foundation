# Knowledge Standard

| | |
| --- | --- |
| Purpose | Supports [VISION](../../docs/VISION.md) section 2 (Layer 3 "Domain knowledge", Layer 4 "Kiến thức, quy tắc, decisions" of a project), section 3 (`core/standards/knowledge-standard.md`), section 4.3 (`knowledge-extraction`, `knowledge-management`, `knowledge-validation`, `knowledge-maintenance`), and section 5 (Core Objectives: "Chuẩn hóa kiến trúc Memory & Knowledge, hỗ trợ nhiều scope và nhiều phương thức lưu trữ" and "Cho phép chuyển những kinh nghiệm thực tế thành knowledge, rules và skills có thể tái sử dụng"; Expected Deliverables: "Memory & Knowledge Architecture"). |
| Source | Decisions D2–D14 of the [Memory & Knowledge OpenSpec](../../docs/openspecs/memory-knowledge/proposal.md#decisions), its [contract](../../docs/openspecs/memory-knowledge/design.md#interfaces--contracts), and the answers to the nine Phase 0 questions in the [store comparison](../../docs/research/memory-store-comparison.md) (approved 2026-12-07) |
| Status | **Approved** (2026-12-07), including the limits and names it sets. The ADR rule and the limits of K5 for `knowledge-extraction`, `knowledge-management` and `knowledge-validation` approved 2026-12-08. |

A **knowledge** item states what is held to be true in a project or for a person: a fact, a term or a decision. Unlike memory, it comes from a source that can be checked again, and its history is kept when it changes.

Knowledge stores follow the store contract of the [memory standard](memory-standard.md), sections S1–S12: stores and scopes (S1), finding a store and the `knowledge-store` pointer block (S2), item files (S3), classification (S4), sources (S5), trust and lifecycle (S6), the index (S7), change sets (S8), checks before writing (S9), reading and writing (S10), health check (S11), secrets and privacy (S12). This standard adds K1–K5. Everything K1–K5 does not state follows S1–S12.

## K1. Item types

| Type | Body |
| --- | --- |
| `fact` | One or a few sentences: what is true, and what it applies to. |
| `term` | The term, its meaning in this project, and the names to avoid for it. |
| `decision` | The decision, its reason, the options rejected, and the item it replaces (if any). |

`term` body:

```markdown
**Tenant:** one customer organization, with its own users and data. Every table that holds customer data has a `tenant_id`.

_Avoid:_ account, client, workspace.
```

`decision` body:

```markdown
**Decision:** Use Postgres for the order service.
**Reason:** Orders need multi-row transactions.
**Rejected:** MongoDB (no multi-document transactions in the version we run).
**Replaces:** `db-choice` (if any)
```

When the user gives no reason, ask once. If they still give none, write `**Reason:** not recorded`. Never invent one.

## K2. Sources and checking them again

Knowledge must be checkable. Prefer a `file` source to a `conversation` source when both exist. How a skill checks an item again depends on the form of its source (S5):

| Source | Still holds when | Changed when |
| --- | --- | --- |
| `file <path>:<line>@<commit>` | The file at `HEAD` still has the quoted text (find it with `grep -n -F`; the line number may have moved) | A commit after `<commit>` touched the file (`git diff --name-status -M <commit> HEAD`), and the quoted text is gone or now says something else |
| `file <path>:<line> sha256:<hex>` | The checksum is the same, or the quoted text is still in the file | The checksum differs and the quoted text is gone or now says something else |
| `conversation …` | Cannot be checked again | Cannot be checked again |
| A URL named in a `fact` | Cannot be checked again (no network) | Cannot be checked again |

- "Cannot be checked again" is never reported as "wrong". List the item so the user can confirm it; a confirmation in the user's own words is added as a new `conversation` source.
- `verified` changes only after the item was compared with its source.
- A `sha256` source whose file has since been committed with the same content may become `file <path>:<line>@<commit>` (`update`).
- A source file that was renamed: find the new name with git (`-M`). A source file that was deleted: ask the user whether to keep, supersede or delete the item. Never guess.
- Every quote, on both sides of a comparison, is masked before it is shown (S12).

## K3. Supersede, never overwrite

Knowledge keeps its history, so that a project can see what it used to believe and why its code looks the way it does.

- When a new item says the opposite of an old one, the old item is superseded (S6), not edited: it keeps its file, gets `status: superseded` and `superseded_by`, and leaves the index. A `decision` names what it replaces in its body (K1).
- `update` is for changes that keep the meaning: a new source, a moved line, a clearer wording, a new `verified` date.
- To see a history, follow `superseded_by` from the oldest item to the `active` one.
- The user can always delete any item; Links on delete (S6) keep every `superseded_by` valid.

## K4. Duplicates and conflicts

Before writing, `knowledge-management` looks for existing items that say the same thing (duplicate) or the opposite (conflict). There is no embedding search: find candidates by `name`, by key words of the `description`, and by a shared source, then read each pair.

- **Duplicate:** the row becomes `none`, or `update` that adds the new source.
- **Conflict:** show the new row next to the existing item, with three choices: supersede the old item; keep both, each with an explicit scope ("staging" and "production"); or drop the new row. The user chooses. Never choose for them.

## K5. Boundaries

| Content | Belongs in |
| --- | --- |
| What the code or config shows: stack, commands, structure, rules a tool enforces | The project context ([rule standard](rule-standard.md), C1–C3). Not stored as knowledge (S4). |
| The short lines that must be loaded in every session | The human part of `AGENTS.md` (C4 of the rule standard). Such a line may link to its item here. |
| The detailed version, with its source and history | This store. |
| How to act, lessons, preferences | Memory ([memory standard](memory-standard.md), M1). |

- A knowledge item never becomes a rule, a line in `AGENTS.md`, or a skill on its own. A skill may propose one; the user decides.
- An existing `GLOSSARY.md` or ADR folder in the project is a source for `knowledge-extraction`, not a second store. An existing ADR folder stays as it is: `knowledge-management` never writes into it and never creates one. A `decision` item cites an ADR file as a `file` source; when the user wants a new ADR, the skill shows a draft in the format of the folder's newest ADR for the user to save (decided in Phase 3a, 2026-12-08).
- `knowledge-maintenance` checks at most 20 items per run (one change set, S8): items in the index first, then those with the oldest `verified`. It names the items with a changed source that it did not check in this run. A rejected `update` leaves the item to be checked again next run; say so.
- `knowledge-validation` checks at most 20 items per run, in index order, and names the rest.
- `knowledge-extraction` reads a file in parts of 200 lines, at most 2000 lines per file per run, and names the lines not read.
- When `knowledge-management` answers from an item whose `verified` is more than 90 days old, it says so and suggests `knowledge-maintenance`.
- v0.1 does not group items by topic: the index has only its title line and item lines (S7). Topics live in the key words of `name` and `description`.
