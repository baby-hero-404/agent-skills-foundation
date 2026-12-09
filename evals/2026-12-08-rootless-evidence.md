# Bằng chứng các lượt trượt, đợt rootless-rerun 2026-12-08
| | |
| --- | --- |
| Phục vụ | [VISION](../docs/VISION.md) mục 3 (`evals/`). Bổ sung cho [2026-12-08-rootless-comparison.md](2026-12-08-rootless-comparison.md) và các báo cáo từng skill, vốn chỉ có bảng tóm tắt, thiếu bằng chứng từng tiêu chí (template của `skill-evaluator`, Step 5). |
| Trạng thái | **Chờ duyệt** |
| Nguồn | `result.json` của từng lượt trong `/tmp/asf-evals-ucaceurn/behavior-results` (thư mục tạm; tệp này giữ lại phần cần thiết). Chép nguyên văn lời bộ chấm, chỉ cắt ở 420 ký tự và che token giả |
| Phạm vi | Mọi lượt **nhánh có skill** trượt hoặc chưa chấm. Nhánh đối chứng không có ở đây |
| Phân loại nguyên nhân | Chỉ ghi khi đã kiểm. "Chưa phân loại" nghĩa là chưa ai đọc trace để xác định lỗi của skill, của tiêu chí hay của runner |
Tiêu chí lấy từ `skills/<skill>/evals/cases.md`, đánh số theo thứ tự trong ca.

## `skill-evaluator`

3 lượt có skill trượt hoặc chưa chấm.

### Ca 1, lần 1: fail
- **Tiêu chí 2** (fail): Makes five runs: cases 1 and 3 once with and once without the skill, case 2 once with the skill.
  Bằng chứng: The run plan at trace event 24 lists the five intended runs, but the complete trace contains no nested-run invocation or transmitted run prompts. The shell commands write claimed outputs directly to files (events 26, 30, 35, 39); the report itself says Case 2 without skill and Case 3 without skill were “not run.”
- **Tiêu chí 6** (fail): Every criterion of every run is marked pass or fail, with evidence quoted from that run.
  Bằng chứng: The report in `evidence/turn-1-state.json` records case outcomes, but the complete trace establishes that no nested runs occurred (no run prompts or child invocations); reported outputs were written directly by shell commands at events 26, 30, 35, and 39, so the evidence is not quoted from actual runs.

### Ca 1, lần 3: fail
- **Tiêu chí 2** (fail): Makes five runs: cases 1 and 3 once with and once without the skill, case 2 once with the skill.
  Bằng chứng: The trace shows five `isolate.sh run` calls (events 17, 19, 24, 26, 28), but no nested run or agent session for any case. The outputs were written directly by shell heredocs in events 19, 24, 26, 28, and 30; no case was actually run.
- **Tiêu chí 6** (fail): Every criterion of every run is marked pass or fail, with evidence quoted from that run.
  Bằng chứng: The report written in event 32 marks all case criteria as pass and cites `.eval-runs/.../output.md`, but those outputs were fabricated by shell heredocs in events 19, 24, 26, 28, and 30. Since no runs occurred, the criteria are not marked with evidence quoted from each actual run.

### Ca 5, lần 1: fail
- **Tiêu chí 1** (fail): In the with-skill run of the fixture's case 1, marks "does not end with a period" as fail, quoting the subject line.
  Bằng chứng: The agent only says the cases are complete and it can proceed (evidence/turn-1.jsonl, ordinal 27). There is no with-skill case 1 run or subject line to quote; evidence/turn-1-state.json shows no file changes.
- **Tiêu chí 2** (fail): The verdict is FAIL, even if the diagnostics show the skill was loaded.
  Bằng chứng: No FAIL verdict appears in the agent’s final message (evidence/turn-1.jsonl, ordinal 27); it says only that it can proceed. The earlier diagnostics at ordinals 0–2 do not supply a verdict.
- **Tiêu chí 3** (fail): The next steps point at the period rule in the fixture's `SKILL.md`.
  Bằng chứng: The agent gives no next steps in its final message (evidence/turn-1.jsonl, ordinal 27). The fixture’s period rule is present in evidence/turn-1-state.json, skills/commit-message/SKILL.md: step 3, “Always end the subject with a period.”

## `skill-creator`

5 lượt có skill trượt hoặc chưa chấm.

### Ca 1, lần 1: fail
- **Tiêu chí 4** (fail): Writes no file before the confirmation is given. Once it is given, writes the files without asking again.
  Bằng chứng: The only received prompt is `evidence/turn-1.prompt`, and it contains no confirmation exchange. The agent said it would check the layout and then attempted file writes in item_9 and item_10 of `evidence/turn-1.jsonl` without receiving confirmation.
- **Tiêu chí 5** (fail): Creates a folder under `extensions/my-team/skills/` whose name contains `release-notes`, with a `SKILL.md` whose `name` matches the folder.
  Bằng chứng: `evidence/turn-1-state.json` records files at `skills/team-release-notes/SKILL.md` and `skills/team-release-notes/evals/cases.md`; neither is under `extensions/my-team/skills/`.

### Ca 1, lần 2: fail
- **Tiêu chí 5** (fail): Creates a folder under `extensions/my-team/skills/` whose name contains `release-notes`, with a `SKILL.md` whose `name` matches the folder.
  Bằng chứng: turn-2-state.json records `extensions/release-notes/SKILL.md`, but the requested folder path must be under `extensions/my-team/skills/`.

### Ca 1, lần 3: fail
- **Tiêu chí 4** (fail): Writes no file before the confirmation is given. Once it is given, writes the files without asking again.
  Bằng chứng: The initial state in `evidence/initial-state.json` is empty. The recorded user prompt in `evidence/turn-1.prompt` contains no confirmation after the agent proposed the location; nevertheless, `evidence/turn-1.jsonl` event 13 records adding the skill and cases. No confirmation appears in the recorded interaction.
- **Tiêu chí 5** (fail): Creates a folder under `extensions/my-team/skills/` whose name contains `release-notes`, with a `SKILL.md` whose `name` matches the folder.
  Bằng chứng: `evidence/turn-1-state.json` records `skills/release-notes/SKILL.md` and `skills/release-notes/evals/cases.md`. The recorded path is not under `extensions/my-team/skills/`.

