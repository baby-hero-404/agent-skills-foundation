# AGENTS.md

Agent Skills Foundation: một repository giúp người dùng dễ dàng tạo ra, phát triển, cá nhân hóa và duy trì những skills có chất lượng. Base không chứa sự cá nhân hóa. Base cung cấp các tiêu chuẩn, công cụ và cơ chế để phát triển sự cá nhân hóa.

Tài liệu gốc: [docs/VISION.md](docs/VISION.md). Đọc nó trước khi làm bất cứ việc gì.

## Quy tắc làm việc

1. **VISION là nguồn gốc.** Chỉ người duy trì được sửa `docs/VISION.md`. Agent không sửa, không viết lại, không tóm tắt thay thế nó.
2. **Mọi thứ phải trỏ về VISION.** Mỗi tài liệu, skill hoặc thư mục mới phải ghi rõ nó phục vụ mục nào trong VISION. Không trả lời được thì không tạo.
3. **Chỉ người duy trì được duyệt.** Agent không tự ghi "đã duyệt", "đã chốt" hay "approved". Agent chỉ ghi "chờ duyệt". Ngoại lệ duy nhất: người duy trì vừa nói rõ là duyệt một bước, khi đó agent ghi lại đúng bước đó.
4. **Mỗi lần một bước.** Chỉ làm bước hiện tại trong lộ trình dưới đây. Làm xong thì dừng, báo cáo ngắn gọn, và chờ người duy trì duyệt trước khi sang bước tiếp.
5. **Base không chứa cá nhân hóa.** Không đưa kiến thức chuyên ngành, sở thích hay quy tắc cá nhân vào `core/` hoặc `skills/`. Những thứ đó thuộc extension.
6. **Chỉ tạo khi cần.** Chỉ tạo thư mục khi có nội dung thực sự cần quản lý (VISION mục 3).
7. **Một agent tại một thời điểm.** Không chạy song song nhiều agent trên repository này. Các lượt đánh giá độc lập, mỗi lượt có container và bản sao riêng, không thuộc giới hạn này: chạy song song theo [guide đánh giá](docs/guides/skill-evaluation.md), và không sửa repository khi một đợt đang chạy. Không xóa lịch sử git, không `reset --hard`, không `push --force`.
8. **Không tự ý commit.** Agent chỉ chạy `git commit` khi người duy trì yêu cầu rõ trong lượt đó, và chỉ commit đúng phần được yêu cầu. Lần duyệt một bước không phải là yêu cầu commit. Không `git push` khi chưa được yêu cầu.
9. **Một nguồn cho mỗi đường dẫn và lệnh.** Đường dẫn có thể đổi (thư mục ca, báo cáo, thư mục chạy, thư mục tạm) và chuỗi lệnh lặp lại chỉ được khai báo trong script (`skills/skill-evaluator/scripts/isolate.sh paths`, `scripts/skill-evaluation/lib.sh` và các script cạnh nó). Tài liệu hướng dẫn và báo cáo **mới** chỉ gọi script hoặc dùng giá trị script in ra (`report-header.sh` in đường dẫn và đầu báo cáo); không chép đường dẫn hay chuỗi lệnh nhiều dòng vào Markdown. Khi đường dẫn đổi, sửa script và test của nó là đủ, không phải sửa tài liệu. Script mới có test thành công và thất bại; `tests/scripts/skill-evaluation/guide-paths.test.sh` canh quy tắc này cho guide đánh giá. Báo cáo đã lưu giữ nguyên nội dung.

Tài liệu viết bằng tiếng Việt. Thuật ngữ kỹ thuật giữ tiếng Anh. Các tệp trong `docs/research/notes/` chỉ là tài liệu tham khảo, không phải quyết định.

## Kiểm tra

- `make verify`: chạy toàn bộ kiểm tra tĩnh và kiểm thử trước khi báo hoàn thành hoặc trước khi commit (`skills-ref validate`, bản sao dùng chung, `pins` của pack, và toàn bộ `*.test.sh`).
- `make verify-fast`: chỉ chạy `validate`, `copies` và `pins` khi chỉ sửa Markdown.

