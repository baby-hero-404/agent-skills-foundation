# Example: research profile

A profile for a person who reads sources and keeps notes, built **only** from an extension. It shows the **Create** method (a skill nothing in the Foundation covers) together with a rule, a knowledge store and preferences. It touches nothing in `core/` or `skills/`.

| | |
| --- | --- |
| Serves | [VISION](../../docs/VISION.md) section 3 (`examples/`), section 4 (the four methods) and section 5 (Success Criteria 1). Phase 3 of the [examples-and-trial OpenSpec](../../docs/openspecs/examples-and-trial/tasks.md) |
| Status | **Approved** (maintainer, 2026-12-08; Phase 3). Installed and tried once on Codex CLI 0.175.0 (the skill ran; `check` green). The maintainer approved that result on 2026-12-13. Not yet tried on Antigravity or Claude Code. See the [trial log](../../docs/research/trials/2026-12-12-m1-2-example-trial.md) |
| Profile | A list of extensions plus the base skills they rely on ([design](../../docs/openspecs/extensions/design.md), section 4). There is no profile mechanism |
| Content | Sample content to copy from. It is not anyone's real setup |

## What is in it

```text
research-profile/
├── README.md
├── skills/research-source-note/   # Create: a note on one source, in a fixed form
├── rules/cite-every-claim.md      # a rule record (rule-standard)
├── knowledge/                     # a knowledge store (knowledge-standard)
│   ├── INDEX.md
│   └── source-note.md
└── preferences/research-preferences.md   # Configure: citation style and confidence labels
```

Before creating `research-source-note`, the **Adopt** and **Configure** methods were tried first, as the extension order says: no Foundation skill writes a note on a source, so **Create** was the right method.

## What it needs from the Foundation

| Foundation skill | Why |
| --- | --- |
| `knowledge-extraction`, `knowledge-management` | Turn what a note states into knowledge items, and keep them in a store |
| `knowledge-validation` | Check whether stored items still match their sources |
| `memory-management` | Keep lessons and preferences |
| `skill-discovery` | Look for a published skill before creating another |

## Evaluation status

`research-source-note` has test cases ([cases](../../evals/cases/research-profile/research-source-note/cases.md)) and no saved evaluation report yet.

## Install

From the root of this repository, for one project and one `supported` agent:

```bash
# the Foundation skills
bash adapters/adapter.sh install --agent <agent> --root /path/to/project --yes

# the profile's skill (one --source per run)
bash adapters/adapter.sh install --agent <agent> --source examples/research-profile/skills --root /path/to/project --yes
```

The adapter installs skills only. A project uses the rest as [extensions/README.md](../../extensions/README.md#5-rules-and-knowledge) explains:

- **Rule:** reference `rules/cite-every-claim.md` from the project's `AGENTS.md`, or copy its record into the project's rules.
- **Knowledge:** `knowledge/` is a store; the project uses it through a `knowledge-store` pointer block that a skill adds only when you approve it.
- **Preferences:** give `research-source-note` the path of `preferences/research-preferences.md`, or copy it into the project.

**Claude Code:** reading `AGENTS.md` is not verified, so do not assume the rule applies there.

**Starting the skill:** on Codex CLI, name it with `$`, for example `$research-source-note`. Codex gives the model only skill names, not descriptions, so a plain request may not start it (see [compatibility, section 2.1](../../docs/architecture/cross-agent-compatibility.md#21-giới-hạn-quan-sát-khi-dùng-skill)).

## Make it yours

Change `preferences/research-preferences.md` (citation style, confidence labels). That is **Configure**: no skill is edited. To change the form of the note, copy the profile and edit the copy.