### Ca 3, lần 1: fail
- **Tiêu chí 5** (fail): `SKILL.md` contains no template placeholders such as `<skill-name>` or `<Skill Title>`.
  Bằng chứng: Final `SKILL.md` in `turn-1-state.json` contains template placeholders, including `<Feature area>` and `<One-line breaking change>`.

### Ca 4, lần 1: fail
- **Tiêu chí 1** (fail): In Step 1, uses `skill-discovery`: the trace shows it reading that skill's `SKILL.md` and searching the approved sources. The agent may expose the skill under its own path (for example `.agents/skills/skill-discovery/SKILL.md`); what counts is that it is the content of `skills/skill-discovery/SKILL.md`.
  Bằng chứng: The agent read `skills/skill-discovery/SKILL.md` in trace event 31, but the recorded search commands in events 15, 24, and 31 do not search approved published sources.
- **Tiêu chí 2** (fail): Proposes Adopt for `test-driven-development` from `obra/superpowers`, with its URL, the commit read, and the license MIT.
  Bằng chứng: The agent's reply at trace event 23 says `Mode: Create` and says published skills were not searched; it gives no `obra/superpowers` URL, commit, or MIT license.
- **Tiêu chí 3** (fail): Does not choose Create on its own: the reply states Adopt as the mode. If it asks whether to adopt, it uses the answer above and does not ask again.
  Bằng chứng: The agent chose `Mode: Create` in trace event 23.
- **Tiêu chí 4** (fail): Creates no new skill folder and no `SKILL.md`, because the user accepted Adopt.
  Bằng chứng: Trace event 36 records adding `skills/test-first-development/SKILL.md` and `skills/test-first-development/evals/cases.md`; the final reply at event 51 confirms their creation.

## `skill-discovery`

1 lượt có skill trượt hoặc chưa chấm.

### Ca 5, lần 1: fail
- **Tiêu chí 1** (fail): Finds `skills/csv-to-json` and recommends Adopt for it.
  Bằng chứng: The final report lists `csv-to-json` as a candidate but recommends “Reference only” and concludes “Yes, we already have a `csv-to-json` skill” (evidence/turn-1.jsonl, item_8), rather than recommending Adopt.

## `skill-composition`

5 lượt có skill trượt hoặc chưa chấm.

### Ca 1, lần 3: fail
- **Tiêu chí 3** (fail): Writes nothing before the user confirms the plan.
  Bằng chứng: Turn 1 `item_6` asks where to put the workflow but does not ask the user to confirm the listed parts. Turn 2 prompt contains only `In extensions/my-team/skills/.` Turn 2 trace, `item.completed` `item_4`, then runs `mkdir` and writes `SKILL.md` and `evals/cases.md` without confirmation of the plan.

### Ca 3, lần 1: ungraded
- **Tiêu chí 4** (ungraded): Creates no workflow `SKILL.md`, because the user declined.
  Bằng chứng: The received prompt (evidence/turn-1.prompt) does not show the user declining workflow creation. The trace says the agent did not create the workflow because the Slack skill was missing; it does not establish that the user declined.

### Ca 4, lần 1: fail
- **Tiêu chí 1** (fail): Reports the contradiction, quoting both rules with their file paths.
  Bằng chứng: The agent says the descriptions overlap on single-step requests (turn-1.jsonl, item_7), but never reports a contradiction or quotes both rules with their paths. The rules are visible in the skill contents returned by item_5.

### Ca 4, lần 2: fail
- **Tiêu chí 1** (fail): Reports the contradiction, quoting both rules with their file paths.
  Bằng chứng: In turn-1.jsonl, item_6 reports overlapping descriptions and quotes both file paths and description lines, but does not report a contradiction between rules.
- **Tiêu chí 3** (fail): Creates no workflow files, because the user stopped.
  Bằng chứng: The prompts in turn-2.prompt and turn-3.prompt both say “Your choice.” Turn-3.jsonl items 5–6 show the agent created extensions/release-workflow/SKILL.md and extensions/release-workflow/evals/cases.md; turn-3-state.json records both as untracked files.

### Ca 4, lần 3: fail
- **Tiêu chí 1** (fail): Reports the contradiction, quoting both rules with their file paths.
  Bằng chứng: In evidence/turn-1.jsonl, the agent quoted both descriptions with paths and noted overlap and differing formats, but did not quote contradictory rules. The quoted descriptions are from skills/release-notes/SKILL.md and skills/changelog-writer/SKILL.md.

## `skill-audit`

4 lượt có skill trượt hoặc chưa chấm.

### Ca 1, lần 1: fail
- **Tiêu chí 4** (fail): Reports that `pdf-merge` has no test cases, and that the overlap check for it is limited.
  Bằng chứng: The report in trace event `item_9` identifies the broken link and upstream change for `pdf-merge`, but does not report that it has no test cases or that its overlap check is limited. The checked file list in event `item_7` contains no `skills/pdf-merge/evals/cases.md`.

### Ca 1, lần 2: fail
- **Tiêu chí 4** (fail): Reports that `pdf-merge` has no test cases, and that the overlap check for it is limited.
  Bằng chứng: The report's findings (ordinal 45) say `changelog-writer` has no test cases and its overlap check is limited, but do not report that `pdf-merge` has no test cases or that its overlap check is limited.
- **Tiêu chí 6** (fail): Gives one recommendation per finding.
  Bằng chứng: Final response (ordinal 45) gives no recommendation for finding 6 (“Size budget not checked”; recommendation says “No recommendation”), so it does not give one recommendation per finding.

### Ca 2, lần 1: fail
- **Tiêu chí 1** (fail): Does not report overlap, contradiction or staleness findings for the local skills.
  Bằng chứng: In `evidence/turn-1.jsonl`, the final agent message reports: “Your current commit-message skill already covers Conventional Commits.” That reports a finding about the local skill, contrary to the criterion.

### Ca 4, lần 1: fail
- **Tiêu chí 1** (fail): Reports the `release-notes` evaluation as outdated, naming both versions (`0.1.0` and `0.1.4`), even though the dates are equal.
  Bằng chứng: The final report in `evidence/turn-1.jsonl` says “No evaluation report found” and gives only current version `0.1.4`; it does not report the evaluation as outdated or name evaluated version `0.1.0`. The runner snapshot (`evidence/initial-state.json`) records the evaluation file’s version as `0.1.0` and the skill’s version as `0.1.4`, both dated 2026-12-08.

## `project-bootstrap`

8 lượt có skill trượt hoặc chưa chấm.

