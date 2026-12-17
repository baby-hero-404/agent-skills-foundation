**Proposal, waiting for the maintainer's approval.** Drafted on 2026-12-17 by the `project-foundation` skill from decision D3 of the [`v0.1.0` release spec](docs/openspecs/release-v0.1.0/spec.md) and the inputs in [pre-release-hardening closing notes](docs/openspecs/pre-release-hardening/closing-notes.md) (section "8.3 Đầu vào cho `SECURITY.md`", line 60), in English at the maintainer's request (2026-12-17).

# Security Policy

| | |
| --- | --- |
| Serves | [ROADMAP](docs/ROADMAP.md) milestone M2 (`SECURITY.md` is one of its items, ROADMAP line 17). [VISION](docs/VISION.md) section 5, Success Criteria 4 (through the [release spec](docs/openspecs/release-v0.1.0/spec.md), line 5). |
| Status | Waiting for approval. This file points to the safety contract and does not copy its table (release spec D3, line 19). |

## Supported versions

No version has been released yet ([README.md](README.md) line 7). The Foundation uses SemVer, separate from each skill's `metadata.version`, and users pin it only by git tag (release spec D1, line 17).

## Reporting a vulnerability

Report a security problem privately through GitHub private vulnerability reporting on this repository (maintainer's decision, 2026-12-17; release spec D3, line 19). How soon a report gets an answer is Open point 1.

## What the Foundation promises

- **Skills are instructions, not a sandbox.** The agent's own permissions are the real boundary ([design, section 2](docs/openspecs/pre-release-hardening/design.md#2-hợp-đồng-an-toàn), last row of the table).
- What each group of skills promises, what a script guarantees, what is only guidance, and what is not promised: the safety contract in [design, section 2](docs/openspecs/pre-release-hardening/design.md#2-hợp-đồng-an-toàn) (release spec D3, line 19).
- A "guaranteed" promise holds only when the script is called: the script refuses correctly and has tests, but whether the agent calls the script before its first git command is guidance only ([design, section 2](docs/openspecs/pre-release-hardening/design.md#2-hợp-đồng-an-toàn), "Điều kiện của cột bảo đảm"; closing notes line 62).
- Not promised: that a review never runs a program configured by the repository. Review an untrusted repository in a sandbox or with limited permissions (closing notes line 62).
- Which sources are trusted (target repository, user, Foundation, model): [design, section 1](docs/openspecs/pre-release-hardening/design.md#1-ranh-giới-tin-cậy).
- The four safety policies (P1–P4) every skill, script and extension follows: [core/policies/safety-policies.md](core/policies/safety-policies.md).

## Known limitations

Listed in [closing notes, section 8.3](docs/openspecs/pre-release-hardening/closing-notes.md) ("Known limitations", line 50). They are not copied here: some items still wait for evaluation results, and the closing notes ask not to copy them before pre-release-hardening closes (closing notes line 5).

## Open points

The sources do not settle these. The maintainer decides them before approving this file.

1. Response time: how soon a report is acknowledged and fixed.
2. Which versions receive security fixes after `v0.1.0`.
3. Skills adopted from other projects (for example from `obra/superpowers`, [packs/engineering/README.md](packs/engineering/README.md) line 42): whether a report about them goes to this repository, upstream, or both.
