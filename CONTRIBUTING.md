**Proposal, waiting for the maintainer's approval.** Drafted on 2026-12-17 by the `project-foundation` skill from decision D4 of the [`v0.1.0` release spec](docs/openspecs/release-v0.1.0/spec.md), ahead of the M1 gate and in English, both at the maintainer's request (2026-12-17).

# Contributing to Agent Skills Foundation

| | |
| --- | --- |
| Serves | [ROADMAP](docs/ROADMAP.md) milestone M2 (`CONTRIBUTING.md` is one of its items, ROADMAP line 17). [VISION](docs/VISION.md) section 5, Success Criteria 4 (through the [release spec](docs/openspecs/release-v0.1.0/spec.md), line 5). |
| Status | Waiting for approval. This file only points to the official sources and copies none of them (release spec D4, line 20). |

## Before you start

- Read [docs/VISION.md](docs/VISION.md). It is the root document: every new document, skill or folder must say which part of it it serves ([AGENTS.md](AGENTS.md) lines 9–10).
- Read the working rules in [AGENTS.md](AGENTS.md), section "Quy tắc làm việc" (lines 7–17). They apply to people and agents working on this repository.
- Most documents are written in Vietnamese, with technical terms kept in English ([AGENTS.md](AGENTS.md) line 19; [README.md](README.md) line 5).

## Add your own skills without changing the base

- Do not edit `core/` or `skills/`. Work in an extension, and try Adopt, Configure, Extend and Create in that order ([README.md](README.md) lines 47–49).
- Guide: [extensions/README.md](extensions/README.md). Domain knowledge, preferences and personal rules belong in an extension, not in the base ([AGENTS.md](AGENTS.md) line 13).

## Write or change a base skill

- Skill standard: [core/standards/skill-standard.md](core/standards/skill-standard.md). Installing and using `skills-ref`: [Using skills-ref](core/standards/skill-standard.md#using-skills-ref).
- The lifecycle of a skill (discover, create, evaluate, improve, audit, compose) and the skill for each step: [docs/lifecycle.md](docs/lifecycle.md).
- How to run a skill evaluation: [docs/guides/skill-evaluation.md](docs/guides/skill-evaluation.md) ([README.md](README.md) line 72).

## Larger changes: write an OpenSpec first

- Each larger change has an OpenSpec set in [docs/openspecs/](docs/openspecs/) (release spec D4, line 20: "the OpenSpec process").
- To write one: [`spec-authoring`](packs/engineering/spec-authoring/SKILL.md). To review one: [`spec-review`](packs/engineering/spec-review/SKILL.md).

## Check before you submit

- `make verify`: every static check and test ([AGENTS.md](AGENTS.md) line 23; [README.md](README.md) line 61).
- `make verify-fast`: when you change only Markdown ([AGENTS.md](AGENTS.md) line 24).
- A new script comes with tests for success and failure; paths and repeated command sequences are declared only in scripts ([AGENTS.md](AGENTS.md) line 17).

## Safety

- The safety policies that skills and agents follow: [core/policies/safety-policies.md](core/policies/safety-policies.md) (release spec D3, line 19, points to `core/policies/`).
- Reporting a security problem: [SECURITY.md](SECURITY.md).

## Approval and commits

- Only the maintainer approves; everyone else, agents included, writes "waiting for approval" ([AGENTS.md](AGENTS.md) line 11).
- An agent commits only when the maintainer asks for it, and never pushes unasked ([AGENTS.md](AGENTS.md) line 16). The maintainer sets release tags (release spec D5, line 21).

## Open points

The sources do not settle these. The maintainer decides them before approving this file.

1. The license of contributions: the repository is MIT ([README.md](README.md) line 75). No source says whether contributions fall under the same license, or whether a DCO or CLA is needed.
2. The pull request process and who reviews: [VISION](docs/VISION.md) line 374 asks for "a person responsible for review" at the Delivery gate, but no document describes the process.
3. Commit message convention: the git history uses prefixes such as `feat:`, `docs:` and `test:`, but no written rule says so.
4. How AGENTS.md rule 7 (one agent at a time, line 15) applies when several people contribute at once.
5. [README.md](README.md) line 5 says the other documents are in Vietnamese; this file, `SECURITY.md` and `CHANGELOG.md` are in English.
