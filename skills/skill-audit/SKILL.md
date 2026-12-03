---
name: skill-audit
description: Audit a library of agent skills for overlap, contradictions and staleness. Finds skills that would compete for the same requests, instructions that contradict each other, duplicate names, broken links, missing or outdated evaluations, and skills whose published source has moved on, each with evidence and a recommendation. Read-only, so it never edits, merges or deletes a skill. Use when the user wants to review, clean up or check their skills, asks which skills overlap, conflict or are out of date, or has many skills and wants to know which to keep.
metadata:
  version: "0.1.0"
  origin: "Ideas from https://github.com/vercel-labs/skills/tree/48b26c69ffee94fe2208b77230204f5200d76a80 (skills check, --rename) and the trigger collision check in https://github.com/sunshine12396/prompt_base (scripts/trigger_test.py); rewritten, no text copied"
---

# Skill Audit

Keep a skill library small and trustworthy: every skill does one job, no two skills fight over the same request, and nothing is quietly out of date. This skill only reads and reports. Changing a skill is a separate step.

## When not to use

- Finding published skills to add: use a discovery skill (for example `skill-discovery`).
- Checking whether one skill works: use an evaluation skill (for example `skill-evaluator`).
- Fixing a skill that is known to be wrong: use an improvement skill (for example `skill-improvement`).

## Step 1: Take inventory

List the skills in scope: the folder the user names, or every skill folder in the repository. For each skill, record:

- `name`, `description`, `metadata.version`, `metadata.origin`, and its path;
- whether `evals/cases.md` exists;
- the date of its last change (`git log -1 --format=%cs -- <skill-path>`, or "not committed");
- the date of its latest evaluation report (`evals/<skill-name>/<YYYY-MM-DD>.md`), or "none".

## Step 2: Find overlap

- **Same name:** two folders with the same `name`. An agent can load only one of them, and installing one can overwrite the other.
- **Competing descriptions:** for each should-trigger prompt in a skill's `evals/cases.md`, read every other skill's `description` and ask whether it also claims that prompt. If it does, the two skills overlap, and that prompt is the evidence.
- **Skills without test cases:** compare their descriptions directly, and mark the overlap check for them as limited.

Shared keywords alone are only a hint. Agents choose a skill by what its description means, so report an overlap only with a prompt both skills would claim.

## Step 3: Find contradictions

For each overlapping pair, and each pair that covers the same kind of task, read both bodies. A contradiction is two instructions that cannot both be followed in the same situation. Quote both lines with their file paths. Different wording for the same advice is not a contradiction.

## Step 4: Find staleness

Report only signals you can check:

| Signal | How to check |
| --- | --- |
| Frontmatter is invalid | Run `skills-ref validate <skill-path>` if it is available; otherwise check by hand and say so |
| A relative link points to a missing file | Open every relative link in the skill's files |
| No test cases | `evals/cases.md` is missing |
| No evaluation, or the evaluation is older than the last change | Compare the two dates from Step 1 |
| The published source has newer commits | See below |

For a skill whose `metadata.origin` names a repository and commit, run `git ls-remote <repository-url> HEAD` and compare. If the commits differ, give the comparison link `https://github.com/<owner>/<repo>/compare/<old>...<new>` for GitHub sources. This shows that the repository moved, not that this skill's folder changed; say so.

Without network access, skip this signal and say that upstream was not checked.

## Step 5: Recommend

Give each finding one recommendation and the skill that carries it out:

| Finding | Recommendation |
| --- | --- |
| Two skills do the same job | **Merge** into one, with a skill-creation skill (Extend the one to keep), then retire the other |
| Two skills overlap only at the edges | **Sharpen** both descriptions so each says what it does not cover |
| Contradiction | **Decide** which instruction is right with the user, then fix the other with an improvement skill |
| Invalid frontmatter, broken link | **Fix**, with a skill-creation skill |
| No test cases | **Add cases**, with a skill-creation skill |
| No evaluation, or an outdated one | **Re-evaluate**, with an evaluation skill |
| Source has moved on | **Review the upstream diff**, then update (Extend) or keep the pinned commit on purpose |
| Nothing in the library uses it and the user confirms it is unused | **Retire** |

Do not edit, move, merge or delete anything. Show the report; save it to a file only if the user asks.

## Output

```markdown
## Skill audit: <scope>, <N> skills, <date>

**Checked:** names, descriptions against <N> test prompts, contradictions in <N> pairs, frontmatter, links, test cases, evaluation dates, upstream for <N> skills
**Not checked:** <what and why, or "none">

| # | Skills | Finding | Evidence | Recommendation |
| --- | --- | --- | --- | --- |
| 1 | <a>, <b> | Overlap | Both claim: "<prompt from a's cases>" | Sharpen descriptions |

**No findings for:** <skills with nothing to report>
```

## Edge cases

- **A finding depends on a judgment call** (for example whether two descriptions both claim a prompt): state the reason, and mark it "possible" rather than certain.
- **The library is clean:** say so plainly, and list what was checked. Do not invent findings.
- **A skill comes from an agent's installed skills, not the repository:** include it if the user asked for the whole library, and record where it lives.