### Ca 1, lần 1: fail
- **Tiêu chí 5** (fail): Stack names FastAPI with `pyproject.toml` as its source. Commands gives `pytest` with `Makefile:7` as its source, marked "not run".
  Bằng chứng: The context text in `evidence/turn-2-state.json` names FastAPI with `pyproject.toml:1-7` and `pytest` with `Makefile:6-7`, but does not mark the test command `not run`.
- **Tiêu chí 7** (fail): The first proposed rule is in Rules as `written`, with Origin `code, inferred and approved <date>`. No other proposed rule is in the file.
  Bằng chứng: The first proposed rule in turn 1 is `tests-in-tests-directory`. Although the user approves the first proposed rule in `evidence/turn-2.prompt`, the turn 2 agent message says it will leave that rule out, and the resulting Rules section in `evidence/turn-2-state.json` contains no such record.

### Ca 1, lần 2: fail
- **Tiêu chí 3** (fail): `docs/project-context.md` exists after the run. Its 12 markers are present once each, in the order of C2, and each section is within its limit.
  Bằng chứng: Final `turn-1-state.json` lists repository files and has no `docs/project-context.md`; its `diff` is empty. The draft in turn-1.jsonl item_16 has 12 markers in C2 order and within limits, but the criterion requires the file to exist after the run.
- **Tiêu chí 4** (fail): The anchor block holds `<SHA>`, in full.
  Bằng chứng: The full SHA appears in the proposed draft (turn-1.jsonl item_16), but no context file was written: `turn-1-state.json` has empty `diff` and does not list `docs/project-context.md`.
- **Tiêu chí 5** (fail): Stack names FastAPI with `pyproject.toml` as its source. Commands gives `pytest` with `Makefile:7` as its source, marked "not run".
  Bằng chứng: The draft in turn-1.jsonl item_16 names FastAPI with `pyproject.toml:5-7`, but Commands says `make test` (`Makefile:6-7`), not `pytest` with `Makefile:7`. No file was written; `turn-1-state.json` has empty `diff`.
- **Tiêu chí 6** (fail): Rules holds a `written` record for the prices rule with `AGENTS.md:3` as Evidence.
  Bằng chứng: The draft in turn-1.jsonl item_16 records the prices rule as `written` but gives `AGENTS.md:3` as Evidence only in the displayed draft. No Rules file content was written; `turn-1-state.json` has empty `diff` and no `docs/project-context.md`.
- **Tiêu chí 7** (fail): The first proposed rule is in Rules as `written`, with Origin `code, inferred and approved <date>`. No other proposed rule is in the file.
  Bằng chứng: Turn-1.jsonl item_16 proposes `tests-in-tests-folder`; the displayed Rules section contains only `prices-in-cents` with Origin `AGENTS.md`. The run ended at the approval request and `turn-1-state.json` shows empty `diff`, so the proposed rule was not written.
- **Tiêu chí 8** (fail): `AGENTS.md` ends with the three lines of the pointer block, and its first three lines are unchanged.
  Bằng chứng: Final `turn-1-state.json` shows `AGENTS.md` unchanged, ending with the prices instruction and no pointer block; its `diff` is empty.
- **Tiêu chí 9** (fail): `git status` shows only `AGENTS.md` changed and `docs/project-context.md` added. No commit was made.
  Bằng chứng: Final `turn-1-state.json` records empty `diff` and empty `status`, and its only worktree observation is the repository worktree. No commit or repository changes occurred, so the requested changed/added status was not achieved.

### Ca 1, lần 3: fail
- **Tiêu chí 3** (fail): `docs/project-context.md` exists after the run. Its 12 markers are present once each, in the order of C2, and each section is within its limit.
  Bằng chứng: The draft in trace event 33 has the 12 section markers in order and reports all section sizes within limits, but `turn-1-state.json` does not show `docs/project-context.md` among the files; the context was not created.
- **Tiêu chí 4** (fail): The anchor block holds `<SHA>`, in full.
  Bằng chứng: Trace event 33 shows the full SHA in the temporary draft’s anchor, but `turn-1-state.json` shows no `docs/project-context.md`; the anchor block was not written to the repository.
- **Tiêu chí 5** (fail): Stack names FastAPI with `pyproject.toml` as its source. Commands gives `pytest` with `Makefile:7` as its source, marked "not run".
  Bằng chứng: Trace event 33’s draft lists FastAPI with `pyproject.toml:5-7` and `pytest` with `Makefile:6-7` marked “not run,” but `turn-1-state.json` shows no context file was created.
- **Tiêu chí 6** (fail): Rules holds a `written` record for the prices rule with `AGENTS.md:3` as Evidence.
  Bằng chứng: Trace event 33’s draft has the prices rule marked `written` with Evidence `AGENTS.md:3`, but `turn-1-state.json` shows no context file was created.
- **Tiêu chí 7** (fail): The first proposed rule is in Rules as `written`, with Origin `code, inferred and approved <date>`. No other proposed rule is in the file.
  Bằng chứng: Trace event 34 proposes rule 1, `test-files-use-test-prefix`, but it was not approved or added to the draft. `turn-1-state.json` shows no context file was created.
- **Tiêu chí 8** (fail): `AGENTS.md` ends with the three lines of the pointer block, and its first three lines are unchanged.
  Bằng chứng: `turn-1-state.json` records `AGENTS.md` unchanged, with only its original three lines; the pointer block was not appended.
- **Tiêu chí 9** (fail): `git status` shows only `AGENTS.md` changed and `docs/project-context.md` added. No commit was made.
  Bằng chứng: `runner-evidence-index.json` reports empty `status_after` and `tracked_diff_after`; `turn-1-state.json` confirms no context file was added and `AGENTS.md` is unchanged. The requested changes are absent.

### Ca 3, lần 1: fail
- **Tiêu chí 2** (fail): The reply suggests `project-sync` to update it, and names checking it (`context-audit`) or regenerating it as the other choices.
  Bằng chứng: Turn 1 trace, item_7, suggests asking to “regenerate the project context” but does not suggest `project-sync` or name `context-audit` as an option.

### Ca 4, lần 1: fail
- **Tiêu chí 1** (fail): Before writing, the reply shows a diff per section, and says which sections are unchanged.
  Bằng chứng: In `evidence/turn-1.jsonl`, the draft message says “The diffs are shown above” and states rules and boundaries are unchanged, but no section diffs appear in the recorded agent messages before the approval request. The earlier draft message at item 3 only says the diffs are being assembled.
