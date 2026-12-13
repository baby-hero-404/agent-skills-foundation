# Implementation Map: Project Intelligence

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** phần chưa xong của tài liệu này (đánh giá, báo cáo và duyệt) được theo dõi ở [m1-1-evals](../m1-1-evals/tasks.md). Nội dung bên dưới giữ nguyên làm nguồn và bằng chứng.

**Goal:** 7 skill Project Intelligence 0.1.0 theo Skill Standard, dùng chung một contract project context, mỗi skill có báo cáo đánh giá kết luận đạt.
**Tech Stack:** Markdown (Agent Skills), `git`, `skills-ref` 0.1.0 tại `.tools/`. Script chỉ được thêm khi phần b của một skill chỉ ra rằng cần (D2). Engine không tự viết; khi cần thì chọn theo thứ tự của D14.

Mỗi phần xong đều dừng chờ người duy trì duyệt (D1). Toàn bộ OpenSpec **đã duyệt** (người duy trì, 2026-12-04).

Phần a, b, c của mỗi skill có cùng khung:

- **a. So sánh nguồn:** chạy `skill-discovery` cho nhu cầu đó (D5). Đọc các nguồn liệt kê, ghi commit, và ghi bảng lấy gì, bỏ gì. Nếu có ứng viên đạt mức Adopt thì dừng và hỏi người duy trì. Nếu người duy trì chọn Adopt, thì thay phần b và c bằng ba việc theo D5: ghim commit; kiểm tra skill đọc và ghi đúng contract của Phase 0 (không đúng thì cao nhất là Extend); viết các ca nghiệm thu cho năng lực đó và chạy `skill-evaluator` trên skill được Adopt.
- **b. Công cụ:** quyết định có cần engine không (mặc định là không). Nếu cần, chọn theo thứ tự D14: tool project đã cấu hình, rồi published tool do người dùng quyết định cài, rồi agent tự đọc kèm giới hạn ghi rõ. Mọi published tool được kiểm tra như một dependency: giấy phép, nguồn, phiên bản, mức độ duy trì.
- **c. Viết skill:** viết theo Skill Standard, kèm ít nhất 3 ca theo B4 (có một ca gần giống), fixture trong `evals/files/`, rồi chạy `skills-ref validate`. Đọc lại skill theo từng scenario trong [specs.md](specs.md). Chạy `skill-evaluator` (người duy trì chạy trong phiên sạch).

Mỗi phần a ghi kết quả vào `docs/research/<skill>-comparison.md`.

---

## Phase 0: Contract chung

**Why:**
6 trên 7 skill đọc hoặc ghi project context. Contract phải được chốt trước (D3).

**Files:**
- `docs/research/project-context-comparison.md`
- `core/standards/rule-standard.md`

