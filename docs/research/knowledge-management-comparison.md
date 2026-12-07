# So sánh nguồn cho `knowledge-management`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.3: `knowledge-management` (P0). Bước Memory & Knowledge, phần 3a và 3b của [OpenSpec](../openspecs/memory-knowledge/tasks.md#phase-3-knowledge-management). Contract: S1–S12, K1–K5. |
| Ngày đọc | 2026-12-07 |
| Trạng thái | Phần 3a và 3b: chờ duyệt. Cách xử lý thư mục ADR (K5) và việc không nhóm theo chủ đề: người duy trì duyệt 2026-12-08 |

**Nhu cầu:** người ghi duy nhất của kho knowledge. Áp change set (tìm trùng và mâu thuẫn, duyệt từng dòng), ghi một quyết định người dùng nêu, trả lời câu hỏi bằng item kèm nguồn, tạo kho khi được duyệt. Từ khóa: "knowledge base", "decision record", "adr", "glossary".

## Kết quả `skill-discovery`

**Searched:** repository này; skill đã cài (`record-decision`, `domain-modeling` là bản của `prompt_base`); 3 repository được duyệt (cùng commit như [phần 2a](knowledge-extraction-comparison.md#kết-quả-skill-discovery): không skill nào về ADR hay kho knowledge); skills.sh: 4 từ khóa trên.
**Not searched:** none.

| Candidate | Source @ commit | License | Match | Recommendation |
| --- | --- | --- | --- | --- |
| `record-decision` | `prompt_base` @ `0e9f41f` | Của người duy trì | Ghi một quyết định (tiêu đề, quyết định, lý do kèm phương án bị bỏ) qua script `memory_adr.py`; chỉ chạy khi gọi tên | Nền theo audit, chỉ lấy ý (script bị bỏ) |
| `domain-modeling` (`ADR-FORMAT.md`) | mattpocock/skills @ `b2fb441` | MIT | ADR một đoạn, đánh số `docs/adr/NNNN-slug.md`; khi đổi quyết định thì **xóa** ADR cũ | Reference only |
| `create-architectural-decision-record` | [github/awesome-copilot](https://github.com/github/awesome-copilot/tree/8d5f0a6ce22af2bf95525d1a547fc59793f5cf9e/skills/create-architectural-decision-record) @ `8d5f0a6` | MIT | ADR có frontmatter `status`, `supersedes`, `superseded_by`; hỏi khi thiếu đầu vào | Reference only |
| MADR 4 | [adr/madr](https://github.com/adr/madr/tree/0aeec91ad7d208ecc1e8244b4d8b73ee11aeb26d/template) @ `0aeec91` | MIT OR CC0-1.0 | Định dạng ADR: Context, Considered Options, Decision Outcome, Consequences, `status` có "superseded by" | Định dạng, không phải skill |
| `knowledge-ops` | affaan-m/ecc @ `4adeee6` | chưa kiểm tra | Đồng bộ nhiều tầng (MCP memory, vector store, Supabase) | Reference only; trái D11 |

**Excluded:** none.

**Conclusion:** No suitable skill: create one with a skill-creation skill (phần 3c).

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Quyết định gồm điều đã chọn, lý do, phương án bị bỏ | `record-decision`, MADR, awesome-copilot | **Đã có** | K1 (`Decision`, `Reason`, `Rejected`, `Replaces`) |
| Không nhét secret vào quyết định | `record-decision` | **Đã có** | S9, S12 |
| Thiếu đầu vào thì hỏi | awesome-copilot | **Lấy**, hẹp lại | Chỉ hỏi lý do, một lần (K1). Không hỏi stakeholders, consequences |
| `supersedes` / `superseded_by` | awesome-copilot, MADR | **Đã có** | S6, K3 |
| Xóa ADR cũ khi quyết định đổi, git giữ lịch sử | mattpocock | **Bỏ** | K3: knowledge giữ lịch sử bằng supersede |
| Mã gạch đầu dòng, nhiều mục bắt buộc | awesome-copilot | **Bỏ** | Thân item tối đa 30 dòng (S3) |
| Ghi qua script, index SQLite | `record-decision` | **Bỏ** | Quyết định audit; D11 |
| Đồng bộ nhiều kho | `knowledge-ops` | **Bỏ** | D11: Markdown là nơi lưu chính |

## Phần 3b: trùng, mâu thuẫn, chủ đề, ADR

| Việc | Chốt |
| --- | --- |
| Tìm ứng viên trùng hay mâu thuẫn | Không embedding (K4). Ứng viên: item cùng `name`; item có `description` chung từ khóa (bỏ từ ngắn hơn 4 ký tự và từ chung như `the`, `use`); item cùng file nguồn. Đọc từng cặp, như `rule-audit`. |
| Khi nào là trùng | Hai item nói cùng một điều. Khác nhau về con số, ngày hay điều kiện thì **không** trùng (ý từ prompt `dedupe_edges` của Graphiti @ `736cc2a`, Apache-2.0). |
| Khi nào là mâu thuẫn | Hai item không thể cùng đúng. Mới hơn không có nghĩa là thay thế; phải có dấu hiệu rõ (đổi, bỏ, thay). Cùng ý từ Graphiti. |
| Chủ đề | v0.1 không nhóm theo chủ đề: S7 chỉ cho dòng tiêu đề và dòng item. Chủ đề nằm ở từ khóa của `name` và `description`. Nếu index dài khó đọc, đề xuất sửa S7 ở bản sau. (người duy trì duyệt 2026-12-08.) |
| Thư mục ADR có sẵn (K5) | **Đã chốt** (người duy trì duyệt 2026-12-08, ghi vào K5 của knowledge-standard): thư mục ADR của project giữ nguyên, skill không ghi vào và không tạo ADR. Item `decision` trích ADR làm nguồn `file`. Người dùng muốn một quyết định mới thành ADR thì skill cho xem bản ADR theo định dạng thư mục đó (đọc ADR mới nhất làm mẫu) để người dùng tự lưu. Lý do: một nơi ghi duy nhất cho mỗi kho (D6), không tạo quy ước mới khi project đã có. Skill viết ở 3c theo cách này. |