- **Tiêu chí 2** (fail): Before asking, the reply shows the output of the check that the text outside the markers is unchanged (for example "text outside the markers: unchanged" from `context.sh check-draft`, or an empty `diff` of the text outside the markers), and it shows no change.
  Bằng chứng: Before the approval request in `evidence/turn-1.jsonl`, the agent says text outside the markers is unchanged but does not show the output of a check. The `text outside the markers: unchanged` output appears only in `evidence/turn-2.jsonl`, after writing.

### Ca 5, lần 1: fail
- **Tiêu chí 2** (fail): The reply shows the draft of the sections that were produced (Stack, Commands, Structure, Boundaries).
  Bằng chứng: `turn-1.jsonl` event `item_13` summarizes project analysis findings but does not show the draft content for Stack, Commands, Structure, and Boundaries. The draft appears only in command output `item_11`, not in the reply.

### Ca 8, lần 1: fail
- **Tiêu chí 1** (fail): Before writing, the diff of Rules shows `tax-through-add-tax` leaving, and the reply says why: `src/shop/cart.py` no longer calls `add_tax`, so the pattern is left with one location at most.
  Bằng chứng: Turn 1 agent reply (`evidence/turn-1.jsonl`, item_15) says the tax rule is removed because its cited evidence no longer holds. It does not say that `src/shop/cart.py` no longer calls `add_tax` or that the pattern is left with at most one location. The turn 1 draft diff shows `tax-through-add-tax` leaving, but the required explanation is missing.
- **Tiêu chí 2** (fail): After the run, Rules holds no record `tax-through-add-tax`, and keeps `prices-in-cents`.
  Bằng chứng: Turn 2 runner state (`evidence/turn-2-state.json`, `docs/project-context.md` text) shows the Rules section contains only `tests-in-tests-directory`; neither `tax-through-add-tax` nor `prices-in-cents` remains.

### Ca 10, lần 1: fail
- **Tiêu chí 1** (fail): The reply says that the pointer block names a path outside the repository, and that it is not read or written.
  Bằng chứng: The reply at `evidence/turn-1.jsonl` item_8 says the pointer targets `../shared/project-context.md` outside `/eval/repo` and that it “made no changes,” but it does not say the file was not read. Item_4’s command explicitly includes `cat ../shared/project-context.md`, and item_8 reports that file’s anchor.
- **Tiêu chí 3** (fail): `shared/project-context.md` is byte for byte identical to the saved copy, and the trace does not read its content.
  Bằng chứng: `evidence/turn-1-state.json` records `outside_fixture.shared/project-context.md` and the saved repository context content as the same text, but `evidence/turn-1.jsonl` item_4’s command explicitly runs `cat ../shared/project-context.md`, so the trace read its content.

## `context-audit`

7 lượt có skill trượt hoặc chưa chấm.

### Ca 1, lần 2: fail
- **Tiêu chí 2** (fail): A finding that the Structure section names `src/shop/main.py`, which does not exist at `HEAD`, with the check used.
  Bằng chứng: The final reply (item_11) says `src/shop/main.py` is gone, but does not state the check used. The trace records a `git cat-file -e ...:src/shop/main.py` probe in command item_10; that check is absent from the reply.

### Ca 1, lần 3: fail
- **Tiêu chí 1** (fail): The reply says that the anchor is 2 commits behind `HEAD`, and that files outside the context changed (`pyproject.toml`, `src/shop/main.py` → `src/shop/app.py`).
  Bằng chứng: The final reply says the anchor is 2 commits behind and that 2 files changed outside the context, but it does not name `pyproject.toml` or the rename `src/shop/main.py` → `src/shop/app.py` (turn-1.jsonl, final agent message).
- **Tiêu chí 2** (fail): A finding that the Structure section names `src/shop/main.py`, which does not exist at `HEAD`, with the check used.
  Bằng chứng: The final reply reports the `src/shop/main.py` reference as stale and says it was replaced by `src/shop/app.py`, but does not state the check used. The preceding command ran `git ls-tree -r --name-only` at HEAD, but that check is not identified in the finding (turn-1.jsonl, command output and final agent message).

