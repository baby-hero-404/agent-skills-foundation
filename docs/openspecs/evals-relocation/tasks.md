# Tasks: tách ca đánh giá, kiểm thử và báo cáo ra khỏi thư mục skill

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** phần chưa xong của tài liệu này (đánh giá, báo cáo và duyệt) được theo dõi ở [m1-1-evals](../m1-1-evals/tasks.md). **Phase 4 đã duyệt và `evals-relocation` đã đóng** (người duy trì, 2026-12-10). Nội dung bên dưới giữ nguyên làm nguồn và bằng chứng.

Mỗi bước chờ người duy trì duyệt rồi mới làm bước sau. Chỉ người duy trì ghi "đã duyệt".

Thứ tự khác spec feedback (chuẩn, di chuyển tệp, công cụ, nghiệm thu): ở đây công cụ được sửa **trước** khi di chuyển tệp, để `make verify` không bị gãy giữa chừng. Công cụ ở Phase 2 phải chạy đúng với cả hai bố cục cho tới khi Phase 3 chạy thật; gồm cả việc `isolate.sh` vẫn xóa `packs/<pack>/evals/<tên>/` của skill Adopt (bố cục cũ) trước khi thêm fixture.

Agent không chạy đánh giá dùng LLM (xem ghi chú trong memory). Các bước cần chạy thật được liệt kê cho người duy trì.

## Phase 0: Duyệt proposal

- [x] Người duy trì duyệt [proposal.md](proposal.md) (2026-12-10: "chốt duyệt theo suggest all, ko implement"): duyệt toàn bộ đề xuất, gồm E2, E3, E10, E18 (version `0.0.1`) và câu hỏi mở 7, 8. Chỉ bước này được duyệt; các phase sau chưa implement và chờ duyệt từng phase.

## Phase 1: Sửa chuẩn

- [x] Áp văn bản mục 4 vào [skill-standard.md](../../../core/standards/skill-standard.md): B4, mẫu ca, đoạn `evals/` (gồm quy tắc "skill không phụ thuộc đánh giá, kiểm thử"), đoạn báo cáo (gồm ngoại lệ hẹp), B7, hàng B8 mới (tên duy nhất, thư mục skill tự đủ), checklist, dòng Status (`pending approval`).
- [x] Sửa D4 trong [shared-capability-packs](../shared-capability-packs/proposal.md) cho khớp (gỡ ghi chú "đề xuất đổi").
- [x] `make verify-fast` xanh (40 skills valid, 10 shared copy groups identical, 1 pinned skill ok). **Đã duyệt** (người duy trì, 2026-12-10).

## Phase 2: Sửa công cụ