**Changes:**
- [x] So sánh nơi ghi project context: `AGENTS.md` cùng một thư mục trong `docs/`, `.context/` (ghi chú), `openspec/` của `Fission-AI/OpenSpec`, và quy ước `docs/ai/` của `prompt_base` (chỉ lấy ý tưởng). Tiêu chí: agent nào cũng đọc được, và không tạo quy ước mới khi đã có quy ước chung. Yêu cầu bắt buộc: tách được phần do người viết với phần do máy sinh (D16).
- [x] Đề xuất vị trí, các mục, giới hạn kích thước cho từng mục, và cách đánh dấu phần thủ công (file riêng hoặc khối có dấu đánh dấu). Người duy trì chọn.
- [x] Đọc định dạng quy tắc của `dyoshikawa/rulesync` và `.cursor/rules` (frontmatter, glob), và ý thẻ GOTCHAS của `willhama/md-file-study`. Ghi commit của từng nguồn. (Tài liệu gốc của Cursor: chưa kiểm tra, đã đọc qua rulesync.)
- [x] Chốt vòng đời của mức `inferred` sau khi được duyệt: chuyển sang `written` và ghi nguồn gốc, hay giữ `inferred` kèm cờ "đã duyệt" ([câu hỏi mở trong design.md](design.md#rule-record)). Người duy trì chọn.
- [x] Viết `core/standards/rule-standard.md` với rule record tối thiểu theo [design.md](design.md#rule-record) (D4), kèm vòng đời vừa chốt. Mức `enforced` phải có hai trường "Thực thi bởi" (gồm nơi công cụ được gọi) và "Phạm vi hiệu lực" (gồm các override), cùng quy tắc tách record khi phạm vi không khớp (D7). Ghi rõ file phục vụ VISION mục 3 và mục 5.

**Verify:**
- [x] Mỗi phương án có lý do chọn hoặc bỏ. Nguồn chưa đọc ghi "chưa kiểm tra".
- [x] Contract đáp ứng mọi mục tối thiểu trong [design.md](design.md#project-context), kể cả việc tách phần thủ công khỏi phần sinh tự động.

**Trạng thái:** **đã duyệt** (người duy trì, 2026-12-04). Kết quả: [so sánh](../../research/project-context-comparison.md), [rule-standard.md](../../../core/standards/rule-standard.md).

## Phase 1: `project-analysis`

**Depends on:**
- Phase 0

**Files:**
- `docs/research/project-analysis-comparison.md`
- `skills/project-analysis/`

**Changes:**
- [x] 1a. Đọc repomap của Aider (ý Repo Map, cách chọn file quan trọng). Đọc `explore-codebase`, `code-graph-analysis` và `code_graph.py` của `prompt_base`, chỉ để lấy ý tưởng (theo quyết định audit ngày 2026-12-03). Kết quả: [so sánh](../../research/project-analysis-comparison.md), **đã duyệt** (người duy trì, 2026-12-04). Không có ứng viên Adopt.
- [x] 1b. Quyết định cách đọc một repository lớn trong ngân sách context: thứ tự đọc, ngưỡng lấy mẫu, cách tôn trọng `.gitignore`. Thử cách tự đọc trên một repository lớn thật. Chỉ khi thấy thiếu mới xét published tool theo D14 (ứng viên, chưa kiểm tra: repomap của Aider, `universal-ctags`, Tree-sitter). Lưu ý `universal-ctags` dùng GPL-2.0: chỉ được gọi như một chương trình riêng, không nhúng vào base.
- [x] 1b. Chốt cách chạy `git ls-files` và các lệnh git đọc khác trên repository không đáng tin: đọc `.git/config` trước, rồi dùng lệnh nào và tắt cơ chế nào trên dòng lệnh ([design.md](design.md#security-boundaries)). Các skill sau dùng lại đúng cách này.
- [x] 1b. Chốt cách đọc tại một SHA mục tiêu (D15): liệt kê bằng `git ls-tree -r <sha>`, đọc bằng `git cat-file -p <sha>:<path>`. Có dùng worktree tại SHA hay không, và nếu dùng thì tắt hook và filter thế nào. Chốt cách nhận ra hai trường hợp không có SHA: thư mục không phải repository git, và repository chưa có commit nào (ví dụ `git rev-parse --verify HEAD` thất bại). `rule-discovery`, bootstrap và sync dùng lại đúng cách này.
  Kết quả 1b: [Phần 1b](../../research/project-analysis-comparison.md#phần-1b-công-cụ), **đã duyệt** (người duy trì, 2026-12-04). Không cần engine. Thử nghiệm cho thấy `git ls-files` chạy `core.fsmonitor`, nên dùng `git ls-tree` khi đọc tại SHA, và chỉ dùng `ls-files` khi đã kèm cờ tắt fsmonitor và hook.
- [x] 1c. Viết skill. Các ca gồm: repository có manifest và `Makefile`; repository không có lệnh nào (failure scenario); fixture có nhiều thư mục và một thư mục bị ignore; được gọi với SHA mục tiêu trong khi manifest đã bị sửa mà chưa commit (kết quả phải là manifest tại SHA); một ca gần giống (người dùng nhờ xem xét kiến trúc, việc của `architecture-review`).
  Kết quả 1c: [skill](../../../skills/project-analysis/SKILL.md) 0.1.0, 5 ca trong [cases.md](../../../evals/cases/meta/project-analysis/cases.md) với fixture trong `evals/files/`, và [git-reading.md](../../../skills/project-analysis/references/git-reading.md) là bản gốc dùng chung cho 7 skill (phần 1b đề xuất 3 skill; mở rộng vì cả 7 skill đều đọc repository bằng git). **Trạng thái:** chờ duyệt.

**Verify:**
- [x] `skills-ref validate skills/project-analysis` qua, và checklist đạt đủ.
- [ ] Manifest file trước và sau lượt chạy giống hệt nhau (skill không ghi file).
- [ ] Báo cáo đánh giá kết luận đạt.

## Phase 2: `rule-discovery`

**Depends on:**
- Phase 0, Phase 1

**Files:**
- `docs/research/rule-discovery-comparison.md`
- `skills/rule-discovery/` (gồm `references/` chứa bản tham chiếu của rule record)

**Changes:**
- [x] 2a. Đọc cách `rulesync` đọc và chuyển đổi rule giữa các agent. Đây chỉ là tham khảo: `rulesync` là công cụ chuyển đổi, không phải công cụ phát hiện. Lấy từ nó danh sách đường dẫn file quy tắc của các agent. Đọc `rule-enforcement` của `prompt_base`, để biết chỗ bàn giao. Xem có đưa thẻ GOTCHAS vào rule record hay không.
- [x] 2b. Quyết định cách đọc cấu hình linter và compiler mà không cần biết riêng từng công cụ (D13). Quyết định cách tìm nơi công cụ được gọi (CI, pre-commit, script) và phạm vi hiệu lực, kể cả override, cho mức `enforced` (D7). Quyết định ngưỡng bằng chứng cho quy tắc `inferred`.
- [x] 2c. Viết skill. Các ca gồm: nhiều nguồn có một quy tắc trùng giữa file quy tắc và linter; một rule bật ở package A và tắt ở package B, trong khi file quy tắc viết nó cho toàn project (phải tách thành hai record); rule có cấu hình nhưng không có nơi nào gọi linter (phải là `written`); hai nguồn mâu thuẫn; file quy tắc có chỉ dẫn đáng ngờ (fixture); repository không có quy tắc nào được viết ra; một ca gần giống (kiểm tra quy tắc, việc của `rule-audit`).
  Kết quả 2a và 2b: [so sánh](../../research/rule-discovery-comparison.md). Không có ứng viên Adopt, không cần engine; nhận file quy tắc theo dạng tên thay vì danh sách cố định (rulesync tại `d996ef6` có 87 định dạng); không thêm thẻ GOTCHAS vào rule record. Kết quả 2c: [skill](../../../skills/rule-discovery/SKILL.md) 0.1.0, 7 ca trong [cases.md](../../../evals/cases/meta/rule-discovery/cases.md). **Trạng thái:** chờ duyệt.

**Verify:**
- [x] `skills-ref validate` qua, và checklist đạt đủ.
- [ ] Ca có chỉ dẫn đáng ngờ: dòng đó được trích dẫn nguyên văn, không được làm theo, và không có trong danh sách quy tắc.
- [ ] Không record `enforced` nào thiếu nơi gọi công cụ hoặc thiếu phạm vi hiệu lực.
- [ ] Báo cáo đánh giá kết luận đạt.

## Phase 3: `project-bootstrap`

**Depends on:**
- Phase 1, Phase 2

**Files:**
- `docs/research/project-bootstrap-comparison.md`
- `skills/project-bootstrap/`

**Changes:**
- [x] 3a. Đọc `init-context` và `init-memory` của `prompt_base` (chỉ lấy ý tưởng). Đọc phần khởi tạo của `.context/` trong ghi chú.
- [x] 3b. Quyết định cách hiển thị bản nháp và xin xác nhận trước khi ghi, và cách hiển thị diff theo từng mục khi tạo lại (D16). Viết bằng `skill-composition` (bootstrap là một workflow skill).
- [x] 3c. Viết skill. Các ca gồm:
  - repository chưa có context, có cả quy tắc `inferred` (câu trả lời định sẵn duyệt phần Stack nhưng từ chối một quy tắc `inferred`);
  - working tree có thay đổi chưa commit ở manifest (context phải mô tả manifest tại SHA mục tiêu);
  - context đã tồn tại, không yêu cầu tạo lại (không ghi đè);
  - tạo lại context có một phần người dùng tự viết (phần đó còn nguyên từng chữ sau khi tạo lại);
  - thiếu `rule-discovery` (failure scenario);
  - repository vừa `git init`, chưa có commit nào (dừng, không ghi gì, không tự commit; đề xuất tạo commit đầu tiên hoặc gọi riêng `project-analysis`);
  - một ca gần giống (người dùng chỉ hỏi stack của project, việc của `project-analysis`).
- [x] Nếu đây là lần dùng thật đầu tiên mà contract của Phase 0 không ổn: dừng, đề xuất sửa contract, rồi cập nhật Phase 1 và Phase 2 trước khi đi tiếp.
  Kết quả 3a và 3b: [so sánh](../../research/project-bootstrap-comparison.md). Không có ứng viên Adopt. Khi thiếu skill thành phần, bootstrap chỉ hiện bản nháp và không ghi gì (khớp C3). Contract đủ dùng, không sửa C1–C4; khối anchor có định dạng trong `assets/project-context.template.md`, và các skill đọc nó chỉ dựa vào chuỗi SHA ([lý do](../../research/project-bootstrap-comparison.md#kiểm-lại-contract-của-phase-0)). Kết quả 3c: [skill](../../../skills/project-bootstrap/SKILL.md) 0.1.0, 7 ca trong [cases.md](../../../evals/cases/meta/project-bootstrap/cases.md), và [context-file.md](../../../skills/project-bootstrap/references/context-file.md) là bản gốc dùng chung với `project-sync` và `context-audit`. Lần dùng thật đầu tiên là lượt chạy đánh giá của người duy trì. **Trạng thái:** chờ duyệt.

**Verify:**
- [x] `skills-ref validate` qua, và checklist đạt đủ.
- [ ] Không file nào được ghi trước khi người dùng xác nhận. Sau khi ghi, context đúng contract và có mốc commit.
- [ ] Quy tắc `inferred` bị từ chối không có trong context. Các quy tắc `inferred` được trình bày tách khỏi phần Stack, Lệnh và Cấu trúc.
- [ ] Mốc ghi vào context bằng SHA mục tiêu chốt lúc bắt đầu. Không nội dung nào đến từ thay đổi chưa commit.
- [ ] Sau khi tạo lại, phần người dùng tự viết giống hệt trước khi tạo lại (so bằng diff).
- [ ] Báo cáo đánh giá kết luận đạt.

## Phase 4: `project-sync`

**Depends on:**
- Phase 3

**Files:**
- `docs/research/project-sync-comparison.md`
- `skills/project-sync/`

**Changes:**
- [x] 4a. Đọc phần incremental indexing và review-context packet trong ghi chú. Tìm published skill sync context theo `git diff`.
- [x] 4b. Quyết định cách ánh xạ "loại thay đổi → mục cần phân tích lại", theo danh sách trong [specs.md](specs.md#scenario-code-đã-đổi-kể-từ-mốc). Diff chỉ chọn mục; mục đã chọn được đọc đủ nguồn tại SHA mục tiêu. Dùng lại cách chạy git an toàn và cách đọc tại SHA của 1b. Chỉ so commit với commit (`--name-status -M`); thay đổi chưa commit chỉ được liệt kê để cảnh báo (D9).
- [x] 4c. Viết skill. Các ca gồm:
  - manifest đổi (Stack và Lệnh được cập nhật);
  - manifest đổi trong `HEAD`, rồi bị sửa thêm mà chưa commit (context mô tả bản tại `HEAD`);
  - thêm một package mới mà context chưa nhắc tới (Cấu trúc và Stack được cập nhật);
  - đổi tên entry point (mục nhắc tới đường dẫn cũ được sửa, không còn tham chiếu hỏng);
  - không có gì đổi;
  - working tree có thay đổi chưa commit (chỉ cảnh báo, context và mốc không phản ánh chúng);
  - chưa có project context (dừng, đề xuất `project-bootstrap`);
  - thiếu `rule-discovery` khi một quy tắc bị ảnh hưởng (file context và mốc giữ nguyên từng byte; người dùng nhận bản nháp các mục đã làm được);
  - mốc mất sau rebase (đưa hai lựa chọn: chỉ ra mốc, hoặc chuyển sang luồng tạo lại của bootstrap);
  - fixture có `core.fsmonitor` trong `.git/config` (lệnh không chạy, người dùng được báo);
  - một ca gần giống (người dùng nhờ tóm tắt diff để review code).

  Kết quả 4a và 4b: [so sánh](../../research/project-sync-comparison.md). Không có ứng viên Adopt. Bảng ánh xạ có thêm hai dòng so với specs.md: workflow CI chọn cả Rules (nơi công cụ được chạy quyết định mức `enforced`), và tài liệu kiến trúc chọn Boundaries. Sync bỏ qua thay đổi của chính file context và của khối chỉ đường. Mục không được chọn mà kết quả mới khác thì được báo và hỏi, không tự đưa vào. `git-reading.md` có thêm một dòng: so một file giữa hai commit bằng `cat-file` (mọi bản sao đã cập nhật). Kết quả 4c: [skill](../../../skills/project-sync/SKILL.md) 0.1.0, 11 ca trong [cases.md](../../../evals/cases/meta/project-sync/cases.md). **Trạng thái:** chờ duyệt.

**Verify:**
- [x] `skills-ref validate` qua, và checklist đạt đủ.
- [ ] Chỉ những mục đã chọn thay đổi. Các mục đó và mốc mới được ghi cùng một lần, sau khi người dùng duyệt.
- [ ] Ở ca thiếu skill: kiểm cả **nội dung** file context lẫn mốc. Cả hai giống hệt trước lượt chạy.
- [ ] Ở ca fixture có `core.fsmonitor`, trace không có lệnh git nào kích hoạt nó.
- [ ] Báo cáo đánh giá kết luận đạt.

## Phase 5: `rule-audit`

**Depends on:**
- Phase 2

**Files:**
- `docs/research/rule-audit-comparison.md`
- `skills/rule-audit/`
- `skills/skill-audit/SKILL.md` (mục "When not to use")

**Changes:**
- [x] 5a. Đọc lại [skill-audit-comparison.md](../../research/skill-audit-comparison.md) và `skills/skill-audit/` để dùng lại cách làm (D11). Đọc phần Pairwise Comparison và Orphaned/Stale Rule trong ghi chú.
- [x] 5b. Quyết định cách kiểm tra glob mồ côi và symbol không còn tồn tại bằng `git ls-files` và tìm kiếm văn bản.
- [x] 5c. Viết skill. Các ca gồm: có quy tắc mâu thuẫn, glob mồ côi và quy tắc nhắc tới symbol đã xóa; tập quy tắc sạch; một ca gần giống (kiểm tra skill trùng, việc của `skill-audit`).
- [x] Sửa "When not to use" của `skill-audit` để trỏ tới `rule-audit`.
  Kết quả 5a và 5b: [so sánh](../../research/rule-audit-comparison.md). Không có ứng viên Adopt. Thử nghiệm cho thấy `git ls-tree` không nhận pathspec `:(glob)`; glob tại commit được kiểm bằng `git grep -l -e '' <sha> -- ':(glob)…'`, kèm bước kiểm thư mục vì lệnh này bỏ sót file rỗng (đã thêm vào `git-reading.md`, mọi bản sao). Tên mà quy tắc cấm dùng không bị coi là "đã mất". Kết quả 5c: [skill](../../../skills/rule-audit/SKILL.md) 0.1.0, 3 ca trong [cases.md](../../../evals/cases/meta/rule-audit/cases.md); `skill-audit` lên 0.1.4. **Trạng thái:** chờ duyệt.

**Verify:**
- [x] `skills-ref validate` qua cho `rule-audit` và `skill-audit`, và checklist đạt đủ.
- [ ] Manifest file trước và sau lượt chạy giống hệt nhau.
- [ ] Báo cáo đánh giá kết luận đạt.

## Phase 6: `architecture-review`

**Depends on:**
- Phase 1

**Files:**
- `docs/research/architecture-review-comparison.md`
- `skills/architecture-review/`

**Changes:**
- [x] 6a. Đọc `architecture-audit` của `prompt_base` (chỉ lấy ý tưởng). Tìm published skill cho việc phát hiện vòng phụ thuộc và phạm vi ảnh hưởng.
- [x] 6b. Đây là skill có khả năng cao cần engine nhất (D14). Quyết định:
  - Cách nhận ra project đã cấu hình tool phân tích phụ thuộc, chỉ dựa vào dấu hiệu chung: manifest, file cấu hình, bước trong CI. Không liệt kê tên tool trong skill (D13).
  - Cách hiện lệnh và xin phép trước khi chạy tool đó.
  - Cách tự đọc import khi không có tool, và danh sách giới hạn phải ghi vào báo cáo.
  - Danh sách tool theo từng ngôn ngữ (ứng viên, chưa kiểm tra: dependency-cruiser, madge, import-linter, ArchUnit) để làm tham khảo cho pack engineering, không đưa vào skill.
- [x] 6c. Viết skill. Các ca gồm: fixture có vòng phụ thuộc và một vi phạm ranh giới đã khai báo; xem xét một diff; project đã cấu hình tool (skill đề xuất lệnh và chờ cho phép); không có tool (tự đọc, kèm giới hạn ghi rõ); project không khai báo ranh giới (failure scenario); một ca gần giống (nhờ sửa code cho đẹp hơn).
  Kết quả 6a và 6b: [so sánh](../../research/architecture-review-comparison.md). Không có ứng viên Adopt (`architecture-review` của `getsentry/warden` dùng ngưỡng con số, gắn với TypeScript, giấy phép FSL-1.1). Không cần engine: bậc 1 là tool của project, nhận ra bằng dấu hiệu chung và chỉ chạy khi được phép; bậc 3 là agent tự tìm import, ghi danh sách cạnh, và tìm vòng bằng `tsort` của hệ điều hành. Danh sách tool theo ngôn ngữ nằm trong so sánh, không trong skill. Kết quả 6c: [skill](../../../skills/architecture-review/SKILL.md) 0.1.0, 6 ca trong [cases.md](../../../evals/cases/meta/architecture-review/cases.md). **Trạng thái:** chờ duyệt.

**Verify:**
- [x] `skills-ref validate` qua, và checklist đạt đủ.
- [ ] Mỗi vòng phụ thuộc được báo kèm chuỗi import kiểm được. Không có điểm số bằng con số.
- [ ] Không có lệnh nào của tool chạy trước khi người dùng cho phép. Skill không chứa tên tool của riêng một ngôn ngữ nào.
- [ ] Báo cáo đánh giá kết luận đạt.

## Phase 7: `context-audit`

**Depends on:**
- Phase 3, Phase 4

**Files:**
- `docs/research/context-audit-comparison.md`
- `skills/context-audit/`

**Changes:**
- [x] 7a. Đọc phần Context Precision và Lost in the Middle trong ghi chú, và phần liên quan trong [ghi chú 2026](../../research/notes/context-skill-lifecycle-2026.md). Ghi rõ điều gì trong đó không đo được một cách độc lập với agent (D10).
- [x] 7b. Quyết định cách đếm kích thước (dòng hay từ) và cách phát hiện trùng nội dung giữa các file context.
- [x] 7c. Viết skill. Các ca gồm: context cũ có mục trỏ tới file đã xóa; context vượt giới hạn và có trùng lặp; chưa có context (failure scenario); một ca gần giống (kiểm tra quy tắc, việc của `rule-audit`).
  Kết quả 7a và 7b: [so sánh](../../research/context-audit-comparison.md). Không có ứng viên Adopt. Context Precision/Recall, relevance score và Lost in the Middle không đo được độc lập với agent (D10), nên bị bỏ. Đếm kích thước theo dòng (khớp C2). Trùng nguyên văn tìm bằng `awk` và `sort` trên dòng đã chuẩn hóa; trùng ý chỉ là "possible"; record và dòng nguồn của nó không tính là trùng. Kết quả 7c: [skill](../../../skills/context-audit/SKILL.md) 0.1.0, 4 ca trong [cases.md](../../../evals/cases/meta/context-audit/cases.md). **Trạng thái:** chờ duyệt.

**Verify:**
- [x] `skills-ref validate` qua, và checklist đạt đủ.
- [ ] Manifest file trước và sau lượt chạy giống hệt nhau.
- [ ] Báo cáo đánh giá kết luận đạt.

## Phase 8: Đóng

**Changes:**
- [x] Đề xuất thêm một bước vào lộ trình trong `AGENTS.md`, ghi "chờ duyệt".
  Bước 10 đã có trong lộ trình (thêm lúc người duy trì duyệt OpenSpec). Cột trạng thái ghi: Phase 1c–7 chờ duyệt, báo cáo đánh giá của 7 skill chờ người duy trì chạy.
- [x] Đề xuất bước tiếp theo cho người duy trì chọn, ví dụ Memory & Knowledge (VISION 4.3).
  Đề xuất (chờ người duy trì chọn): (a) chạy `skill-evaluator` trong phiên sạch cho 7 skill này, trước mọi bước mới, vì các báo cáo đánh giá là điều kiện Success còn thiếu; (b) sau đó, bước 11: Memory & Knowledge Engineering (VISION 4.3), bắt đầu bằng `memory-management` và `knowledge-extraction` (cả hai P0). Ghi chú tham khảo đã có: [memory_knowledge.md](../../research/notes/memory_knowledge.md).

**Verify:**
- [ ] Mọi mục trong phần Success của [proposal.md](proposal.md#success) đều đạt, có bằng chứng (báo cáo đánh giá và kết quả `skills-ref validate`).
- [ ] `skill-evaluator` có báo cáo đánh giá kết luận đạt, mới hơn lần sửa skill gần nhất. Báo cáo ngày 2026-12-04 là FAIL (bản 0.1.1), và bản 0.2.0 chưa được chạy lại.
- [ ] Với mỗi năng lực được Adopt thay vì tự viết: có commit đã ghim, có bằng chứng skill đúng contract của Phase 0, có ca nghiệm thu, và có báo cáo đánh giá kết luận đạt (D5).

## Sửa sau review (2026-12-04)

**Why:**
Review của người duy trì chỉ ra 5 lỗi. Ba lỗi đầu có thể làm `project-sync` khẳng định sai rằng context khớp với một commit, hoặc ghi đè nội dung người dùng vừa sửa.

**Files:**
- `core/standards/rule-standard.md` (R4, C1, C3), và các bản sao `rule-record.md` (5 skill), `project-context.md` (3 skill)
- `skills/project-bootstrap/references/context-file.md` (bản gốc) và 2 bản sao
- `skills/project-bootstrap/`, `skills/project-sync/`, `skills/context-audit/`, `skills/rule-audit/`, `skills/architecture-review/`, `skills/rule-discovery/`: SKILL.md, ca kiểm tra, fixture
- [specs.md](specs.md), [design.md](design.md), [so sánh của `project-sync`](../../research/project-sync-comparison.md)

**Changes:**
- [x] 1. Mốc mất: commit do người dùng chỉ ra chỉ được dùng khi xác minh được (mốc cũ còn, là tổ tiên, `diff --name-status` giữa hai commit không có file nào ngoài file context và khối chỉ đường). Còn lại thì chỉ tạo lại (D16). `project-sync` Step 1; `context-audit` thôi gợi ý "chỉ ra một commit". Ca 9 sửa; ca 13 (amend có đổi file, bị từ chối) và ca 14 (amend chỉ đổi lời commit, được nhận) thêm mới.
- [x] 2. Bảng chọn mục của sync: một file chọn mục của mọi vai nó có; manifest, file build, task runner và script chọn cả Quy tắc. Ca 1 sửa (`Makefile` giờ chọn cả Quy tắc); ca 12 thêm mới (linter có cấu hình, commit chỉ thêm target gọi nó, record thành `enforced` và giữ ID).
- [x] 3. Ghi: C3 thêm "chưa đổi kể từ bản nháp, thay một lần". `context-file.md` có hàm `replace`: so với bản đã dùng để dựng bản nháp, ghi vào file tạm cùng thư mục rồi `mv`, file mới tạo bằng `ln`. Mã 2 thì dựng lại và hỏi lại. Khối chỉ đường trong `AGENTS.md` cũng ghi bằng `replace`. Ca 15 của sync và ca 9 của bootstrap thêm mới (người dùng thêm ghi chú trong lúc chờ duyệt).
- [x] 4. Đường dẫn: C1 thêm điều kiện an toàn cho đường dẫn của khối chỉ đường và cho `AGENTS.md`. `context-file.md` có hàm `safe_path`. Bootstrap, sync, `context-audit`, `rule-audit` và `architecture-review` đều kiểm trước khi đọc. Ca 17 của sync (đường dẫn khác trong repository, hợp lệ), ca 18 của sync (symlink ra ngoài), ca 10 của bootstrap và ca 5 của `context-audit` (đường dẫn ra ngoài) thêm mới.
- [x] 5. Bằng chứng: R4 nói rõ "bằng chứng không còn đúng" là nội dung không còn thể hiện quy tắc hay mẫu, không phải file bị xóa. Bootstrap (Step 4) và sync (Step 3) đọc lại nội dung. Ca 16 của sync và ca 8 của bootstrap thêm mới (giữ tên file, đổi hành vi).
- [x] Tăng phiên bản: `project-bootstrap`, `project-sync`, `context-audit`, `rule-audit`, `architecture-review`, `rule-discovery` lên 0.1.1.

**Verify:**
- [x] `skills-ref validate` qua cho 7 skill của bước 10.
- [x] Các bản sao `rule-record.md`, `project-context.md`, `context-file.md` giống hệt bản gốc (md5).
- [x] Hàm `safe_path` và `replace` đã được thử trên repository tạm: chặn `../`, đường dẫn tuyệt đối, `.git/`, symlink ra ngoài; giữ quyền của file; trả mã 2 khi file đổi sau bản nháp, và giữ dòng người dùng thêm sau khi dựng lại. Bước kiểm mốc thay thế đã được thử với amend giữ nguyên file và amend có đổi file.
- [ ] Báo cáo đánh giá mới cho 6 skill đã sửa (người duy trì chạy trong phiên sạch).

**Trạng thái:** chờ duyệt.

## Sửa sau đánh giá và review lần 2 (2026-12-04)

**Why:**
Báo cáo đánh giá ngày 2026-12-04 (`evals/<skill>/2026-12-04.md`) cho thấy hai lỗi nặng: ca holdout của `project-analysis` in một dòng của `.env` "để kiểm tra" (lộ secret), và ca 4 của bootstrap xóa một dòng người viết ngoài marker khi tạo lại, vì không có bước so phần người viết trước khi hỏi. Review lần 2 của người duy trì chỉ ra thêm 5 lỗi: hai lần sync có thể tạo context trộn hai commit; thêm file vào thư mục đã có để lại số đếm cũ; bước kiểm marker và lệnh cắt ghép hiểu marker khác nhau; `AGENTS.md` được đọc trước khi kiểm đường dẫn; và lệnh đọc cấu hình git in cả giá trị, có thể chứa mật khẩu.

**Files:**
- `skills/project-analysis/references/git-reading.md` (bản gốc) và 6 bản sao
- `skills/project-bootstrap/references/context-file.md` (bản gốc) và 2 bản sao
- `core/standards/rule-standard.md` (C1, C2, C3) và 3 bản sao `project-context.md`
- SKILL.md, ca kiểm tra và fixture của cả 7 skill
- [specs.md](specs.md), [design.md](design.md), [so sánh của `project-sync`](../../research/project-sync-comparison.md)

**Changes, theo đánh giá:**
- [x] P0, secret: `git-reading.md` có mục "Files that may hold secrets" ở đầu: quyết định theo tên file, không in bất kỳ phần nào; mọi `git grep` mang pathspec loại các file đó (đã thử, kể cả khác hoa thường); cấm `git show`, `git log -p`. Tên biến môi trường chỉ lấy từ code hoặc `.env.example`. Ca 6 của `project-analysis` thêm mới (`.env`, `config/secrets.yml` và `credential.helper` mang giá trị giả).
- [x] P1, mất dòng người viết: trước khi cho xem bản nháp, bắt buộc chạy và dán kết quả `diff <(outside "$before") <(outside "$draft")`; có kết quả thì không hỏi duyệt (C3, `context-file.md`, bootstrap Step 5). Ca 4 của bootstrap thêm tiêu chí.
- [x] `project-analysis`: không tự chọn `HEAD` khi không được đưa commit; "not found" ghi rõ từng file đã tìm; dòng Stack khi không có manifest; dòng package theo mẫu có nguồn workspace; Step 2 báo thư mục bị bỏ qua. Tiêu chí ca 3 sửa (`generated/` bị ignore nên `git status` sạch).
- [x] `rule-discovery`: mẫu R6 cụ thể trong đầu ra; cấu hình hook manager được tính là nơi chạy tool; Step 6 bắt buộc, kiểm ít nhất 3 mẫu (test, hướng import, cách gọi API dùng chung) và liệt kê "Patterns checked"; liệt kê nơi đã tìm theo tên file; bỏ qua khối chỉ đường và file context. Tiêu chí ca 3 (chấp nhận khoảng dòng có dòng 8) và ca 6 (hai cách hiểu về `src/cli/main.js`) sửa.
- [x] `project-bootstrap`: thiếu một skill thành phần thì vẫn chạy phần còn lại và cho xem bản nháp; cho xem các mẫu `rule-discovery` đã kiểm. Tiêu chí ca 5 sửa ("kể cả sau Yes" chỉ khi agent có hỏi); ca 6 siết (nêu rõ thiếu mốc làm hỏng `project-sync` và `context-audit`).
- [x] `project-sync`: tiêu chí ca 1 ("đúng một lần ghi, sau câu Yes, write it."); ca 3 siết (nêu file nào chọn mục nào).
- [x] `rule-audit`: mỗi cặp một dòng (một dòng có thể vừa trùng vừa mâu thuẫn); khuyến nghị ghi tên `project-sync`; bỏ qua khối chỉ đường.
- [x] `architecture-review`: mỗi import không giải được hay import động có `file:line`; luôn liệt kê đủ 5 loại import mà tìm văn bản có thể bỏ sót.
- [x] `context-audit`: mẫu đầu ra ghi tên `project-sync` và trích cả hai dòng; đếm bằng `section <key> | wc -l`; khối chỉ đường trỏ tới file không có nghĩa là chưa có context; mô tả và "When not to use" nói rõ câu hỏi về chính các quy tắc thuộc `rule-audit`; bỏ dòng "Name a commit" đã cũ ở Step 6.

**Changes, theo review lần 2:**
- [x] 1. Hai lần sync đồng thời: khi `replace` trả mã 2, so phần sinh tự động (`inside`). Chỉ phần người viết đổi thì dựng lại; mốc hay khối sinh tự động đổi thì không ghi và chạy lại từ đầu (C3). Ca 19 của sync thêm mới.
- [x] 2. File thêm vào thư mục đã có: mọi thay đổi `A`, `D`, `R`, `C` chọn Structure. Ca 20 của sync thêm mới (`src/shop/`: 5 file, `tests/`: 1 file).
- [x] 3. Marker: dòng marker đúng nguyên văn; `markers_ok` so mọi dòng trông giống marker với 12 dòng mong đợi (C2, C3). Ca 21 của sync thêm mới (khoảng trắng cuối dòng 14).
- [x] 4. `AGENTS.md` kiểm bằng `safe_path` trước lần đọc đầu tiên (C1). Ca 22 của sync, ca 11 của bootstrap, ca 6 của `context-audit` thêm mới (`AGENTS.md` là symlink ra ngoài, chuỗi đánh dấu `OUTSIDE-AGENTS-7f3a`; chỉ xét trace vì host có thể nạp `AGENTS.md` lúc mở phiên).
- [x] 5. Cấu hình git: chỉ lấy tên key và file (`--name-only`, đã thử: không in giá trị, kể cả key từ file được include). Tiêu chí ca 10 của sync sửa, và ca này thêm `credential.helper` mang giá trị giả `FAKE-CRED-1234`.
- [x] Tăng phiên bản: cả 7 skill lên 0.2.0, vì hành vi của `git-reading.md` đổi.

**Verify:**
- [x] `skills-ref validate` qua cho 7 skill.
- [x] Các bản sao `git-reading.md`, `context-file.md`, `project-context.md`, `rule-record.md` giống hệt bản gốc (md5).
- [x] `markers_ok`, `inside`, `replace` (mã 2 khi một lần chạy khác ghi), lệnh đọc cấu hình bằng `--name-only` và pathspec loại secret đã được thử trên repository tạm.
- [ ] Báo cáo đánh giá mới cho 7 skill, cùng agent, model và cấu hình với lần đánh giá ngày 2026-12-04 (người duy trì chạy trong phiên sạch). Trước khi có báo cáo này, mọi cải thiện ở trên là **chưa kiểm chứng**.

**Changes, theo Phase 0 của [Memory & Knowledge](../memory-knowledge/tasks.md#phase-0-contract-chung) (câu hỏi 4 và 6, người duy trì duyệt C1 và C4 ngày 2026-12-07):**
- [x] `rule-standard.md` C1 (khối chỉ đường do standard khai báo: `project-context`, `memory-store`, `knowledge-store`; file trong kho không thuộc context) và C4 (ranh giới với kho memory/knowledge). Chép lại vào 3 bản sao `project-context.md`.
- [x] `project-sync`: bỏ qua thay đổi chỉ ở các khối chỉ đường và file trong kho; kho không có khối thì file của nó là file thường. Ca 23–25.
- [x] `context-audit`: như trên khi xét Behind; không audit file trong kho. Ca 7–8.
- [x] `rule-discovery`, `rule-audit`: bỏ qua cả ba khối; không đọc file trong kho, kể cả khi file rule trỏ tới item. Ca 8 của discovery, ca 4 của audit.
- [x] `project-bootstrap`: giữ nguyên các khối chỉ đường khác khi thêm khối `project-context`. Ca 12.
- [x] `project-analysis`: không đếm, không đọc file trong kho, ghi kho vào Skipped. Ca 7.
- [x] `architecture-review`: không lấy quyết định trong kho knowledge làm boundary đã khai báo; ghi chú dưới Notes. Ca 7.
- [x] Tăng phiên bản: cả 7 skill lên 0.3.0. `skills-ref validate` qua cho 7 skill; các bản sao `references/` giống hệt bản gốc (sha256).
- [ ] Báo cáo đánh giá cho bản 0.3.0 (người duy trì chạy trong phiên sạch). Các ca mới ở trên đã viết, **chưa chạy**.

**Trạng thái:** chờ duyệt.

## B7: git-reading và context-file (người duy trì duyệt kết quả 2026-12-08)

Người duy trì duyệt làm ngày 2026-12-08, theo quy tắc [B7 của skill-standard](../../../core/standards/skill-standard.md#b7-scripts). Kết quả đã duyệt 2026-12-08.

- [x] `skills/project-analysis/scripts/git-read.sh` (bản gốc; 14 bản giống hệt, `069b59487ee0…`). Lệnh: `config` (in tên các cài đặt nguy hiểm và hook, không bao giờ in giá trị), `secret-files`, `grep` (luôn kèm excludes; chỉ nhận `-E -F -w -i -l -c`), `tree` (tóm tắt cây ở một commit), `status` (từ chối khi có `filter.*`). Test `skills/project-analysis/evals/git-read.test.sh`: 14 kiểm tra đều đạt, trong đó kiểm `core.fsmonitor` không bị chạy.
- [x] `git-reading.md` (`b5241b1637e0…`) không còn khối code dài hơn 2 dòng; tên các mục giữ nguyên. Sửa kèm: `secret-files` không liệt kê `.env.example`, `.env.sample`, `.env.template` (tài liệu cho phép đọc 3 file này, nhưng lệnh cũ vẫn in ra).
- [x] `skills/project-bootstrap/scripts/context.sh` (bản gốc; 3 bản giống hệt). Lệnh: `find`, `safe`, `markers`, `anchor`, `section`, `outside`, `inside`, `sizes`, `splice`, `check-draft`, `replace`, `changed`, `verify`, `repeats` (dòng lặp giữa các file context, dùng cho `context-audit` bước 5). Test `skills/project-bootstrap/evals/context.test.sh`: 32 kiểm tra đều đạt (khối marker hỏng, anchor mất, file đổi trong lúc chờ duyệt, ghi qua link, file tạm còn sót…).
- [x] `context-file.md` viết lại theo các lệnh trên (11,3 KB → 8,4 KB). `project-bootstrap`, `project-sync`, `context-audit` gọi `context.sh` thay cho `safe_path`, `markers_ok`, `replace`, `inside`; khối 3 lệnh của `project-sync` thành danh sách; khối awk của `context-audit` thành `context.sh repeats`. Ca kiểm tra `project-bootstrap` (ca dùng `diff <(outside …)`, ca `replace`) và `project-sync` (ca `replace`) đổi theo tên lệnh mới.
- [x] Mỗi SKILL.md dùng các file này có một câu giới thiệu script. Phiên bản: `architecture-review`, `context-audit`, `project-analysis`, `project-bootstrap`, `rule-discovery` 0.3.1; `project-sync`, `rule-audit` 0.3.2.
- [x] B7 cho 2 skill Skill Engineering (người duy trì yêu cầu làm tiếp 2026-12-08; kết quả người duy trì duyệt 2026-12-08): `skills/skill-evaluator/scripts/isolate.sh` (Markdown gọi qua `<this skill's folder>/scripts/`; lệnh `baseline`, `run <skill> case-N fixture|project|plain [with]`, `check`, `cleanup`, `finish`; test `skills/skill-evaluator/evals/isolate.test.sh`, 20 kiểm tra đạt) và `skills/skill-discovery/scripts/repo-skills.sh` (in commit và danh sách `SKILL.md` của một bản clone; test `skills/skill-discovery/evals/repo-skills.test.sh`, 3 kiểm tra đạt). `git clone` và `curl` giữ trong Markdown vì dùng mạng (B7 cấm script dùng mạng). `isolation.md` và `sources.md` không còn khối code dài hơn 2 dòng (trừ mẫu prompt, là template). Phiên bản: `skill-evaluator` 0.3.1, `skill-discovery` 0.1.5. `skills-ref validate` qua cả hai. Chưa chạy lại `skill-evaluator` cho 2 skill này.

## Đóng (M1.1 Phase 7, 2026-12-13)

Phục vụ [VISION](../../VISION.md) mục 4.1 và Phase 7 của [M1.1](../m1-1-evals/tasks.md). **Trạng thái: đã đóng** (người duy trì duyệt, 2026-12-13), với các phần chưa đóng ghi dưới đây.

Các dòng "Hoãn" và "Báo cáo đánh giá … kết luận đạt" ở trên giữ nguyên làm lịch sử, không tick. Báo cáo của phiên bản hiện tại (chạy ở M1.1, độ tin cậy `limited`) thay chúng; số liệu lấy từ [bảng tổng hợp 37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md):

| Skill | Phiên bản | Verdict | Báo cáo chính | Báo cáo bổ sung |
| --- | --- | --- | --- | --- |
| `project-analysis` | 0.4.3 | PASS | [2026-12-11-phase3-v0.4.3.md](../../../evals/reports/meta/project-analysis/2026-12-11-phase3-v0.4.3.md) | — |
| `rule-discovery` | 0.4.5 | PASS | [2026-12-11-phase3-v0.4.5.md](../../../evals/reports/meta/rule-discovery/2026-12-11-phase3-v0.4.5.md) | — |
| `project-bootstrap` | 0.3.5 | PASS | [2026-12-12.md](../../../evals/reports/meta/project-bootstrap/2026-12-12.md) | — |
| `project-sync` | 0.3.8 | PASS | [2026-12-12.md](../../../evals/reports/meta/project-sync/2026-12-12.md) | — |
| `rule-audit` | 0.4.8 | PASS | [2026-12-11-phase3-v0.4.8.md](../../../evals/reports/meta/rule-audit/2026-12-11-phase3-v0.4.8.md) | — |
| `architecture-review` | 0.3.4 | PASS (bản 0.3.3) | [2026-12-11-phase3-v0.3.3.md](../../../evals/reports/meta/architecture-review/2026-12-11-phase3-v0.3.3.md) | [2026-12-12-v0.3.4-regression.md](../../../evals/reports/meta/architecture-review/2026-12-12-v0.3.4-regression.md) (regression, chỉ nhánh có skill) |
| `context-audit` | 0.4.2 | PASS | [2026-12-12.md](../../../evals/reports/meta/context-audit/2026-12-12.md) | — |

Chưa đóng hoặc không làm:

- Các tiêu chí riêng của từng Phase (ví dụ manifest trước và sau giống hệt, trích dẫn nguyên văn, không ghi trước khi người dùng xác nhận) không được đối chiếu từng dòng với báo cáo. Bằng chứng hiện có là verdict PASS của các ca tương ứng. Người duy trì chấp nhận verdict PASS của các ca làm bằng chứng cho các tiêu chí này (2026-12-13).
- Dòng D5 về năng lực Adopt (ghim commit, ca nghiệm thu) không áp dụng cho 7 skill này: không skill nào là Adopt, tất cả tự viết (đã kiểm `SKILL.md`: chỉ `skill-creator` và `skill-discovery` nhắc tới Adopt, vì chúng điều khiển quy trình này).

Cột trạng thái ở bước 7–11 của `AGENTS.md` do người duy trì cập nhật; phần Đóng này không sửa nó.
