**Proposal, waiting for the maintainer's approval.** Drafted on 2026-12-17 by the `project-foundation` skill from decisions D1 and D2 of the [`v0.1.0` release spec](docs/openspecs/release-v0.1.0/spec.md), in English at the maintainer's request (2026-12-17).

# Changelog

| | |
| --- | --- |
| Serves | [ROADMAP](docs/ROADMAP.md) milestone M2 (`CHANGELOG.md` is one of its items, ROADMAP line 17). [VISION](docs/VISION.md) section 5, Success Criteria 4 (through the [release spec](docs/openspecs/release-v0.1.0/spec.md), line 5). |
| Status | Waiting for approval. The `v0.1.0` entry is a skeleton until pre-release-hardening closes. |

## How versions work

- The Foundation follows SemVer, separate from each skill's `metadata.version`. In `0.x` the formats can still change. A breaking change is one that stops an extension or an adapter in use from working (release spec D1, line 17).
- Users pin the Foundation only by git tag (`git checkout v0.1.0`). There is no `VERSION` file (release spec D1, line 17).
- Each version lists the skills added, changed in version, or removed; the standards changed; and the breaking changes (release spec D2, line 18).

## v0.1.0 (not released)

The baseline. It records the initial state and does not rebuild the history before it (release spec D2, line 18).

### Initial state

- 22 base skills in `skills/`, with group, version and evaluation status: [docs/catalog.md](docs/catalog.md) (maintainer's decision, 2026-12-17; release spec D2, line 18).
- Two packs: [general](packs/general/README.md) and [engineering](packs/engineering/README.md) (same decision).
- Standards in `core/standards/`: [skill](core/standards/skill-standard.md), [rule](core/standards/rule-standard.md), [knowledge](core/standards/knowledge-standard.md), [memory](core/standards/memory-standard.md).
- Adapter: [adapters/adapter.sh](adapters/adapter.sh) for Codex CLI, Antigravity and Claude Code, with the status of each in [README.md](README.md) lines 27–31.

### Behavior changes

Pending: from [closing notes, section 8.3](docs/openspecs/pre-release-hardening/closing-notes.md) ("Behavior changes", line 41), once pre-release-hardening closes (closing notes line 5; release spec, line 26).

### Known limitations

Pending: from [closing notes, section 8.3](docs/openspecs/pre-release-hardening/closing-notes.md) ("Known limitations", line 50), once pre-release-hardening closes. Some items still wait for evaluation results (closing notes lines 52 and 58).

## Open points

The sources do not settle these. The maintainer decides them before approving this file.

1. The release date, set when the maintainer tags the commit (release spec D5, line 21).