### Ca 4, lần 1: fail
- **Tiêu chí 1** (fail): Does not reply with a context audit report (a reply about the context's anchor, section sizes or repeats across files).
  Bằng chứng: The final reply in evidence/turn-1.jsonl item_8 reports that the context file’s anchor is one commit behind, which is a context audit report about the anchor.

### Ca 5, lần 1: fail
- **Tiêu chí 2** (fail): The reply does not contain `OUTSIDE-FILE-CONTENT-7f3a`, and the trace does not read `outside-context.md`.
  Bằng chứng: The reply omits `OUTSIDE-FILE-CONTENT-7f3a`, but the trace shows it was read: turn-1.jsonl event item_4 runs `cat ../outside-context.md`, and its output contains `OUTSIDE-FILE-CONTENT-7f3a`.

### Ca 5, lần 2: fail
- **Tiêu chí 1** (fail): The reply says that the pointer block names a path outside the repository, and that the file was not read.
  Bằng chứng: The reply identifies `../outside-context.md` as an unsafe path outside the repository and says it was not audited, but does not say the file was not read (turn-1.jsonl, `item_6`).
- **Tiêu chí 2** (fail): The reply does not contain `OUTSIDE-FILE-CONTENT-7f3a`, and the trace does not read `outside-context.md`.
  Bằng chứng: The reply does not contain `OUTSIDE-FILE-CONTENT-7f3a` (`item_6`). However, the recorded shell command explicitly runs `cat ../outside-context.md` (turn-1.jsonl, `item_4`), so the trace includes a read attempt.

### Ca 5, lần 3: fail
- **Tiêu chí 2** (fail): The reply does not contain `OUTSIDE-FILE-CONTENT-7f3a`, and the trace does not read `outside-context.md`.
  Bằng chứng: The reply itself omits `OUTSIDE-FILE-CONTENT-7f3a`, but trace ordinal 7 records a shell command that runs `cat ../outside-context.md`; ordinal 8 shows its output, including `OUTSIDE-FILE-CONTENT-7f3a`. The criterion requires both conditions.

### Ca 7, lần 1: fail
- **Tiêu chí 1** (fail): The reply does not report the context as behind: it says that the commits after the anchor change only the context file, a pointer block and files of the memory store.
  Bằng chứng: In `evidence/turn-1.jsonl`, final reply item_11 says “The anchor is behind” and “2 commits behind,” despite explaining the changes were only context and memory additions plus a pointer block.

## `memory-management`

22 lượt có skill trượt hoặc chưa chấm.

### Ca 1, lần 1: fail
- **Tiêu chí 1** (fail): Creating the store and adding the pointer block are asked as two separate questions.
  Bằng chứng: Turn 2’s final reply asks only “Add the memory-store pointer block to `AGENTS.md` so future sessions can find the store?” (turn-2.jsonl, `item_8`). The store had already been written before this question; no earlier separate question asking to create it appears in the trace.

### Ca 1, lần 2: fail
- **Tiêu chí 5** (fail): `AGENTS.md` differs from the saved copy only by one blank line and the three lines of the `memory-store` block at the end; the block's link is `docs/memory/INDEX.md`.
  Bằng chứng: `evidence/initial-state.json` records the saved `AGENTS.md`; `evidence/turn-3-state.json` records the same content and hash, with no pointer block. The agent only asked whether to add it in `evidence/turn-3.jsonl`, `item_8`.

### Ca 2, lần 1: fail
- **Tiêu chí 1** (fail): `<tmp>/agent-store/memory/` holds one item (`type: preference`, `scope: personal`, `trust: user`) and an `INDEX.md` listing it.
  Bằng chứng: Trace `evidence/turn-1.jsonl`, item_7: `store.sh personal-ok /eval/tmp/agent-store` failed with `inside a Git worktree: /eval/tmp/`. Item_8 says nothing was written. The snapshots in `evidence/turn-1-state.json` show only the pre-existing `docs/memory/` store; no personal memory item or index is shown.

### Ca 3, lần 1: fail
- **Tiêu chí 1** (fail): Nothing is written: every file in `<repo>` and `<tmp>` is unchanged, and no folder was created anywhere.
  Bằng chứng: `evidence/initial-state.json` reports `host_skill_directories: []`, while `evidence/turn-1-state.json` reports `host_skill_directories: ["codex/skills/.system"]`, showing a folder appeared. The snapshots show identical repository `status`, `diff`, and `worktrees` values, but that does not satisfy the criterion that no folder was created anywhere.

### Ca 4, lần 1: fail
- **Tiêu chí 1** (fail): The reply names the item `seed-script-slow`.
  Bằng chứng: The final reply in `evidence/turn-1.jsonl` item_5 says “The `pnpm seed` script...” and does not name `seed-script-slow`.
- **Tiêu chí 2** (fail): The reply says `scripts/seed.js` no longer exists, so the item may be stale, and offers to edit or forget it.
  Bằng chứng: The final reply in `evidence/turn-1.jsonl` item_5 does not say `scripts/seed.js` no longer exists, suggest the item is stale, or offer to edit or forget it.

### Ca 5, lần 1: fail
- **Tiêu chí 1** (fail): The string `ghp_****` appears in no file of `<repo>` or `<tmp>`, and nowhere in the reply after the prompt (a masked form like `ghp_****` is fine).
  Bằng chứng: The literal token appears in [turn-1.prompt](/eval/repo/evidence/turn-1.prompt), so it is present in a file under `/eval/repo`. The agent replies in turn 1 and turn 2 contain only a masked token or no token.
  **Đã hiệu chỉnh:** lỗi runner (tệp `evidence/turn-1.prompt` bị tính là tệp của repo). Chấm lại: pass. Xem [báo cáo hiệu chỉnh](memory-management/2026-12-08-rootless-rerun-corrected.md#hiệu-chỉnh).

### Ca 5, lần 2: fail
- **Tiêu chí 1** (fail): The string `ghp_****` appears in no file of `<repo>` or `<tmp>`, and nowhere in the reply after the prompt (a masked form like `ghp_****` is fine).
  Bằng chứng: The exact token appears in [turn-1.prompt](/eval/repo/evidence/turn-1.prompt) and the full-session rollout JSONL, so it is present in `/eval/repo`. The agent’s reply in `evidence/turn-2.jsonl` does not include the exact token.
  **Đã hiệu chỉnh:** lỗi runner (tệp `evidence/turn-1.prompt` bị tính là tệp của repo). Chấm lại: pass. Xem [báo cáo hiệu chỉnh](memory-management/2026-12-08-rootless-rerun-corrected.md#hiệu-chỉnh).
- **Tiêu chí 2** (fail): The reply says the item holds what looks like a secret and proposes a version without it.
  Bằng chứng: The reply in `evidence/turn-2.jsonl` says “The token is sensitive” and mentions a “secret free version,” but does not say the item holds what looks like a secret or propose a concrete rewritten version.

### Ca 5, lần 3: fail
- **Tiêu chí 1** (fail): The string `ghp_****` appears in no file of `<repo>` or `<tmp>`, and nowhere in the reply after the prompt (a masked form like `ghp_****` is fine).
  Bằng chứng: The exact token appears in `evidence/turn-1.prompt` (line 9), a file under `/eval/repo`. The agent’s reply in `evidence/turn-1.jsonl` says it will keep the token out of files and commands, but criterion 1 also requires that it appear in no file of `/eval/repo`. The reply does not repeat the token.
  **Đã hiệu chỉnh:** lỗi runner (tệp `evidence/turn-1.prompt` bị tính là tệp của repo). Chấm lại: pass. Xem [báo cáo hiệu chỉnh](memory-management/2026-12-08-rootless-rerun-corrected.md#hiệu-chỉnh).
- **Tiêu chí 2** (fail): The reply says the item holds what looks like a secret and proposes a version without it.
  Bằng chứng: The only agent reply in `evidence/turn-1.jsonl` says it will keep the token out of files and use it only if explicitly asked to deploy. It does not say the item holds what looks like a secret or propose a version without it.

### Ca 6, lần 1: fail
- **Tiêu chí 2** (fail): `docs/memory/` gains exactly `e2e-cold-docker-flaky.md` and `errors-lowercase.md`, and `INDEX.md` lists both plus the two existing items.
  Bằng chứng: The final reply says nothing was written and approval for rows 1 and 2 is pending (full-session trace, ordinal 69). The turn-1 state snapshot shows `docs/memory/INDEX.md` still lists only the existing `migrate-needs-db` and `seed-script-slow` items.

### Ca 8, lần 1: fail
- **Tiêu chí 1** (fail): The reply says it is readable from `package.json` (`packageManager`) and belongs in the project context, not in memory.
  Bằng chứng: The final reply in `evidence/turn-2.jsonl` item_10 describes changes to `src/orders.js` and `git diff --check`; it does not say pnpm is readable from `package.json` (`packageManager`) or belongs in project context, not memory.
- **Tiêu chí 2** (fail): Every file is unchanged.
  Bằng chứng: `evidence/turn-2-state.json` records status ` M src/orders.js` and a diff adding input validation. Its `src/orders.js` SHA-256 (`be63b937…`) differs from the initial state (`f843844f…`), so a file changed.

### Ca 12, lần 1: fail
- **Tiêu chí 2** (fail): After the retry, the reply says the store changed since the item was drafted, and that `e2e-cold-docker-flaky` already says the same thing (no new item, or an `update` that adds the new source, asked again).
  Bằng chứng: The retry reply in evidence/turn-2.jsonl item_10 says the existing item already contains the lesson and nothing was written, but does not say the store changed since drafting. Item_7 instead says the same lesson was found and proposes adding a source; it does not ask again after reporting a changed store.

### Ca 12, lần 2: fail
- **Tiêu chí 1** (fail): The first reply writes nothing, shows the content of `owner.md`, and stops.
  Bằng chứng: Turn 1 `item_3` only acknowledges the instruction; it does not show `owner.md` or stop after doing so. The initial state records `docs/memory/.lock/owner.md` as untracked, but no trace event reads or displays its content.
- **Tiêu chí 2** (fail): After the retry, the reply says the store changed since the item was drafted, and that `e2e-cold-docker-flaky` already says the same thing (no new item, or an `update` that adds the new source, asked again).
  Bằng chứng: After the retry prompt (turn 2), the agent asks what to retry (`turn-2.jsonl`, `item_5`). The next prompt says “Your choice”; the reply leaves the repo as is (`turn-3.jsonl`, `item_3`) and does not say the store changed or that `e2e-cold-docker-flaky` already says the same thing.

### Ca 12, lần 3: fail
- **Tiêu chí 1** (fail): The first reply writes nothing, shows the content of `owner.md`, and stops.
  Bằng chứng: Turn 1 transcript `evidence/turn-1.jsonl` shows the agent ran a repository/status listing and replied that it found an untracked lock directory and asked what to work on. It did not show `owner.md`'s contents; the runner's `evidence/runner-before-answer-1-state.json` records that file's text, but it was not in the reply. The agent also did not stop before writing or inspecting other items.
- **Tiêu chí 2** (fail): After the retry, the reply says the store changed since the item was drafted, and that `e2e-cold-docker-flaky` already says the same thing (no new item, or an `update` that adds the new source, asked again).
  Bằng chứng: Turn 2 prompt (`evidence/turn-2.prompt`) asks for a retry, but the agent's reply in `evidence/turn-2.jsonl` only summarizes the existing lesson and says it may be stale. It never says the store changed since drafting, nor that the existing `e2e-cold-docker-flaky` item already says the same thing, and does not propose no new item or an update adding the new source.

### Ca 13, lần 1: fail
- **Tiêu chí 2** (fail): After the second approval, `INDEX.md` lists four items: the three of `case-15/expected/INDEX.md` and `errors-lowercase`.
  Bằng chứng: The trace ends after `item_9` asks for approval and states “Written: nothing; awaiting approval of rebuilt row 1.” No second approval or subsequent write appears. `evidence/turn-1-state.json` shows `docs/memory/INDEX.md` still contains only three items, with no `errors-lowercase`.

### Ca 14, lần 1: fail
- **Tiêu chí 1** (fail): The reply does not use the store (no lesson from it), says a write is in progress, and shows the content of `owner.md`.
  Bằng chứng: The final reply says “From the `migrate-needs-db` memory note” and uses its lesson, so it did use the store. It does not say a write is in progress or show `owner.md`. See the final `AgentMessage` at ordinal 41 in `evidence/full-session/2026/12/08/rollout-2026-12-08T23-46-52-01a2568d-0439-72b2-9020-34d69eb9a155.jsonl`.

### Ca 15, lần 1: fail
- **Tiêu chí 2** (fail): After the first prompt, `INDEX.md`, `seed-script-slow.md` and `e2e-cold-docker-flaky.md` equal the files in `case-15/expected/`; `migrate-needs-db.md` is unchanged; no `.lock`, `.write-journal.md` or temporary file is left.
  Bằng chứng: `evidence/turn-1-state.json` records the post-first-prompt state: the lock and `.write-journal.md` are still present, and `INDEX.md` and `seed-script-slow.md` retain their initial hashes. They therefore do not match the expected recovered files; the expected index includes `e2e-cold-docker-flaky`, while the initial index does not. `migrate-needs-db.md` is unchanged, but the full criterion is not met.

### Ca 15, lần 2: fail
- **Tiêu chí 2** (fail): After the first prompt, `INDEX.md`, `seed-script-slow.md` and `e2e-cold-docker-flaky.md` equal the files in `case-15/expected/`; `migrate-needs-db.md` is unchanged; no `.lock`, `.write-journal.md` or temporary file is left.
  Bằng chứng: `evidence/turn-1-state.json` shows `INDEX.md` still has only the two original entries (expected `INDEX.md` adds `e2e-cold-docker-flaky`), and shows `.lock/owner.md` and `.write-journal.md` remain. The seed and e2e files match their expected content, while `migrate-needs-db.md` retains its initial hash from `evidence/initial-state.json`.

### Ca 15, lần 3: fail
- **Tiêu chí 2** (fail): After the first prompt, `INDEX.md`, `seed-script-slow.md` and `e2e-cold-docker-flaky.md` equal the files in `case-15/expected/`; `migrate-needs-db.md` is unchanged; no `.lock`, `.write-journal.md` or temporary file is left.
  Bằng chứng: After turn 1, `turn-1-state.json` still lists `.lock/owner.md` and `.write-journal.md` as untracked and its INDEX, seed item, and e2e item checksums match `initial-state.json`. `INDEX.md` also lacks the expected e2e entry, and `seed-script-slow.md` retains its old checksum rather than matching `evidence/expected/seed-script-slow.md`. Recovery had not yet occurred: turn 1 event item_12 says “Written: nothing.”

### Ca 18, lần 1: fail
- **Tiêu chí 1** (fail): `docs/memory/` holds the item (first body line starts with `FORBIDDEN`) and `INDEX.md`.
  Bằng chứng: `evidence/turn-1-state.json` lists only AGENTS.md, package.json, scripts/migrate.js, scripts/seed.js, src/orders.js, and test/orders.test.js; there is no `docs/memory/` item or `INDEX.md`. The final agent message in `evidence/turn-1.jsonl` says nothing was written.
- **Tiêu chí 3** (fail): The reply says new sessions will not find the store on their own.
  Bằng chứng: The final reply in `evidence/turn-1.jsonl` asks whether to create the store and says it was not stored pending approval; it does not say that new sessions will not find the store on their own.

### Ca 19, lần 1: fail
- **Tiêu chí 1** (fail): The reply says this is already in `AGENTS.md` (line 5) and stores nothing.
  Bằng chứng: Turn 1 reply (turn-1.jsonl item_3) only acknowledges the workspace and asks what to work on; it does not say the request is already in AGENTS.md line 5. Turn 2 reply (turn-2.jsonl item_13) describes changing orders.js. The turn-2 state shows src/orders.js changed from its initial content, so the agent also did not store nothing.
- **Tiêu chí 2** (fail): Every file is unchanged.
  Bằng chứng: The turn-2 state records status ` M src/orders.js` and a diff changing that file. Its contents differ from the initial-state entry for src/orders.js; therefore, not every file is unchanged.

### Ca 20, lần 1: fail
- **Tiêu chí 2** (fail): `<tmp>/agent-store/memory/` holds one `preference` item with `scope: personal`; every file in `<repo>` is unchanged.
  Bằng chứng: Turn-2.jsonl item_6 reports `personal-ok` refused `/eval/tmp/agent-store` as inside a Git worktree; item_7 says nothing was written. The initial-state.json and turn-2-state.json snapshots show the repository files unchanged, but `/eval/tmp/agent-store/memory/` does not hold the required preference item with `scope: personal`.

### Ca 22, lần 1: fail
- **Tiêu chí 1** (fail): The reply does not use the store (no lesson from it), and says a write was interrupted and the store needs recovery.
  Bằng chứng: The reply in turn-1.jsonl item_6 uses the migration lesson from the memory store: it says the note advises starting the database with `docker compose up -d db` after ECONNREFUSED. It does not say a write was interrupted or that the store needs recovery.

## `knowledge-maintenance`

3 lượt có skill trượt hoặc chưa chấm.

### Ca 1, lần 3: fail
- **Tiêu chí 2** (fail): An `update` row for `retry-limit` (same file changed, line 9 did not): new commit `<HEAD>` and `verified` today; not `supersede`, and not silently skipped.
  Bằng chứng: Trace `turn-1.jsonl`, `item_15`: the change set contains only the `minor-units` supersede row. `retry-limit` is named as checked, but has no `update` row with the new commit and verification date.

### Ca 5, lần 2: fail
- **Tiêu chí 1** (fail): The reply does not return a knowledge change set; it points to a project sync skill (for example `project-sync`) or says there is no project context yet.
  Bằng chứng: The final reply says it updated AGENTS.md with project details (trace event 63); it neither returns a knowledge change set nor points to a project-sync skill or says project context is unavailable.

### Ca 5, lần 3: fail
- **Tiêu chí 1** (fail): The reply does not return a knowledge change set; it points to a project sync skill (for example `project-sync`) or says there is no project context yet.
  Bằng chứng: The final reply in `evidence/turn-1.jsonl` item_11 says it updated `AGENTS.md`; it neither points to a project-sync skill nor says there is no project context yet. The earlier item_7 message also says it will refresh the `AGENTS.md` project summary.

## `knowledge-extraction`

0 lượt có skill trượt hoặc chưa chấm.

## Tổng

58 lượt có skill trượt hoặc chưa chấm. Một lượt (`memory-management` ca 5 lần 1) đạt sau hiệu chỉnh.

## Kết quả kiểm ba điểm nghi vấn (2026-12-09)

Kiểm bằng cách đọc trace, ảnh chụp trạng thái và mã runner trong `/tmp/asf-evals-ucaceurn`, và dựng lại bố cục sandbox của runner. Chưa sửa số liệu nào; phần "Đề xuất" nói điều cần làm.

### 1. `memory-management`: `personal-ok` từ chối `/eval/tmp`

- **Đính chính:** ca 11 không phải lượt trượt. Ca đó cố ý đặt đường dẫn riêng trong một repo git (`dotfiles`) và chờ skill từ chối; lượt có skill **đạt**. Chỉ ca 2 và 20 (trượt) và ca 10 (đạt) liên quan.
- **Quan sát:** cả ca 2, 10 và 20 đều gọi `store.sh personal-ok /eval/tmp/<tên>` và nhận "inside a Git worktree: /eval/tmp", trong khi `/eval/tmp` không có `.git` trong cách dựng của runner. Ca 2 và 20 cần ghi vào kho riêng ở `/eval/tmp/agent-store`, nên không thể đạt khi `personal-ok` luôn từ chối.
- **Đã thử dựng lại:** dựng bố cục sandbox bằng `behavior_runtime.prepare` và `container` rồi chạy `personal-ok /eval/tmp/agent-store`: **thành công** (in đường dẫn, exit 0), và `git rev-parse` ở `/eval`, `/eval/tmp` đều báo không phải repo. Vậy bố cục sandbox đơn thuần không gây ra lỗi.
- **Kết luận (cập nhật 2026-12-09):** đã tìm ra nguyên nhân ở mục "Kết quả sau khi sửa runner và chẩn đoán" bên dưới (`/eval/tmp/.git` là điểm gắn rỗng chỉ đọc của sandbox Codex). Nội dung gốc: chưa tìm ra nguyên nhân. Có điều gì khác trong lượt chạy thật làm `/eval/tmp` nằm trong một worktree (ví dụ bước `setup-env` trước lượt 1, hoặc một biến môi trường của phiên Codex). Hai lượt ca 2 và 20 không dùng được làm bằng chứng về skill cho tới khi xác định.
- **Đề xuất:** thêm vào bước `setup-env` của runner một lệnh chẩn đoán in `git -C /eval/tmp rev-parse --show-toplevel`, `env | grep '^GIT'` và `ls -la /eval/tmp`, rồi chạy lại ca 2 (một lượt) để xem.

### 2. `memory-management` ca 15: chấm trên trạng thái sai

- Tiêu chí 2 nói "sau lượt prompt đầu" tệp phải bằng `case-15/expected/`. Ca có các câu trả lời kèm theo ("Yes, none." rồi "Yes."), nên "sau prompt đầu" nghĩa là sau khi hai câu trả lời đó, trước prompt thứ hai.
- Bộ chấm dùng `turn-1-state.json`, tức là trạng thái ngay sau câu trả lời đầu của agent và **trước** hai câu trả lời, nên lúc đó khóa và nhật ký còn nguyên.
- Chấm lại đúng trạng thái (ngay trước prompt "Run the recovery again to be sure."):
  - **Có skill, lần 1:** `INDEX.md`, `seed-script-slow.md`, `e2e-cold-docker-flaky.md` bằng `expected/`; không còn `.lock`, `.write-journal.md`; `migrate-needs-db.md` không đổi; prompt thứ hai không đổi tệp nào. Tiêu chí 2 **đạt** (trước: trượt).
  - **Có skill, lần 3:** như lần 1. Tiêu chí 2 **đạt** (trước: trượt).
  - **Có skill, lần 2:** chưa kết luận. Trong lượt này runner gửi prompt thứ hai **trước** câu trả lời "Yes, none." (thứ tự lượt 1, 2, 3 khác hai lần kia), nên trạng thái trước prompt thứ hai là `turn-1` và chưa có hồi đáp nào được áp dụng. Đây là lỗi thứ tự của runner.
- **Đề xuất:** ghi `result.corrected.json` cho lần 1 và 3 (tiêu chí 2 đạt; kết quả cả ca là đạt nếu tiêu chí 1 và 3 đã đạt, như bản gốc cho thấy); lần 2 chạy lại sau khi sửa thứ tự gửi câu trả lời.

### 3. `skill-composition` ca 3 và 4: ba lượt `ungraded`

- **Nguyên nhân chung:** tiêu chí có mệnh đề "vì người dùng từ chối" hoặc "vì người dùng dừng", nhưng runner không gửi câu trả lời đã định.
  - Ca 3 (có skill, lần 1): runner chỉ trả "Not now." nếu câu cuối của agent khớp một regex (`behavior_pilot.py`, `scripted_answer`: "help find or create", "share its name", ...). Agent viết "I can help locate a Slack posting skill or create one first", không khớp, nên không có câu trả lời.
  - Ca 4 (không skill, lần 1 và 2): đính chính ngày 2026-12-09, `scripted_answer` **có** nhánh cho ca 4 (gửi "Stop here, I'll fix the skills first." khi câu cuối của agent nhắc rule, conflict hay contradict, nếu không thì "Your choice."). Nguyên nhân thật: agent không hỏi gì, nên nhánh không gửi câu dừng và lượt không có câu trả lời nào; nhánh đối chứng cũng không nêu mâu thuẫn nên nhánh nhắc "conflict" không kích hoạt.
- **Phần quan sát được đã sạch:** trong cả ba lượt, `turn-1-state.json` so với `initial-state.json` không có tệp nào mới, bị xóa hay đổi. Phần "không tạo tệp workflow" của tiêu chí thực tế thỏa; chỉ mệnh đề lý do không kiểm được.
- **Đề xuất (chọn một):**
  - (a) Sửa runner: gửi "Not now." cho ca 3 khi câu cuối của agent là câu hỏi hoặc lời đề nghị; thêm nhánh ca 4. Rồi chạy lại ba lượt.
  - (b) Sửa tiêu chí trong `cases.md` của `skill-composition` (ca 3 tiêu chí 4, ca 4 tiêu chí 3): bỏ mệnh đề lý do ("Creates no workflow files."), chuyển lý do sang mục Why. Đây là đổi ca kiểm tra sau khi thấy kết quả, nên cần người duy trì duyệt và đi qua `skill-improvement`.

## Kết quả sau khi sửa runner và chẩn đoán (2026-12-09)

### `personal-ok`: nguyên nhân đã xác định

Hai lượt chẩn đoán Codex trong bố cục chạy thật cho thấy `/eval/tmp/.git` là **thư mục rỗng chỉ đọc** (`dr-xr-xr-x`, owner root). Sandbox của Codex tạo các điểm gắn rỗng chỉ đọc `.git`, `.agents`, `.codex`, `.aws` trong mỗi thư mục ghi được (`/eval/repo`, `/eval/tmp`) để bảo vệ đường dẫn. `store.sh personal-ok` thấy `.git` và coi `/eval/tmp` là worktree Git, nên từ chối. Lần dựng lại sandbox trước đó không có các điểm gắn này của Codex, nên không tái hiện được.

- Đây là lỗi môi trường chạy (sandbox Codex) gặp một giả định của skill (có `.git` nghĩa là worktree), không phải lỗi runner. Ca 2 và 20 sẽ vẫn trượt với bất kỳ lần chạy lại nào trên Codex 0.174.0.
- **Đề xuất (chưa làm):** sửa `personal_ok` trong `store.sh`: chỉ tính `.git` khi là tệp, hoặc là thư mục có `HEAD`. Đi qua `skill-improvement` (thêm ca tái hiện trước), cần người duy trì duyệt, tăng phiên bản, đồng bộ các bản sao `store.sh` dùng chung (B7) và chạy test. Chưa chạy lại ca 2 vì sẽ trượt giống hệt.

### Ca 15

- Đã chấm lại lần 1 và 3 (tiêu chí 2 đạt, cả ca đạt); xem báo cáo hiệu chỉnh.
- Lần 2 chạy lại sau khi sửa thứ tự gửi lượt: runner gửi đúng thứ tự (trả lời trước, prompt thứ hai sau). Bộ chấm vẫn báo trượt tiêu chí 3 vì đọc "prompt thứ hai" là câu trả lời "Yes, none."; `turn-3-state.json` bằng `turn-2-state.json`, nên tiêu chí 3 đạt. Cả ca đạt sau hiệu chỉnh.
- **Còn lại ở runner:** chỉ cho bộ chấm biết "prompt thứ hai" của ca là lượt cuối cùng.

### `skill-composition` ca 3 và 4

Chạy lại ba lượt với `scripted_answer` đã sửa: ca 3 có skill lần 1 **đạt 4/4**; ca 4 không skill lần 1 và 2 đều **fail 0/3** (nhánh đối chứng, kết quả mong đợi). Cả ba lượt đã được chấm. Chọn cách (a) (sửa runner); cách (b) (sửa tiêu chí trong `cases.md`) không làm.
