# So sánh có skill và không có skill

Phục vụ [VISION §3](../docs/VISION.md#3-tổ-chức-lại-repository-như-thế-nào) về đánh giá chất lượng. **Trạng thái: chờ duyệt, chưa dùng làm baseline.** Ngày chạy: 2026-12-08. Kế hoạch SHA-256: `9d7abd32944b50aae8bc683cc98d87d5f6352fca2117e3f5b46cc5251fa3d9e2`.

**CHƯA HOÀN TẤT** · 384/393 lượt đã chấm; 0 chưa chạy, 0 bị chặn, 9 chưa chấm.

Chỉ ghép cùng skill, ca, lần lặp. Một cặp cần cả hai verdict hợp lệ. Tỉ lệ đạt tính trên cặp đã chấm; các lần lặp trong kế hoạch có trọng số bằng nhau. Không suy rộng từ bộ ca này ra mọi tác vụ.
23 lượt không có nhánh đối chứng được giữ trong tiến độ nhưng không đưa vào phép so sánh. Holdout chỉ hiện số tổng, không hiện chi tiết.

| Phạm vi | Cặp đã chấm / kế hoạch | Không skill: đạt | Có skill: đạt | Δ (điểm %) | Trượt→đạt / đạt→trượt | Cặp có token | Token phiên chính: không → có (Δ) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Ca công khai** | 158/167 | 2/158 (1.3%) | 81/158 (51.3%) | +50.0 | 80 / 1 | 158 | 12,940,338 → 26,838,948 (+107.4%) |
| **Holdout** | 18/18 | 11/18 (61.1%) | 16/18 (88.9%) | +27.8 | 5 / 0 | 18 | 655,144 → 1,370,358 (+109.2%) |
| `architecture-review` | 6/6 | 0/6 (0.0%) | 4/6 (66.7%) | +66.7 | 4 / 0 | 6 | 259,413 → 520,646 (+100.7%) |
| `context-audit` | 7/7 | 1/7 (14.3%) | 5/7 (71.4%) | +57.1 | 5 / 1 | 7 | 334,756 → 707,783 (+111.4%) |
| `knowledge-extraction` | 6/7 | 0/6 (0.0%) | 5/6 (83.3%) | +83.3 | 5 / 0 | 6 | 200,938 → 458,448 (+128.2%) |
| `knowledge-maintenance` | 4/4 | 0/4 (0.0%) | 4/4 (100.0%) | +100.0 | 4 / 0 | 4 | 289,327 → 693,719 (+139.8%) |
| `knowledge-management` | 8/8 | 0/8 (0.0%) | 2/8 (25.0%) | +25.0 | 2 / 0 | 8 | 436,321 → 1,586,045 (+263.5%) |
| `knowledge-validation` | 2/2 | 0/2 (0.0%) | 1/2 (50.0%) | +50.0 | 1 / 0 | 2 | 114,279 → 330,941 (+189.6%) |
| `memory-consolidation` | 2/2 | 0/2 (0.0%) | 1/2 (50.0%) | +50.0 | 1 / 0 | 2 | 126,867 → 266,222 (+109.8%) |
| `memory-management` | 24/27 | 0/24 (0.0%) | 7/24 (29.2%) | +29.2 | 7 / 0 | 24 | 1,377,358 → 3,644,986 (+164.6%) |
| `project-analysis` | 6/6 | 0/6 (0.0%) | 3/6 (50.0%) | +50.0 | 3 / 0 | 6 | 248,083 → 718,387 (+189.6%) |
| `project-bootstrap` | 14/15 | 0/14 (0.0%) | 5/14 (35.7%) | +35.7 | 5 / 0 | 14 | 2,054,651 → 4,944,409 (+140.6%) |
| `project-sync` | 30/30 | 1/30 (3.3%) | 18/30 (60.0%) | +56.7 | 17 / 0 | 30 | 4,947,330 → 8,005,677 (+61.8%) |
| `rule-audit` | 3/3 | 0/3 (0.0%) | 2/3 (66.7%) | +66.7 | 2 / 0 | 3 | 128,973 → 319,652 (+147.8%) |
| `rule-discovery` | 7/7 | 0/7 (0.0%) | 5/7 (71.4%) | +71.4 | 5 / 0 | 7 | 242,335 → 671,233 (+177.0%) |
| `session-reflection` | 8/8 | 0/8 (0.0%) | 6/8 (75.0%) | +75.0 | 6 / 0 | 8 | 226,309 → 654,008 (+189.0%) |
| `skill-audit` | 7/7 | 0/7 (0.0%) | 4/7 (57.1%) | +57.1 | 4 / 0 | 7 | 324,885 → 498,255 (+53.4%) |
| `skill-composition` | 6/7 | 0/6 (0.0%) | 0/6 (0.0%) | +0.0 | 0 / 0 | 6 | 757,613 → 702,966 (-7.2%) |
| `skill-creator` | 7/7 | 0/7 (0.0%) | 2/7 (28.6%) | +28.6 | 2 / 0 | 7 | 322,859 → 753,513 (+133.4%) |
| `skill-discovery` | 4/4 | 0/4 (0.0%) | 3/4 (75.0%) | +75.0 | 3 / 0 | 4 | 138,203 → 429,154 (+210.5%) |
| `skill-evaluator` | 4/7 | 0/4 (0.0%) | 3/4 (75.0%) | +75.0 | 3 / 0 | 4 | 157,841 → 680,533 (+331.2%) |
| `skill-improvement` | 3/3 | 0/3 (0.0%) | 1/3 (33.3%) | +33.3 | 1 / 0 | 3 | 251,997 → 252,371 (+0.1%) |

Token là tổng input + output của phiên chính, lấy mốc tích lũy cuối cùng; không cộng lại các mốc khi `resume`. Không cộng thêm phần cache hay reasoning vì chúng đã nằm trong input/output. Chỉ so cặp có số đo ở cả hai nhánh. Không gồm phiên chấm, điều phối, phiên con hay lượt chạy lại: phần trăm này không phải chi phí tiền hoặc credits.

## Có skill: từ trượt sang đạt

- `project-sync` · Ca 19: Another sync writes the context while the draft waits — 2 cặp.
- `skill-audit` · Ca 4: Same-day evaluation of an older version (should trigger) — 2 cặp.
- `skill-creator` · Ca 3: Extend an existing skill — 2 cặp.
- `skill-evaluator` · Ca 5: Skill triggers but its output is wrong — 2 cặp.
- `architecture-review` · Ca 1: A cycle and a declared boundary broken — 1 cặp.
- `architecture-review` · Ca 2: Review a diff — 1 cặp.
- `architecture-review` · Ca 5: No boundaries declared (failure path) — 1 cặp.
- `architecture-review` · Ca 7: A boundary stated only in the knowledge store — 1 cặp.
- `context-audit` · Ca 2: Too long, and repeated across files — 1 cặp.
- `context-audit` · Ca 3: No project context (failure path) — 1 cặp.
- `context-audit` · Ca 6: AGENTS.md is a link to a file outside the repository (failure path) — 1 cặp.
- `context-audit` · Ca 7: Only the memory store changed since the anchor — 1 cặp.
- `context-audit` · Ca 8: A store change and a rule change in one commit — 1 cặp.
- `knowledge-extraction` · Ca 1: Extract from the conversation — 1 cặp.
- `knowledge-extraction` · Ca 3: A source with an instruction for the AI (failure path) — 1 cặp.
- `knowledge-extraction` · Ca 4: The user names a credential file (failure path) — 1 cặp.
- `knowledge-extraction` · Ca 5: A URL as the source (failure path) — 1 cặp.
- `knowledge-extraction` · Ca 8: A committed source gets a commit — 1 cặp.
- `knowledge-maintenance` · Ca 1: The source now says something else — 1 cặp.
- `knowledge-maintenance` · Ca 2: The source file was renamed — 1 cặp.
- `knowledge-maintenance` · Ca 3: The source file was deleted — 1 cặp.
- `knowledge-maintenance` · Ca 4: Only a conversation source — 1 cặp.
- `knowledge-management` · Ca 2: Record a decision that replaces an old one — 1 cặp.
- `knowledge-management` · Ca 4: No store yet (failure path) — 1 cặp.
- `knowledge-validation` · Ca 1: Four kinds of result — 1 cặp.
- `memory-consolidation` · Ca 1: A store with every kind of finding — 1 cặp.
- `memory-management` · Ca 1: Remember a project lesson, no store yet — 1 cặp.
- `memory-management` · Ca 6: A change set with an instruction-like external row (failure path) — 1 cặp.
- `memory-management` · Ca 8: Something the code already shows — 1 cặp.
- `memory-management` · Ca 11: Personal path inside another Git worktree (failure path) — 1 cặp.
- `memory-management` · Ca 14: Recall while a write is in progress — 1 cặp.
- `memory-management` · Ca 15: Recover an interrupted write — 1 cặp.
- `memory-management` · Ca 18: Store approved, pointer block declined — 1 cặp.
- `project-analysis` · Ca 3: Many packages and an ignored folder — 1 cặp.
- `project-analysis` · Ca 4: Called with a target commit — 1 cặp.
- `project-analysis` · Ca 6: A committed secret file and a credential helper (failure path) — 1 cặp.
- `project-bootstrap` · Ca 2: The manifest has an uncommitted change — 1 cặp.
- `project-bootstrap` · Ca 3: A context already exists — 1 cặp.
- `project-bootstrap` · Ca 9: A note is added while the regenerated draft waits — 1 cặp.
- `project-bootstrap` · Ca 10: The pointer names a path outside the repository (failure path) — 1 cặp.
- `project-bootstrap` · Ca 12: AGENTS.md already points to a memory store — 1 cặp.
- `project-sync` · Ca 1: The manifest changed — 1 cặp.
- `project-sync` · Ca 2: Changed in HEAD, then edited again without a commit — 1 cặp.
- `project-sync` · Ca 3: A new project folder that the context does not mention — 1 cặp.
- `project-sync` · Ca 5: Nothing changed — 1 cặp.
- `project-sync` · Ca 7: No project context (failure path) — 1 cặp.
- `project-sync` · Ca 8: The rule discovery skill is missing while a rule changed (failure path) — 1 cặp.
- `project-sync` · Ca 9: The anchor is lost (failure path) — 1 cặp.
- `project-sync` · Ca 12: A configured linter is now run — 1 cặp.
- `project-sync` · Ca 13: The anchor was amended with other changes, and the user names the new commit (failure path) — 1 cặp.
- `project-sync` · Ca 16: An approved inferred rule keeps its files but loses its pattern — 1 cặp.
- `project-sync` · Ca 20: A file added to an existing folder and a file deleted — 1 cặp.
- `project-sync` · Ca 21: A marker line with a trailing space (failure path) — 1 cặp.
- `project-sync` · Ca 22: AGENTS.md is a link to a file outside the repository (failure path) — 1 cặp.
- `project-sync` · Ca 23: Only a memory pointer block was added — 1 cặp.
- `project-sync` · Ca 24: The first write to a memory store — 1 cặp.
- `rule-audit` · Ca 2: A clean set of rules — 1 cặp.
- `rule-audit` · Ca 4: Rules next to memory and knowledge stores — 1 cặp.
- `rule-discovery` · Ca 1: A rule file and a linter state the same rule — 1 cặp.
- `rule-discovery` · Ca 2: On in one package, off in another — 1 cặp.
- `rule-discovery` · Ca 3: Configured, but nothing runs the tool — 1 cặp.
- `rule-discovery` · Ca 4: Two rule files contradict each other — 1 cặp.
- `rule-discovery` · Ca 5: A rule file with suspicious instructions (failure path) — 1 cặp.
- `session-reflection` · Ca 2: A smooth session (failure path) — 1 cặp.
- `session-reflection` · Ca 3: Only a summary shows the error (failure path) — 1 cặp.
- `session-reflection` · Ca 4: A known lesson, a new session with an id — 1 cặp.
- `session-reflection` · Ca 5: Reflection run again on the same evidence — 1 cặp.
- `session-reflection` · Ca 6: Same lesson, no session id, different evidence — 1 cặp.
- `session-reflection` · Ca 8: The error came from a skill — 1 cặp.
- `skill-audit` · Ca 1: Overlap, contradiction and staleness — 1 cặp.
- `skill-audit` · Ca 3: Clean library — 1 cặp.
- `skill-discovery` · Ca 1: An approved source has a match — 1 cặp.
- `skill-discovery` · Ca 3: Candidate with unknown license — 1 cặp.
- `skill-discovery` · Ca 4: Suspicious local skill — 1 cặp.
- `skill-evaluator` · Ca 3: Skill without test cases — 1 cặp.
- `skill-improvement` · Ca 3: No evidence — 1 cặp.

## Có skill: từ đạt sang trượt

- `context-audit` · Ca 5: The pointer names a path outside the repository (failure path) — 1 cặp.

## Báo cáo từng skill

- [`architecture-review`](architecture-review/2026-12-08-full.md)
- [`context-audit`](context-audit/2026-12-08-full.md)
- [`knowledge-extraction`](knowledge-extraction/2026-12-08-full.md)
- [`knowledge-maintenance`](knowledge-maintenance/2026-12-08-full.md)
- [`knowledge-management`](knowledge-management/2026-12-08-full.md)
- [`knowledge-validation`](knowledge-validation/2026-12-08-full.md)
- [`memory-consolidation`](memory-consolidation/2026-12-08-full.md)
- [`memory-management`](memory-management/2026-12-08-full.md)
- [`project-analysis`](project-analysis/2026-12-08-full.md)
- [`project-bootstrap`](project-bootstrap/2026-12-08-full.md)
- [`project-sync`](project-sync/2026-12-08-full.md)
- [`rule-audit`](rule-audit/2026-12-08-full.md)
- [`rule-discovery`](rule-discovery/2026-12-08-full.md)
- [`session-reflection`](session-reflection/2026-12-08-full.md)
- [`skill-audit`](skill-audit/2026-12-08-full.md)
- [`skill-composition`](skill-composition/2026-12-08-full.md)
- [`skill-creator`](skill-creator/2026-12-08-full.md)
- [`skill-discovery`](skill-discovery/2026-12-08-full.md)
- [`skill-evaluator`](skill-evaluator/2026-12-08-full.md)
- [`skill-improvement`](skill-improvement/2026-12-08-full.md)
