# Agent Skills Foundation

A repository that helps you create, develop, personalize and maintain good skills for coding agents. The **base** holds no personalization. It gives you 22 foundational skills (the 20 skills of VISION section 4, plus `project-foundation` for preparing a project before implementation, following the lifecycle in section 6, and `rule-enforcement` for turning a written rule into a check that runs), standards, checking tools, and a way to install skills into your agent. What is yours lives outside the base, in an **extension**.

Goals and principles: [docs/VISION.md](docs/VISION.md). Rules for agents working in this repository: [AGENTS.md](AGENTS.md). The other documents are written in Vietnamese; technical terms stay in English.

> **Status:** not released yet (no `v0.1.0`). Every evaluation report has `limited` confidence (one or two runs per case). See the [catalog](docs/catalog.md) and the [known limits of the evidence](docs/openspecs/m1-1-evals/tasks.md#giới-hạn-đã-biết-của-bằng-chứng).

## Install into a project

You need `bash`, `git` and `python3`, plus the agent you use. Clone this repository into a folder that will stay where it is, then run from that folder:

```bash
bash adapters/adapter.sh install --agent <codex|antigravity|claude-code> --root /path/to/project --dry-run   # preview
bash adapters/adapter.sh install --agent <codex|antigravity|claude-code> --root /path/to/project --yes
bash adapters/adapter.sh check --root /path/to/project
```

- By default skills are installed as **symlinks** back to your clone, so do not delete or move the clone after installing. Add `--mode copy` for independent copies (also needed when installing inside a container).
- Add `--scope personal` to install for your whole user account (into `$HOME`), `--skill <name>` to install one skill, and `--source packs/general` or `--source packs/engineering` to install a pack.
- After a `git pull` of the Foundation, update with `adapter.sh sync`. Details: [adapters/README.md](adapters/README.md).

### Limits of each agent

From the [compatibility table](docs/architecture/cross-agent-compatibility.md):

| Agent | Status | What to know |
| --- | --- | --- |
| **Codex CLI** | `supported` | Codex shows the model only skill names, not descriptions, so an ordinary question may not trigger a skill. Call the skill by name with `$`, for example `$project-analysis` ([observed limits](docs/architecture/cross-agent-compatibility.md#21-giới-hạn-quan-sát-khi-dùng-skill)). |
| **Antigravity** | `supported` | Installs into `.agents/skills/`; the `personal` scope uses `~/.gemini/config/skills/`. |
| **Claude Code** | `blocked/unverified` | Installing and loading skills works. Loading the project's rules (`AGENTS.md` through a `CLAUDE.md` that contains `@AGENTS.md`) has not passed the isolated smoke test, but it worked on a real project (`2.1.334`, [observation](docs/architecture/cross-agent-compatibility.md#21-giới-hạn-quan-sát-khi-dùng-skill)). If a rule matters, ask the agent one question about it before you hand over work. |

## Five skills to start with

| Skill | Use it when |
| --- | --- |
| `project-bootstrap` | You want an agent to understand an existing project: it builds `docs/project-context.md` (and asks before writing). |
| `project-analysis` | You need the stack, commands and structure of a repository, with file and line evidence. It runs none of the project's commands. |
| `rule-discovery` | You want the project's rules gathered, each with evidence. |
| `knowledge-management` | You want to record a decision, a term or a fact, with its source. |
| `memory-management` | You want the agent to remember a lesson or a preference across sessions. |

Starting a project from nothing (even before there is a repository)? Use `project-foundation`: it writes a foundation report, checks the four gates before implementation, and drafts missing documents once you approve each one ([SKILL.md](skills/project-foundation/SKILL.md), [guide](docs/guides/project-foundation-report.md)).

All base skills, with their group, version and evaluation status: [docs/catalog.md](docs/catalog.md). Optional packs: [general](packs/general/README.md) and [engineering](packs/engineering/README.md). Worked examples: [examples/project-context](examples/project-context/README.md) and [examples/starter-profile](examples/starter-profile/README.md).

## Add your own skills

Do not edit `core/` or `skills/`. Work in an extension next to this repository, and try these in order: Adopt, Configure, Extend, Create. Guide: [extensions/README.md](extensions/README.md); a template to copy: [extensions/example/](extensions/example/README.md). Two skills help with this: `skill-discovery` and `skill-creator`. How a skill is developed and maintained: [docs/lifecycle.md](docs/lifecycle.md).

## Uninstall

```bash
bash adapters/adapter.sh uninstall --agent <id> --root /path/to/project --yes
```

This keeps your own files and any installed file you have changed.

## Check the repository

- `make verify`: every static check and test (it runs no LLM evaluation).
- `make verify-fast`: only skills, shared copies, pack pins and the catalog (for Markdown-only changes).
- `make verify` needs `skills-ref`; how to install it: [core/standards/skill-standard.md](core/standards/skill-standard.md#using-skills-ref). You do not need it to use the skills.

## Documents

| To learn | Read (in Vietnamese) |
| --- | --- |
| Why this repository exists, and its principles | [docs/VISION.md](docs/VISION.md) |
| The folder structure, and where it differs from VISION | [docs/repository-structure.md](docs/repository-structure.md) |
| The source research done before writing each skill | [docs/research-report.md](docs/research-report.md) |
| How to run a skill evaluation | [docs/guides/skill-evaluation.md](docs/guides/skill-evaluation.md) |
| Roadmap and milestones | [docs/ROADMAP.md](docs/ROADMAP.md) |

License: [LICENSE](LICENSE) (MIT).
