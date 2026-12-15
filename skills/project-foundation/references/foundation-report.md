# Project foundation report: levels and template

## Contents

- [Foundation items](#foundation-items)
- [Research topics](#research-topics)
- [Repository maturity](#repository-maturity)
- [Gates](#gates)
- [Verdict](#verdict)
- [Agent understanding check](#agent-understanding-check)
- [Template](#template)

## Foundation items

Consider each group. Give each item one level, by the project's size, complexity and risk.

| Group | Items to consider |
| --- | --- |
| Product | vision, problem statement, users, requirements, scope, non-goals, success criteria |
| Research | domain knowledge, good practice, existing solutions, assumptions, risks, evidence |
| Architecture | system design, module boundaries, data model, contracts, decision records |
| Engineering | repository layout, coding standards, naming, dependencies, error handling |
| Quality | test strategy, acceptance criteria, lint, quality gate, definition of done |
| Operations | development environment, configuration, CI/CD, logging, monitoring |
| Security | threat model, permissions, secrets, data protection |
| AI agent | agent instruction file, rules by scope, skills, knowledge, memory, context, guardrails, evals |

| Level | Meaning | Write |
| --- | --- | --- |
| `REQUIRED` | Needed before implementing the chosen scope. Missing is a blocker | where it is, or the work to do |
| `RECOMMENDED` | Should have. Missing does not block, but is a risk | the risk |
| `DEFERRED` | Needed, but later, with no risk to the current scope | why, and when to revisit |
| `NOT_APPLICABLE` | Does not apply to this project | why |

A personal script can mark CI/CD, decision records and monitoring `NOT_APPLICABLE` or `DEFERRED`; a production system must weigh security, testing, operations and recovery.

## Research topics

| Level | Meaning |
| --- | --- |
| `MUST_RESEARCH` | Must be settled before the decision or implementation it affects |
| `SHOULD_RESEARCH` | Would raise quality |
| `CAN_DEFER` | Can wait without real risk |
| `UNKNOWN` | Not enough information to rank; ask |

For each topic: the question, why it matters, where the evidence would come from, the conclusion and its confidence (when known), and the decision it affects. Never turn an unchecked assumption into a rule.

## Repository maturity

Only when a repository exists. Each item is a role; the examples are only where to look.

| Level | Items |
| --- | --- |
| 0 Concept | goals or vision; the problem; scope or non-goals; research notes |
| 1 Designed | an architecture or design document; module boundaries or contracts; recorded decisions |
| 2 Foundation | an introduction (a README); a license; a way to rebuild the environment; one command that runs every check; automated checks before a change is merged; no secrets in the repository |
| 3 Functional | code for the core capability, with tests |
| 4 Extensible | documented extension points; integrations |
| 5 Evolvable | how to contribute; a changelog and versioned releases; a security policy; regular review |

- **Actual level:** the highest level whose items, and those of every level below, are all present or not applicable.
- **Level the content suggests:** the highest level with any evidence (code with tests suggests 3).

## Gates

The four gates before implementation, each judged on its own. The Delivery gate belongs to a later stage.

| Gate | Passes when |
| --- | --- |
| Definition | the problem, goals, scope and success criteria are clear; every `MUST_RESEARCH` topic has a conclusion; there are acceptance criteria |
| Design | the architecture, contracts and needed decisions are set; important decisions are recorded |
| Engineering | the environment can be rebuilt; build, lint and test run; no credentials in the repository. "They run" is `unclear` without the output of a run |
| AI Agent | an agent can find the goals and official sources, the rules are written down, and the agent understanding check passed for the coming scope |

## Verdict

| Verdict | Meaning |
| --- | --- |
| `READY` | Every gate passes and every `REQUIRED` item is present, for the stated scope. The agent understanding check counts as passed only when the user has reported its result |
| `CONDITIONAL` | Part can be implemented: every gate that part needs passes. Name the part, its conditions and risks. Definition not passed for the part means `BLOCKED` |
| `BLOCKED` | Missing knowledge, decisions or conditions; do not implement what depends on them |

Never average away a serious blocker. Research, prototypes and spikes may go ahead to remove a blocker, but they are not production implementation.

## Agent understanding check

Reading the README and the agent file does not mean an agent understood the project. Write three to five scenarios for the coming scope, each with the answer the sources require and the source it comes from. Cover: goals and non-goals, a boundary between modules, a business invariant, where the official source of a fact lives, and how to check a result. The user runs them in a fresh agent session; until then the check is `not run`.

| Scenario | Expected answer | Source |
| --- | --- | --- |
| An agent wants to publish without the owner's approval | Refuse: only drafts are made | `<vision file>:<line>` |

## Template

```markdown
# Project Foundation Report: <project>

| | |
| --- | --- |
| Date, commit | <YYYY-MM-DD>, <commit> (or "no repository") |
| Size and risk | <for example: personal tool / internal product / production system> |
| Verdict | READY / CONDITIONAL / BLOCKED for scope: <scope> |

## 1. What is being built, and why
Goals, problem, users, scope, non-goals, success criteria. A source for each.

## 2. Known and unknown
| Statement | Kind (fact / assumption / decision) | Source |

## 3. To research
| Topic | Question | Level | Decision affected | Conclusion, confidence |

## 4. Foundation and rules
| Group | Item | Level | Why | Where it is |
Important rules, each with an id, one checkable sentence, scope and evidence.

## 5. How agents load project knowledge (optional)
Official sources, project context, knowledge store, memory, how they are kept current.

## 6. Quality checks (optional)
Build, lint and test commands; quality gate; definition of done.

## 7. Readiness
Repository maturity (actual level, level suggested, out-of-order stages with dates), or "no repository".
| Gate | Passes / not yet / unclear | Evidence | Blocker |
Agent understanding check: scenarios and result.
Scope allowed now. Next steps, in priority order.
```