- [x] `isolate.sh`: một hàm `resolve_skill_id` / `resolve_evals_dir` suy ID và thư mục ca từ đường dẫn skill (E10); `unchanged` so sánh cả thư mục ca; `run` xóa `evals/` ở gốc, thư mục skill và thư mục ca legacy `$(dirname $skill_rel)/evals/$name` (cũng như `$evals_rel` nếu khác) khỏi bản copy ở `project` và `plain` trước khi thêm fixture (che cả `HEAD` chưa commit lẫn repo legacy), nhánh `with` không có `evals/` hay `tests/` (E16); `unchanged` nhánh "initial state là project" loại `evals/`; `baseline` in thêm `skill id`, `cases commit`, `cases tree` (hoặc `uncommitted`); cập nhật `isolate.test.sh` (80 passed, gồm cả ca staged Adopt và repo legacy).
- [x] `repo-skills.sh`: **thêm** loại `evals/` ở gốc repo, **giữ nguyên** `*/evals/files/*` (E17); cập nhật `repo-skills.test.sh` cho cả hai bố cục.
- [x] `skill-evaluator`: cập nhật `SKILL.md`, `references/case-format.md`, `references/isolation.md`, `references/quick-mode.md` (điều kiện mốc E13/E3g, kiểm `unchanged ... case-<N>` cho cả `Failures only` lẫn `With skill only`, và không tái sử dụng nhánh with-skill nếu báo cáo ghi `uncommitted changes: yes` cho skill mà không có snapshot xác minh được), `assets/report.template.md` (đầu báo cáo E13); cập nhật fixture ca 6–7 và thêm ca 10, 11, 12 vào `cases.md` *(nội dung ca 10–12 chờ duyệt)*.
- [x] `skill-creator`, `skill-audit`, `skill-composition`, `skill-improvement`, `skill-discovery`: cập nhật đường dẫn ca/báo cáo/kiểm thử; cập nhật `skill-composition` ca 1, `extensions/README.md`, `adapters/lib/manifest.py`, `docs/guides/skill-evaluation.md`.
- [x] Sửa đường dẫn trong `cases.md` và fixture lồng nhau của các skill meta (`skill-audit`, `skill-composition`, `skill-creator`, `skill-evaluator`, `skill-improvement`) và `workflow-new-staff-onboarding` (E8); đã kiểm masked diff phần trước ca 10 của `skill-evaluator`. *(Danh sách ca sửa đường dẫn cần chạy lại đầy đủ: `skill-evaluator` ca 1, 3, 5, 6, 7, 8, 9; `skill-audit` ca 1, 3, 4; `skill-composition` ca 1, 3, 4; `skill-creator` ca 1, 3; `skill-improvement` ca 1, 2, 3, 4; `workflow-new-staff-onboarding` ca 1.)*
- [x] `scripts/check-skill-layout.sh` (E9, E12, E15) và `check-skill-layout.test.sh` (`17 passed, 0 failed`).
- [x] `Makefile`: `TESTS` thêm `find tests`, giữ mẫu cũ trong Phase 2; thêm `eval-smoke` (E14); ghi rõ trong `make help`.
- [x] Kiểm thử adapter (`adapter.test.sh` mục 16): cả copy và symlink không hiện `evals/` hay `tests/`, trên `claude-code`, `codex`, `antigravity`.
- [x] Rà `.github/workflows/verify.yml`: vẫn chỉ gọi `make verify`.
- [x] `make verify` xanh (`40 skills valid`, 18 bộ kiểm thử đạt). **Đã duyệt** (người duy trì, 2026-12-10).

## Phase 3: Chuyển

