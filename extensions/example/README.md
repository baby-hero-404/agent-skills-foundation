# Example extension

A minimal extension for the Agent Skills Foundation. It shows the layout of an extension (see [design](../../docs/openspecs/extensions/design.md)) with one skill, one rule and one knowledge item. It has **no real content**: it is a sample to copy from, and it is the test fixture for the extension slice of the roadmap.

| | |
| --- | --- |
| Version | 0.1.0 |
| Serves | [VISION](../../docs/VISION.md) section 2 (Layer 3, Custom Extensions) and section 4 (the four extension methods) |
| Extension method shown | **Extend**: a new skill that follows a rule of this extension |

## Layout

```text
extensions/example/
├── README.md
├── skills/example-status-note/   # the only thing the adapter installs
├── rules/status-note-format.md   # one rule record (rule-standard R6)
└── knowledge/                    # a knowledge store (knowledge-standard)
    ├── INDEX.md
    └── status-note.md
```

## Evaluation status

`example-status-note` has test cases ([cases](../../evals/cases/example/example-status-note/cases.md)) and no saved evaluation report yet.

## Install the skill

```bash
bash adapters/adapter.sh install --agent codex --source extensions/example/skills --root /path/to/project --yes
```

The adapter installs skills only. To also install the Foundation skills, run `install` once more without `--source` (one `--source` per run). A skill whose name is already installed from another source is refused: rename it or leave it out.

## Rule and knowledge

They take effect only when the project points to them; nothing is injected automatically.

- **Rule:** add the record in `rules/status-note-format.md` to the project's rules, or reference that file from the project's `AGENTS.md`.
- **Knowledge:** the folder is a knowledge store. A project uses it through the `knowledge-store` pointer block in `AGENTS.md`, added by a skill only when you approve it.

**Claude Code:** reading the project's `AGENTS.md` has not been verified for this Foundation (see the [compatibility table](../../docs/architecture/cross-agent-compatibility.md)). Do not assume the rule is applied there.
