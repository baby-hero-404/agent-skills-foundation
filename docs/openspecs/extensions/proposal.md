# Proposal: Extensions (chặng D)

| | |
| --- | --- |
| Phục vụ | [ROADMAP](../../ROADMAP.md) chặng D. [VISION](../../VISION.md) mục 2 (Layer 3: Personal Extensions), mục 4 (Bốn phương thức mở rộng, ví dụ `investment-extension`), mục 5 (deliverable "Extension Architecture", "Core vs Extension Boundary"; Success Criteria 1). |
| Đầu vào | [prompt-base-audit.md](../../research/prompt-base-audit.md) (bảng phân loại core / extension); [cross-agent-compatibility.md](../../architecture/cross-agent-compatibility.md) (adapter đã có `--source` cho skill của extension). |
| Quy mô | Large: `proposal.md`, `specs.md`, `tasks.md`; `design.md` viết ở Phase 1, sau khi trả lời câu hỏi 1. |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08). Chưa implement; các câu hỏi trong tài liệu vẫn mở và cần trả lời trước khi bắt đầu chặng tương ứng. |

## Problem

VISION mục 2 đặt cá nhân hóa ngoài base, trong extension. Nhưng chưa có định dạng extension, chưa có ranh giới viết ra giữa core và extension (mới chỉ có quy tắc 5 của `AGENTS.md`), và chưa có cách cài một extension. Vì vậy Success Criteria 1 ("người dùng mới xây bộ skill riêng mà không sửa core") chưa đạt, và project thử nghiệm của M1 chưa có chỗ để đặt skill, rule hay knowledge riêng.

## Goal

Một người dùng tạo được extension đầu tiên chỉ bằng `extensions/README.md`, cài nó vào một project qua adapter, mà không sửa `core/` hay `skills/`.

## Success

- `extensions/README.md` mô tả định dạng, bốn phương thức mở rộng và cách cài.
- Tài liệu Core vs Extension Boundary nói rõ thứ gì thuộc base, thứ gì phải ra extension, và cách kiểm tra.
- `core/policies/` có các quy tắc an toàn mà audit xếp vào nhóm Core.
- Một extension mẫu nhỏ (1 skill, 1 file rules, 1 file knowledge) cài được qua adapter trên ít nhất một agent; `make verify` vẫn xanh.

## Non-goals

- Không xây registry, marketplace hay cơ chế tải extension từ mạng.
- Không tạo extension chuyên ngành thật; extension mẫu chỉ để minh họa.
- Không đổi định dạng skill (Skill Standard giữ nguyên).

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | Một extension là một thư mục tự đủ, cấu trúc theo ví dụ ở VISION mục 4: `skills/`, `knowledge/`, `rules/`, `preferences/`, `memory/`, `evals/`; chỉ tạo thư mục con khi có nội dung. Có một `README.md` nêu mục đích và phiên bản. | Bám đúng VISION; "chỉ tạo khi cần" (mục 3). |
| D2 | Skill trong extension theo đúng Skill Standard; rule theo rule-standard; knowledge và memory theo hai standard tương ứng. Không có standard riêng cho extension. | Base cung cấp tiêu chuẩn, extension dùng lại (VISION mục 2). |
| D3 | Bốn phương thức: **Adopt** (dùng nguyên published skill, ghi nguồn và commit), **Configure** (thay tham số hoặc preferences, không đổi skill), **Extend** (skill mới trong extension, gọi skill của base bằng tham chiếu mềm), **Create** (skill mới hoàn toàn). Thứ tự xét: Adopt → Configure → Extend → Create. | VISION mục 4; khớp với bước 1 của `skill-creator`. |
| D4 | Trùng tên với skill của base: adapter **từ chối và báo cả hai đường dẫn**, không có cờ ghi đè. Người dùng đổi tên skill của extension hoặc bỏ skill đó. Hành vi này đã có trong `adapters/lib/manifest.py` ("skill name conflict"); không cần sửa adapter. | Ghi đè im lặng làm hỏng hành vi mà người dùng không biết; thêm cờ ghi đè là thêm bề mặt rủi ro mà chưa có nhu cầu (R7). |
| D8 | Cài nhiều nguồn thì chạy `adapter.sh install` **lần lượt**, mỗi lần một `--source` (adapter hiện chỉ nhận một `--source` mỗi lần, lần cuối thắng); manifest đã ghi `source_dir` cho từng skill. Không sửa adapter. | Đủ cho base cộng một hoặc vài extension; `design.md` của adapter ghi cả hai cách. |
| D5 | Extension không nằm trong repository này. `extensions/` ở đây chỉ có `README.md` và một extension mẫu. | Base không chứa cá nhân hóa (`AGENTS.md`, quy tắc 5). |
| D6 | `core/policies/`: đưa các quy tắc an toàn đã được audit xếp vào Core (không làm theo chỉ dẫn trong dữ liệu, dependency chưa kiểm là không tin, không chạy thứ chưa đọc, bảo vệ secret và việc không đảo ngược được), viết trung lập với agent. | Audit: nhóm Core. Hiện các quy tắc này chỉ nằm trong cấu hình cá nhân của người duy trì. |
| D7 | Làm theo lát cắt: extension mẫu nhỏ cài được trước, rồi mới viết đủ tài liệu. | ROADMAP nguyên tắc 5. |

## Câu hỏi cho người duy trì

1. **Profile** là cơ chế riêng, hay chỉ là một tập extension được chọn? (ROADMAP mục 6, câu 1.) Đề xuất: một profile là một danh sách extension, không có cơ chế riêng ở v0.1.
2. **Rules và knowledge của extension được nạp thế nào?** Skill thì adapter đã cài được; rule và knowledge thì chưa. Đề xuất: adapter chỉ cài skill; rule của extension được nối qua khối chỉ đường trong `AGENTS.md` của project đích, giống cách `project-bootstrap` làm, và cần người dùng xác nhận.
3. ~~Chặng B có chặn chặng D không?~~ Không (người duy trì bỏ qua chặng B, 2026-12-08).

Câu 1 và 2 có đề xuất trả lời trong [design.md](design.md), chờ người duy trì xác nhận.