## Lộ trình

Người duy trì cập nhật cột trạng thái.

| Bước | Việc | Trạng thái |
| --- | --- | --- |
| 1 | `docs/VISION.md`: tài liệu gốc | Đã duyệt |
| 2 | `AGENTS.md` và `CLAUDE.md`: quy tắc làm việc | Đã duyệt |
| 3 | Commit đầu tiên | Đã duyệt |
| 4 | Audit `prompt_base`: mỗi thành phần thuộc core, pack, extension, thay bằng published skill, hay bỏ ([kết quả](docs/research/prompt-base-audit.md)). Chỉ giữ 8 skill, còn lại tự xây lại | Đã duyệt |
| 5 | Tiêu chuẩn skill: [`core/standards/skill-standard.md`](core/standards/skill-standard.md) | Đã duyệt |
| 6a | `skill-creator`: so sánh 3 nguồn (`build-skill`, `create-skill`, `anthropics/skills`) ([kết quả](docs/research/skill-creator-comparison.md)) | Đã duyệt |
| 6b | `skill-creator`: kiểm tra và cài `skills-ref` ([cách dùng](core/standards/skill-standard.md#using-skills-ref)) | Đã duyệt |
| 6c | `skill-creator`: viết skill, 3 ca kiểm tra, chạy `skills-ref validate` ([skill](skills/skill-creator/SKILL.md)) | Đã duyệt |
| 7 | Skill Engineering P0: `skill-evaluator`, `skill-discovery` ([OpenSpec](docs/openspecs/skill-engineering-p0/proposal.md)) | Đã duyệt từng phần 1a–3d (2026-12-04). Còn chờ 2 báo cáo đánh giá (`skill-creator`, `skill-discovery`) |
| 8 | Skill Engineering P1: `skill-improvement`, `skill-audit` ([OpenSpec](docs/openspecs/skill-engineering-p1/proposal.md)) | Đã duyệt (2026-12-04). Còn chờ báo cáo đánh giá |
| 9 | Skill Engineering P2: `skill-composition` ([OpenSpec](docs/openspecs/skill-composition/spec.md)) | Đã duyệt (2026-12-04). Còn chờ báo cáo đánh giá |
| 10 | Project Intelligence: 7 skill, làm song song với bước 7–9 ([OpenSpec](docs/openspecs/project-intelligence/proposal.md)) | OpenSpec, Phase 0, 1a và 1b đã duyệt (2026-12-04). Phase 1c–8 chờ duyệt. Còn chờ báo cáo đánh giá của 7 skill |
| 11 | Memory & Knowledge: 7 skill (`memory-management`, `knowledge-extraction`, `knowledge-management`, `knowledge-validation`, `session-reflection`, `memory-consolidation`, `knowledge-maintenance`) và 2 standard ([OpenSpec](docs/openspecs/memory-knowledge/proposal.md)) | Chờ duyệt (đề xuất thêm bước này; trạng thái từng phase ghi trong [tasks.md](docs/openspecs/memory-knowledge/tasks.md)). Còn chờ báo cáo đánh giá của 7 skill |
| 12 | Skill `repository-lifecycle`: đối chiếu repository với vòng đời ở VISION mục 6, chỉ đọc ([OpenSpec](docs/openspecs/repository-lifecycle/proposal.md)) | OpenSpec đã duyệt (2026-12-08). Chưa viết skill; các câu hỏi cuối proposal còn mở |
| 13 | Lộ trình theo mốc ([ROADMAP](docs/ROADMAP.md)): M1 gồm chặng A–G (phần còn lại theo chuỗi M1.1–M1.4), M2 là release `v0.1.0`. OpenSpec ở `docs/openspecs/` | ROADMAP và OpenSpec đợt 1 đã duyệt (2026-12-08). Chặng A đã implement (`make verify` xanh; CI chưa chạy trên GitHub). Chặng C đã đóng (Claude Code bỏ qua test, theo quyết định của người duy trì). Chặng B tạm chưa làm theo quyết định ngày 2026-12-08 (không phải bỏ luôn, không coi là xong; nay mở lại ở M1.1). Chặng D đã đóng (người duy trì duyệt 2026-12-08; còn 2 việc không làm, xem tasks.md của extensions). Chặng E đã bắt đầu (Phase 1: đã cài vào project thử nghiệm bằng Antigravity; phần còn lại chuyển sang M1.2–M1.3). Chuỗi M1.1–M1.4 (gồm B, phần còn lại của E, F, G): OpenSpec [M1.1](docs/openspecs/m1-1-evals/proposal.md) đã duyệt (2026-12-10, đang ở Phase 1); M1.2–M1.4 chờ duyệt; M2 chưa bắt đầu |
| 14 | Bài học từ `prompt_base`: `rule-enforcement` (base), bốn skill trong pack engineering (`test-hygiene`, `receiving-code-review`, `agent-browser`, `webapp-audit`), Extend `writing-for-readers`, tool manager (catalog, doctor, installer) ([OpenSpec](docs/openspecs/prompt-base-lessons/proposal.md)). Đợt cải tiến nghiên cứu: `deep-research`, `skill-discovery`, `skill-creator` ([OpenSpec](docs/openspecs/research-quality/proposal.md)) | Người duy trì duyệt thêm bước này (2026-12-16). OpenSpec, research Phase 2, `design.md` và P0 của tool manager đã duyệt (2026-12-15). Phase 3 đã viết skill, chờ báo cáo eval. P1 của tool manager chờ research D21 trên ba nền tảng. Đợt cải tiến nghiên cứu: người duy trì duyệt OpenSpec và chọn gộp vào bước này (2026-12-18). Phase 1–4 đã làm (`deep-research` 0.4.0, `skill-discovery` 0.5.0, `skill-creator` 0.7.0), chờ duyệt. Đợt rà ở bước 16 cập nhật tiếp hai skill cuối trước khi chấm. Còn chờ báo cáo eval của ba skill. |
| 15 | Working principles theo bản cài: sau khi cài trên máy mới, skill, tool và nguyên tắc làm việc đều có mặt (B9 trong Skill Standard, khối nguyên tắc do adapter ghi, mức tự chủ trong extension) ([OpenSpec](docs/openspecs/working-principles/proposal.md)) | Người duy trì duyệt thêm bước này và toàn bộ OpenSpec (proposal, specs, tasks) (2026-12-16). Phase 0–5 đã làm (agent làm cả research theo yêu cầu của người duy trì). Phase 0–5 đã duyệt (2026-12-16). Còn chờ eval và smoke test. Phase 6 đã sửa, chờ duyệt và đánh giá lại. Phase 7 bị chặn bởi Tool Manager P1. |
| 16 | Rà Skill Engineering trước eval: `skill-evaluator`, `skill-creator`, `skill-discovery`, `skill-improvement`, `skill-audit` ([OpenSpec](docs/openspecs/skill-engineering-preflight/spec.md)) | Người duy trì chọn tách thành bước này và giữ quyền chạy eval trong prompt ca 1, 4, 5 của `skill-improvement`. Người duy trì duyệt spec (2026-12-18); các bản skill đã sửa chưa chấm, chờ eval. Gom eval sau khi sửa và rà toàn bộ skill. |
| 17 | Skill `document-conversion` trong `packs/general`: chuyển Markdown ↔ DOCX, PPTX, XLSX, PDF bằng công cụ chạy cục bộ ([OpenSpec](docs/openspecs/document-conversion/proposal.md), [research](docs/research/document-conversion-comparison.md)) | Người duy trì yêu cầu thêm bước này và đã chọn vị trí, phạm vi 8 chiều, một skill kèm references, và công cụ (2026-12-21). Người duy trì đồng ý các đề xuất của OpenSpec và yêu cầu tạo skill (2026-12-22). Phase 1–3 đã làm (2026-12-22): skill 0.1.0, ba script có test, 7 ca. Người duy trì duyệt Phase 1–3 và báo cáo research (2026-12-22). Phase 4 (chạy thử 8 chiều, eval) để sau theo quyết định của người duy trì. |
