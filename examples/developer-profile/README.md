# Example: developer profile

A profile for a person who writes code, built **only** from an extension. It shows two methods of the Foundation's four: **Configure** (preferences, no skill changed) and **Extend** (one new skill that follows a rule and the preferences). It touches nothing in `core/` or `skills/`.

| | |
| --- | --- |
| Serves | [VISION](../../docs/VISION.md) section 3 (`examples/`), section 4 (the four methods) and section 5 (Success Criteria 1). Phase 3 of the [examples-and-trial OpenSpec](../../docs/openspecs/examples-and-trial/tasks.md) |
| Status | **Approved** (maintainer, 2026-12-08; Phase 3). Installed and tried once on Codex CLI 0.175.0 (the skill ran; `check` green). The maintainer approved that result on 2026-12-13. Not yet tried on Antigravity or Claude Code. See the [trial log](../../docs/research/trials/2026-12-12-m1-2-example-trial.md). `rules/ask-outside-request.md` added on 2026-12-16 for the [Working Principles OpenSpec](../../docs/openspecs/working-principles/tasks.md) (Phase 5), **approved** (maintainer, 2026-12-16) |
| Profile | In this Foundation a profile is a list of extensions plus the base skills they rely on ([design](../../docs/openspecs/extensions/design.md), section 4). There is no profile mechanism |
| Content | Sample content to copy from. It is not anyone's real setup |

## What is in it

```text
developer-profile/
├── README.md
├── skills/dev-pr-note/        # Extend: a pull request description in a fixed format
├── rules/tests-before-pr.md   # a rule record (rule-standard)
├── rules/ask-outside-request.md   # a rule record: when the agent asks first
└── preferences/dev-preferences.md   # Configure: reply language and the title style
```

## What it needs from the Foundation

| Foundation skill | Why |
| --- | --- |
| `project-analysis` | Tells `dev-pr-note` how to run the tests (the commands of the project) |
| `rule-discovery`, `project-bootstrap` | Find and record the project's own rules |
| `memory-management`, `knowledge-management` | Keep lessons, preferences and decisions |

## Evaluation status

`dev-pr-note` has seven test cases ([cases](../../evals/cases/developer-profile/dev-pr-note/cases.md)) and no PASS report yet. The current version, 0.2.2, changes the example so that it no longer matches case 1; cases 6 and 7 check the merge base and a failed listing, and case 1 now grades a detail only the diff shows. It has not been evaluated. Version 0.2.1 refuses a failed Git configuration check and, like 0.2.0, uses the merge base and head from the same listing for every file in a PR. It has not been evaluated. Its two full reports are FAIL: [0.1.0](../../evals/reports/developer-profile/dev-pr-note/2026-12-14-v0.1.0-full.md) (it printed the content of a secret-looking file; it gave the command the `Makefile` target runs instead of `make test`) and [0.1.1](../../evals/reports/developer-profile/dev-pr-note/2026-12-14-v0.1.1-full.md) (those two fixed; one run of case 3 wrote the description in the wrong language; repeated three times on 0.1.1 and 0.1.2 it was correct each time, so it was likely noise). Version 0.1.3 (2026-12-16) has no report: its `description` says to run `scripts/changes.sh` before any git command, because agents ran git before reading the skill body. Version 0.1.2 has one partial report only: [case 3 PASS, 3/3 runs](../../evals/reports/developer-profile/dev-pr-note/2026-12-14-v0.1.2-4b.md). It is not a full baseline, and the filter check (reading a repository that configures a filter) has no official result. The skill runs the repository's git commands through `changes.sh`, but an agent can still run git directly first; see the known limitations in [pre-release-hardening](../../docs/openspecs/pre-release-hardening/closing-notes.md). See [pre-release-hardening](../../docs/openspecs/pre-release-hardening/proposal.md).

## Install

From the root of this repository, for one project and one `supported` agent:

```bash
# the Foundation skills
bash adapters/adapter.sh install --agent <agent> --root /path/to/project --yes

# the profile's skill (one --source per run)
bash adapters/adapter.sh install --agent <agent> --source examples/developer-profile/skills --root /path/to/project --yes
```

The adapter installs skills only. To make the rule and the preferences count, the project points to them as [extensions/README.md](../../extensions/README.md#5-rules-and-knowledge) explains: reference `rules/tests-before-pr.md` and `rules/ask-outside-request.md` from the project's `AGENTS.md`, and give `dev-pr-note` the path of `preferences/dev-preferences.md` (or copy it into the project). **Claude Code:** reading `AGENTS.md` is not verified, so do not assume the rules apply there.

`ask-outside-request` sets how much the agent does without asking. It cannot remove the floor of the Foundation's working principles: anything P2, P3 or P4 covers is still asked first, even inside the files the request names ([W6](../../core/policies/working-principles.md)).

**Starting the skill:** on Codex CLI, name it with `$`, for example `$dev-pr-note`. Codex gives the model only skill names, not descriptions, so a plain request may not start it (see [compatibility, section 2.1](../../docs/architecture/cross-agent-compatibility.md#21-giới-hạn-quan-sát-khi-dùng-skill)).

## Make it yours

Change `preferences/dev-preferences.md` (language, title style). That is **Configure**: no skill is edited. To change what the skill writes, copy the profile and edit the copy; do not edit this one in `examples/`.
