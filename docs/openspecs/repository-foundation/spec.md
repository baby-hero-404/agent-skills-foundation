# Spec: Repository Foundation (chặng A)

| | |
| --- | --- |
| Phục vụ | [ROADMAP](../../ROADMAP.md) chặng A. [VISION](../../VISION.md) mục 6 (cổng Engineering, giai đoạn 3 Repository Foundation). |
| Đầu vào | [repository-lifecycle-assessment.md](../../research/repository-lifecycle-assessment.md): cổng Engineering không đạt. |
| Quy mô | Small |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08), giấy phép MIT. Đã implement (2026-12-08), chờ duyệt kết quả; CI chưa chạy được ở đây nên chưa kiểm. |

## Goal

Một lệnh `make verify` kiểm toàn bộ repository, chạy được trên máy và trong CI, và repository có giấy phép. Sau chặng này, mọi thay đổi ở các chặng sau (sửa skill, thêm extension, thêm pack) đều biết ngay mình có làm hỏng gì không.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | `make verify` gồm 4 phần, dừng ở lỗi đầu tiên và in phần nào hỏng: (1) `skills-ref validate` cho mọi thư mục trong `skills/`; (2) mọi `skills/*/evals/*.test.sh`; (3) `adapters/tests/adapter.test.sh`; (4) các bản sao script và tài liệu dùng chung giống hệt nhau (`sha256sum`, B7), do `scripts/check-copies.sh` kiểm, có test `scripts/check-copies.test.sh` (chạy trong phần 2). *(Cập nhật bố cục theo [evals-relocation](../evals-relocation/proposal.md), 2026-12-10: toàn bộ `*.test.sh` chuyển sang `tests/`, `validate` chạy thêm `scripts/check-skill-layout.sh`.)* | Đây là các kiểm tra tất định đã có nhưng đang chạy tay, rải rác. |
| D2 | Phần (4) không ghi cứng danh sách bản sao: tệp trong `skills/*/scripts/` hoặc `skills/*/references/` có cùng tên ở nhiều skill được coi là bản sao và phải cùng sha256. Điều này đúng với 10 nhóm hiện có. Hệ quả: hai tệp khác nội dung mà trùng tên trong hai skill sẽ bị báo lỗi. | Thêm bản sao mới không phải sửa Makefile. |
| D3 | Thêm `verify-fast`: chỉ phần (1) và (4), dùng khi chỉ sửa Markdown. | Phần (2) và (3) chậm hơn; theo [skill-evaluation.md](../../guides/skill-evaluation.md), mức kiểm tra chọn theo thứ đã đổi. |
| D4 | Thiếu `skills-ref` thì `verify` báo lỗi rõ và chỉ tới cách cài trong [skill-standard](../../../core/standards/skill-standard.md#using-skills-ref); không tự cài. | `.tools/` bị git bỏ qua; cài dependency là quyết định của người dùng (B6). |
| D5 | CI: một workflow GitHub Actions chạy `make verify` trên mỗi push và pull request. Repository đã có remote GitHub (`origin`). Bước cài `skills-ref` trong CI ghim đúng commit ở B6. | Cổng tự động khi merge (cổng Engineering). |
| D6 | `LICENSE` ở gốc repository. Giấy phép: **MIT** (người duy trì chọn, 2026-12-08). Dòng bản quyền ghi `baby-hero` (tên người dùng git của repository); người duy trì đổi nếu muốn tên khác. | Một base để người khác dùng lại cần giấy phép rõ (VISION mục 5, Success Criteria 1). |
| D7 | Không thêm pre-commit, `.editorconfig` hay linter Markdown ở chặng này. | Chỉ tạo khi cần (VISION mục 3); `verify` đủ cho cổng Engineering. Xem lại ở M2. |

## Constraints

- **Đặt tên tệp trong skill (hệ quả của D2).** Tệp có cùng tên trong `scripts/` hoặc `references/` của hai skill khác nhau bị coi là bản sao và phải giống hệt. Một skill có tệp riêng thì đặt tên không trùng với skill khác (ví dụ dùng tiền tố theo tên skill, không dùng `checklist.md` hay `validate.sh` chung chung). Đề xuất ghi ràng buộc này vào B7 của Skill Standard; việc sửa standard do người duy trì quyết định.
- **Phạm vi của `verify`.** Makefile chỉ quét `skills/*/SKILL.md`. Khi chặng D thêm `extensions/example/` và chặng F thêm `packs/`, Makefile phải được mở rộng để validate và test các thư mục đó; việc này ghi trong tasks.md của hai chặng.
- **CI là dữ liệu chưa tin cậy ở phía mạng.** Workflow chỉ dùng `actions/checkout` (của GitHub, ghim theo commit SHA) và cài `skills-ref` đúng commit ghim ở B6 cùng `uv` bản ghim, trong venv riêng.

- Makefile chỉ gọi lệnh đã có trong repo hoặc công cụ hệ thống (bash, coreutils, git, make). Không thêm dependency mới.
- Không sửa skill, script hay test để `verify` xanh; nếu một kiểm tra đỏ khi bắt đầu, ghi lại và báo, sửa ở bước riêng.

## Verify

- [x] `make verify` chạy xanh trên repository hiện tại: 20 skill hợp lệ, 10 nhóm bản sao giống hệt, 69 kiểm tra đạt, 0 lỗi (khoảng 27 giây).
- [x] Làm lệch một bản sao `git-read.sh` có chủ ý (trong bản sao tạm): `make copies` đỏ và nêu đúng tệp lệch.
- [x] Thiếu `skills-ref`: `make validate` báo thiếu và chỉ cách cài (D4).
- [x] Sửa `name` của một skill thành giá trị sai (trong bản sao tạm): `make validate` đỏ và nêu skill đó.
- [ ] CI chạy và xanh trên một pull request thử. **Chưa kiểm**: workflow [verify.yml](../../../.github/workflows/verify.yml) đã viết nhưng chưa được đẩy lên GitHub. Cần người duy trì đẩy một nhánh (quy tắc 8 của `AGENTS.md`).
- [x] `LICENSE` (MIT) có ở gốc.
- [x] Ghi lệnh `make verify` vào `AGENTS.md` hoặc tài liệu phù hợp. (Đã ghi vào [AGENTS.md](../../../AGENTS.md#kiểm-tra), chờ duyệt.)

## Câu hỏi cho người duy trì

Đã trả lời: giấy phép là MIT (2026-12-08).

1. CI có chạy phần (2) và (3) không, hay chỉ `verify-fast`? Đề xuất đã làm: chạy đủ `verify`.
2. Dòng bản quyền ghi `baby-hero` có đúng không?
