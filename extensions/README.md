# Extensions

An extension holds everything personal: your skills, rules, knowledge and preferences. The Foundation (`core/` and `skills/`) holds none of it. You build an extension **next to** the Foundation and never edit the Foundation to do it.

| | |
| --- | --- |
| Serves | [VISION](../docs/VISION.md) section 2 (Layer 3, Custom Extensions) and section 4 (the four extension methods) |
| Status | **Approved** (maintainer, 2026-12-08; Phase 3 of the Extensions OpenSpec). Section 5 changed on 2026-12-16 for the [Working Principles OpenSpec](../docs/openspecs/working-principles/tasks.md): rules on when to ask **approved** (maintainer, 2026-12-16; Phase 5); the `--principles` exception **approved** (maintainer, 2026-12-16; Phase 3) |
| Sample | [`example/`](example/README.md): a minimal extension to copy from |
| Not here | Your real extension. Keep it in its own folder or repository, outside this one |

Not sure whether something belongs in an extension? See the [core vs extension boundary](../docs/architecture/core-vs-extension-boundary.md).

## 1. Choose how to extend

Try the methods in this order and stop at the first that fits:

| Method | Use when | You make |
| --- | --- | --- |
| **Adopt** | An existing skill already does the job | Nothing. Install it and note its source and commit |
| **Configure** | A skill does the job but needs your options | Files under `preferences/`. You do not change the skill |
| **Extend** | A skill does most of the job but misses a step | A new skill that calls the existing one by name |
| **Create** | Nothing close exists | A new skill |

Two Foundation skills help: `skill-discovery` finds existing skills (Adopt), and `skill-creator` decides the method and writes the skill (Extend, Create).

## 2. Layout

```text
my-extension/
├── README.md          # purpose and version (required)
├── skills/            # one folder per skill, each with SKILL.md (Skill Standard)
│   └── <skill>/SKILL.md
├── rules/             # rule records (rule-standard)
├── knowledge/         # a knowledge store (knowledge-standard)
├── preferences/       # options for the Configure method
├── memory/            # a memory store (memory-standard)
└── evals/             # cases/<ns>/<skill>/, workflows/, reports/
```

`README.md` and one folder with content are all that is required; do not create empty folders. Each part follows a standard from [`core/standards/`](../core/standards/). There is no separate standard for extensions.

## 3. Create one

1. Make a folder outside this repository and add a `README.md` with its purpose and version.
2. Write each skill in `skills/<name>/SKILL.md`, with test cases outside the skill folder (use `skill-creator`; the cases folder is the one `isolate.sh paths` prints).
3. Check it: `skills-ref validate <skill folder>`. Setup is in [Using skills-ref](../core/standards/skill-standard.md#using-skills-ref).

## 4. Install the skills

The adapter installs **skills only**, for one agent, into one project:

```bash
# the Foundation skills
bash adapters/adapter.sh install --agent codex --root /path/to/project --yes

# then your extension's skills (one --source per run)
bash adapters/adapter.sh install --agent codex --source /path/to/my-extension/skills --root /path/to/project --yes

# check that every installed skill is intact
bash adapters/adapter.sh check --root /path/to/project
```

- Use `--dry-run` first to see what would be created. The default scope is `project`.
- If a skill in your extension has the **same name** as a Foundation skill, the adapter refuses and names both paths. Rename your skill or leave it out. There is no override.
- `uninstall` removes only what the adapter created. A file you edited stays, and the adapter tells you.
- `check` lists the installed skills but not where each came from. The source folder of every skill is in the manifest the adapter writes in the project (for Codex: `.agents/.foundation-adapter-manifest.json`, field `source_dir`).
- Agent status is in the [compatibility table](../docs/architecture/cross-agent-compatibility.md).

## 5. Rules and knowledge

The adapter does not copy rules or knowledge into your project, and it does not edit your project's `AGENTS.md`, except to add the Foundation's working-principles block when you install with `--principles` ([adapters/README.md](../adapters/README.md)). They take effect only when your project points to them:

| Part | How a project uses it |
| --- | --- |
| `rules/` | Add the records you want to the project's rules, or reference the file from the project's `AGENTS.md` |
| `knowledge/`, `memory/` | They are stores. The project uses one through its pointer block in `AGENTS.md`, which a skill adds only when you approve it |
| `preferences/` | A skill reads it from the path your extension's README names |

A rule can also set how much the agent does without asking (sample: [`ask-outside-request`](../examples/developer-profile/rules/ask-outside-request.md)); reference it from `AGENTS.md` like any other rule. It cannot remove the floor of the Foundation's working principles: anything P2, P3 or P4 covers (adding packages or tools, running unread scripts, effects outside the workspace, credentials, destructive steps) is still asked first ([W6](../core/policies/working-principles.md)).

Skills work as soon as they are installed. Rules and knowledge do not. **Claude Code:** whether it reads the project's `AGENTS.md` has not been verified here, so do not assume a rule from an extension is applied there. This was also not tried end to end on any agent yet: it is documented, not demonstrated.

## 6. Several extensions, or a set of them

There is no profile mechanism. A "profile" is a list of extensions plus the install commands, written in a README. Install them one after another, one `--source` per run.

## 7. What stays out of the Foundation

Do not add to `core/` or `skills/` anything that is true for only one person, team or field. If you think something should be shared, propose it to the maintainer; only the maintainer moves it into the Foundation.
