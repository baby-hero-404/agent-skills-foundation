# Proposal: Published Skills và Packs (chặng F)

| | |
| --- | --- |
| Phục vụ | [ROADMAP](../../ROADMAP.md) chặng F. [VISION](../../VISION.md) mục 2 (Layer 2: Shared Capabilities), mục 3 (`packs/`), mục 5 (Core Objective "Ưu tiên tái sử dụng các published skills", Success Criteria 3, deliverable "Published Skills Replacement Matrix"). |
| Đầu vào | [prompt-base-audit.md](../../research/prompt-base-audit.md): nhóm Replace (9) và Pack (23), và quyết định "Chỉ giữ `brainstorm` và `openspec-authoring`" trong nhóm Replace. |
| Quy mô | Medium |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08). Chưa implement; các câu hỏi trong tài liệu vẫn mở và cần trả lời trước khi bắt đầu chặng tương ứng. |

## Problem

Audit đã liệt kê ứng viên published skill nhưng ghi "cần đối chiếu" cho gần hết. Chưa có cách ghim phiên bản, cập nhật hay rollback một published skill, nên Success Criteria 3 ("thêm, thay thế hoặc cập nhật published skills mà không phá vỡ hệ thống") chưa kiểm được. `packs/` chưa có.

## Goal

1. Replacement Matrix đã đối chiếu nội dung, mỗi dòng có quyết định.
2. Một cách ghim, cập nhật và rollback published skill, thử trên một lần thay thật.
3. `packs/` chỉ với những skill đã có thật và đạt chuẩn.

## Success

- Mỗi dòng của Replacement Matrix có: skill cũ, published skill (repo, commit, giấy phép), kết quả đối chiếu, quyết định (Adopt, Extend, giữ bản tự viết, bỏ).
- Một published skill được Adopt, ghim theo commit, cập nhật lên commit mới, rồi rollback về commit cũ; `make verify` xanh ở cả ba lần.
- Mỗi skill trong `packs/` qua Skill Standard và có báo cáo PASS.

## Non-goals

- Không đưa cả 23 skill nhóm Pack vào cùng lúc; chỉ những skill có nhu cầu thật (từ thử nghiệm của chặng E hoặc người duy trì chọn).
- Không xây registry hay trình quản lý gói.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | Đối chiếu bằng `skill-discovery` và đọc nội dung, không chỉ theo tên. Mỗi ứng viên ghi repo, commit, giấy phép theo từng skill. | Quy tắc của `skill-discovery`; audit ghi nhiều ứng viên là "name-only". |
| D2 | Ghim theo commit ở **tầng pack**, không ở manifest D11. Mỗi pack có một bảng `pins` (Markdown) ghi: skill, repo, commit, giấy phép, sha256 của thư mục skill đã lấy. Manifest D11 của adapter (ở project đích) tiếp tục chỉ theo dõi trạng thái cài (`kind`, `target`, `sha256`, `owner`, `adapters`, `source_dir`); nó không có và không được thêm trường repo, commit hay giấy phép. Bảng `pins` thay cho việc sửa `metadata.origin` trong skill published (D4: không sửa bản gốc). | Manifest D11 không chứa thông tin nguồn (đã kiểm `adapters/lib/manifest.py`). Skill-standard B3 và `skill-audit` (D6 của P1) cần biết nguồn và commit để so với upstream. |
| D3 | Cập nhật là một thay đổi có kiểm chứng: đổi commit, **đọc diff và mọi script, test của upstream như dữ liệu chưa tin cậy trước khi chạy** (R1, R3), rồi chạy ca kiểm tra của skill và `make verify`; trượt thì rollback về commit cũ. | Giống D3 của Skill Engineering P1 (không thụt lùi); upstream có thể đổi script giữa hai commit. |
| D4 | Published skill thiếu `evals/cases.md` thì ca kiểm tra viết **ở pack**, tại `packs/<pack>/evals/<skill-name>/cases.md`, không sửa thư mục skill gốc. Cập nhật nhẹ Bước 1 của `skill-evaluator` để đọc đường dẫn ca kiểm tra ở pack khi người dùng chỉ định. `make verify` được mở rộng để quét `packs/*/<skill>/SKILL.md` và các test của pack. | Không tạo bản thứ hai để sửa (cross-agent D3); `make verify` hiện chỉ quét `skills/`. |
| D5 | `packs/<tên>/` chỉ tạo khi có ít nhất một skill thật để đặt vào. Ứng viên đầu: `brainstorm`, `openspec-authoring` (đã quyết trong audit), rồi theo nhu cầu từ thử nghiệm. | VISION mục 3, "chỉ tạo khi cần". |
| D6 | Skill trong pack có phần cá nhân hóa (audit nêu `coding-standards`, `ux-ui-pro-max`) thì tách phần đó sang extension trước. | Base và pack không chứa cá nhân hóa. |

## Câu hỏi cho người duy trì

Đã trả lời (người duy trì, 2026-12-09):

1. ~~Bắt đầu Replacement Matrix với 9 skill nhóm Replace, hay chỉ với những skill mà thử nghiệm của chặng E thật sự cần?~~ **Đối chiếu hết cả 9 skill nhóm Replace.**
2. ~~Pack được cài như extension (qua `--source`), hay là một phần của base được cài mặc định? Đề xuất: như extension, tùy chọn.~~ **Theo [shared-capability-packs/proposal.md](../shared-capability-packs/proposal.md) D1 (đã duyệt): cài tùy chọn qua `--source packs/<tên>`.**
3. ~~`skill-evaluator` hiện đọc ca kiểm tra ở `evals/cases.md` trong thư mục skill. Có sửa nó để nhận đường dẫn ca kiểm tra của pack (D4), hay đặt ca kiểm tra ở thư mục riêng của bản Adopt mà không đụng thư mục skill gốc? Câu trả lời quyết định D4.~~ **Đồng ý sửa nhẹ `skill-evaluator` để nhận đường dẫn ca kiểm tra ở pack.**