- [x] **Kiểm kê trước khi chuyển:** lưu tại [inventory-before.txt](inventory-before.txt) (`cases_and_fixtures=528`, `skill_tests=8`, `reports=74`, `repo_tests=9`), kèm danh sách 6 nhóm ngoại lệ SHA-256 và kết quả kiểm tra E18 (`0.0.1` chưa từng xuất hiện trong git history và 74 báo cáo tại `HEAD`).
- [x] Viết `scripts/relocate-evals.sh` (hỗ trợ `--dry-run`, `--apply --plan <file>` từ chối nếu tập di chuyển/xóa hiện tại khác danh sách đã duyệt hoặc đích đã tồn tại trước khi ghi, `git mv`/`git rm`, không tạo thư mục rỗng) và `tests/scripts/relocate-evals.test.sh` (`7 passed, 0 failed`); đã gỡ cả hai ở cuối Phase 4 sau khi hoàn tất di chuyển và đối chiếu kiểm kê.
- [x] Chạy khô: đã kiểm danh sách `MOVES (553)` và `DELETES (67)` trước khi áp dụng. **Đã duyệt** (người duy trì, 2026-12-10).
- [x] Chạy thật: chuyển 528 tệp ca/fixture sang `evals/cases/<namespace>/<skill>/` và `evals/workflows/`, 8 kiểm thử skill sang `tests/`, sửa cách mỗi kiểm thử tìm script từ gốc repo, 7 báo cáo PASS sang `evals/reports/`.
- [x] Kiểm thử cấp repository sang `tests/scripts/` và `tests/adapters/` (E2). **Đã duyệt** (người duy trì, 2026-12-10).
- [x] Báo cáo cũ (E3): giữ 7 báo cáo PASS tại `evals/reports/`, cập nhật đích liên kết / bỏ liên kết tới báo cáo đã xóa (giữ nhãn); xóa 67 báo cáo còn lại bằng `git rm` (còn trong lịch sử git; chưa commit). Không tạo `evals/reports/comparisons/`. **Đã duyệt** (người duy trì, 2026-12-10).
- [x] Liên kết tới báo cáo đã xóa trong tài liệu (`packs/general/README.md`, `docs/guides/skill-evaluation.md`, `docs/openspecs/memory-knowledge/tasks.md`, `docs/research/skill-library-review-2026-12-08.md`): đã gỡ liên kết và ghi `*(báo cáo đã xóa, xem lịch sử git)*`. **Đã duyệt** (người duy trì, 2026-12-10).
- [x] Sửa đường dẫn trong `evals/README.md` (thêm ghi chú E18 về báo cáo lịch sử), `packs/*/README.md`, `docs/guides/skill-evaluation.md`, `docs/architecture/cross-agent-compatibility.md`, `docs/openspecs/*/tasks.md`, `docs/openspecs/*/design.md`, `docs/openspecs/repository-foundation/spec.md` (đã khôi phục từ `HEAD`), `docs/research/*`, và 37 tệp `cases.md` (`evals/files/` → `files/`, giữ nguyên decoy của `skill-discovery` ca 5).
- [x] Sau khi chuyển xong: bỏ mẫu `TESTS` cũ khỏi `Makefile` và nối `scripts/check-skill-layout.sh` vào `make validate` (`40 skills valid`, `skill layout: 40 skills ok`); giữ cơ chế xóa ca legacy trong `isolate.sh` để hỗ trợ cả bản staged trước commit lẫn repo legacy.
- [x] **Đặt lại version (E18):** đặt `metadata.version` của `knowledge-extraction`, `memory-management`, `skill-creator`, `brainstorm` về `"0.0.1"` (`verification-before-completion` giữ nguyên); không sửa trường khác của `SKILL.md`. **Đã duyệt** (người duy trì, 2026-12-10).
- [x] **Kiểm kê sau khi chuyển:** đã đối chiếu với `inventory-before.txt`: `cases missing: 0`, toàn bộ 37 tệp `cases.md` khớp nội dung sau khi che `evals/files/` → `files/`, `tests missing: 0`, `report errors: 0`, đúng 7 báo cáo giữ lại khớp nội dung sau khi bỏ markup liên kết, 67 báo cáo thiếu khớp danh sách xóa.
- [x] `make verify` xanh; danh sách tên `*.test.sh` chạy khớp toàn bộ 17 tên trước đó cộng `check-skill-layout.test.sh` (18 bộ test sau khi gỡ `relocate-evals.test.sh`).
- [x] Ghi nhận cho người duy trì: không còn báo cáo đầy đủ nào làm mốc hợp lệ cho `quick`, nên lần chạy đầu của mỗi skill sau khi chuyển là chạy đầy đủ (E3g).

## Phase 4: Nghiệm thu

- [x] Đối chiếu toàn bộ 11/11 tiêu chí mục 6 của proposal (tiêu chí 1–9 và 11 đạt qua kiểm kê, `make verify`, `check-skill-layout.sh` và `adapter.test.sh`; tiêu chí 10 đạt qua `make eval-smoke` offline).
- [x] Đã rà đường dẫn cũ còn sót và kiểm 0 liên kết Markdown gãy trong tài liệu, công cụ và 7 báo cáo giữ lại.
- [x] `make eval-smoke` offline (`IMAGE=asf-eval:aicli-v0.3.3-uid1000`, `AICLI_RUN=/home/ubuntu/.cache/asf-eval/aicli-v0.3.3/bin/aicli-run`): **5 PASS, 0 FAIL, 1 SKIP (`--live`)** — `codex installed` (0.175.0), `codex helper present`, `image exists`, `tools in image`, `mounted CLI version` (`codex-cli 0.175.0`).
- [x] Gỡ script chuyển một lần `scripts/relocate-evals.sh` và `tests/scripts/relocate-evals.test.sh` (giữ `inventory-before.txt` và lịch sử git để đối chiếu).
- [x] Báo cáo; dừng chờ duyệt để đóng `evals-relocation` và chuyển sang Phase B của shared-capability-packs. **Đã duyệt Phase 4 và đóng `evals-relocation`** (người duy trì, 2026-12-10; phần tiếp theo gộp vào [m1-1-evals](../m1-1-evals/tasks.md)).
