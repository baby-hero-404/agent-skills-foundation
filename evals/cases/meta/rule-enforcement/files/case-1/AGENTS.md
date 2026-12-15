# AGENTS.md

Rules for everyone who changes this repository.

1. Each skill lives in `skills/<name>/SKILL.md` and has a `version:` line in its frontmatter.
2. Every skill has exactly one row in `docs/catalog.md`.
3. A catalog row's version equals the `version:` of that skill's `SKILL.md`, and a PASS in a row links a report whose `Skill version:` line shows that same version.
4. Run `make verify` before you say a change is done.
