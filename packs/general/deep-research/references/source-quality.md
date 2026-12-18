# Source quality

Read this at step 4 when the depth is decision or deep dive; overview does not need it. It says which sources to prefer for each kind of claim, and how to weigh sources that disagree. It holds no rule of any field: apply it to the field of the question.

## Prefer by kind of claim

| Claim about | Prefer | Treat with care |
| --- | --- | --- |
| How a language, library or tool behaves | Its specification or official documentation for the version in use | Posts and answers written for another version |
| Which version added, changed or removed a feature | Release notes, changelog, migration guide | Undated posts |
| Recommended practice | Official guidance, professional references, evidence from real operation | One author's preference |
| Security | Authoritative security standards and guidance | Advice that names no threat it addresses |
| Performance | Benchmarks that state method, environment, data size and baseline | A vendor's figure under unstated or unlike conditions |
| Interface and accessibility | Accessibility standards, platform guidelines, usability research | Opinion pieces |
| Quality of an agent skill | Its source files, fixtures, execution traces and evaluation results | Its description or README alone |
| Effect in real operation | Operational data and matching experiments | Surveys of belief or preference |

## Published skills, blogs and roundups

Use them to find topics to check. A rule they state about the field holds only once an authoritative source from the table backs it.

## When sources disagree

1. **Scope:** which version, date, setting and population does each source cover? A claim about another version does not contradict the documentation of the version in use; say which version each one describes.
2. **Authority:** who is responsible for the behavior? The maintainer's documentation for the version in use outranks a third-party post about it.
3. Never average two claims. If scope and authority do not settle the disagreement, report both and say what would settle it.

## Benchmarks

Before using a benchmark figure, note who measured, the data size and shape, the threads or concurrency, warm or cold runs, the hardware, the baseline and the number of runs. Compare these with the user's situation. When they differ, the figure does not transfer: say so, and suggest measuring the user's own workload.

## Searching for evidence against

For each main claim, search with wordings such as: limitations, when not to use, regression, slower, failure, known issues, criticism, migration problems, and the claim against a simpler alternative. Read what you find before citing it (step 5).
