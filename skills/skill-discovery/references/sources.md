# Sources

## Contents

- [Approved repositories](#approved-repositories)
- [Search index](#search-index)
- [Reading a repository](#reading-a-repository)
- [Querying the index](#querying-the-index)
- [Adding sources](#adding-sources)

## Approved repositories

Candidates from these repositories may be recommended for Adopt, Configure or Extend. Licenses differ between skills in the same repository, so always check each skill's own license.

| Repository | URL | License | Notes |
| --- | --- | --- | --- |
| `affaan-m/ecc` | https://github.com/affaan-m/ecc | MIT, root `LICENSE` | Broad collection of workflow skills. Some skills write agent files such as `CLAUDE.md` (for example `codebase-onboarding` at commit `4adeee6`) or depend on external services (`knowledge-ops`: MCP memory, vector store, Supabase). Read the body before recommending, and list every file it writes and every service it needs under Match. |
| `anthropics/skills` | https://github.com/anthropics/skills | Per skill: a `LICENSE.txt` in each skill folder; no root license | Maintained by the authors of the Agent Skills format. The README calls the skills demonstrations "for demonstration and educational purposes", so recommend evaluating a skill before real use. Some skills have no license file (for example `doc-coauthoring` at commit `6e83444`): those are "unknown license". |
| `Fission-AI/OpenSpec` | https://github.com/Fission-AI/OpenSpec | MIT, root `LICENSE` | Spec-driven workflow (`openspec/specs/`, `openspec/changes/`). At commit `7413e41`, `skills/openspec` and the 12 `openspec-*` skills declare `allowed-tools: Bash(openspec:*)` and need the `openspec` CLI: list that dependency under Match. |
| `obra/superpowers` | https://github.com/obra/superpowers | MIT, whole repository | Software development workflows (planning, test-driven development, debugging, review). Some skills name others as `superpowers:<skill>`; for example, at commit `22f0b46`, `executing-plans` names eight, while `test-driven-development` names none. Search each candidate for `superpowers:` and list the skills it names under Match. |
| `vercel-labs/agent-skills` | https://github.com/vercel-labs/agent-skills | Per skill: the `license` field in frontmatter; no root license | Web, React and Next.js skills. At commit `5a37a63`, 5 of 9 skills had no `license` field: those are "unknown license". |

Notes reflect the commits read on 2026-12-04 (`Fission-AI/OpenSpec` and `affaan-m/ecc`: added 2026-12-09). Always record the commit you actually read.

## Search index

| Index | Endpoint | Returns | Notes |
| --- | --- | --- | --- |
| skills.sh | `https://skills.sh/api/search?q=<query>` | `skills`: a list with `id`, `name`, `source` (owner/repo) and `installs` | No license, commit or description. Every match must be opened in its repository before it is reported. Only matches whose `source` is an approved repository can be recommended beyond "Reference only". |

## Reading a repository

```bash
d="$(mktemp -d)" && for r in <owner>/<repo> ...; do git clone --quiet --depth 1 "https://github.com/$r.git" "$d/${r//\//_}"; done; echo "$d"
bash <this skill's folder>/scripts/repo-skills.sh <the folder printed above>
```

The clone uses the network, so it is not in the script. `<this skill's folder>` is where this skill is installed (the folder that holds its `SKILL.md`). Run the second command only after the first has ended. `repo-skills.sh` prints, for each clone in the folder, `clone: <path>`, `commit: <hash>` (record it) and the path of each `SKILL.md`. Its last lines say how many clones it listed, and name each one it could not list (still being written, or failed). If the script is missing or fails to run, report it and stop.

Read only the frontmatter of each `SKILL.md` first (the lines between the first two `---` lines). Open the body, the license and `scripts/` only for shortlisted candidates.

Never run anything inside the clone: no install commands, no scripts, no package managers. Keep every clone until the report is accepted (Step 6 reads the commits from them with `--clones`), then remove it with `scripts/remove-clones.sh`. Clone only into a folder made with `mktemp -d`: the script leaves a clone alone that is outside the temporary folder of the machine or that was changed.

If `git` is not available, read files through `https://raw.githubusercontent.com/<owner>/<repo>/<commit>/<path>` with the agent's web tool.

## Querying the index

```bash
curl -sS --max-time 20 'https://skills.sh/api/search?q=release%20notes'
```

URL-encode the query. Use generic terms only (see Step 1 of the skill).

## Adding sources

A user adds sources in an extension, in a file with the same table format as above. The base list is not edited for personal or team sources. Adding a repository is the user's decision: check it as you would any dependency (who maintains it, its license, whether its content is safe) before listing it.
