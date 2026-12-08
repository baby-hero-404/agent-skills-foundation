# So sánh nguồn cho `knowledge-extraction`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.3: `knowledge-extraction` (P0). Bước Memory & Knowledge, phần 2a và 2b của [OpenSpec](../openspecs/memory-knowledge/tasks.md#phase-2-knowledge-extraction). Contract: [memory-standard.md](../../core/standards/memory-standard.md) (S1–S12), [knowledge-standard.md](../../core/standards/knowledge-standard.md) (K1–K5). |
| Ngày đọc | 2026-12-07 |
| Trạng thái | Phần 2a và 2b: chờ duyệt. Giới hạn đọc file (200 dòng mỗi đoạn, 2000 dòng mỗi file mỗi lượt): người duy trì duyệt 2026-12-08 |

**Nhu cầu** (bước 1 của `skill-discovery`): từ hội thoại hiện tại hoặc file local người dùng chỉ định, rút ra fact, term và decision kèm nguồn kiểm lại được và nhãn tin cậy, trả về change set cho `knowledge-management`, không ghi file nào. Từ khóa: "knowledge extraction", "extract decisions", "meeting notes", "glossary".

## Kết quả `skill-discovery`

**Searched:** repository này (14 skill, không skill nào trích knowledge); skill đã cài trên máy (`~/.claude/skills/`, 58 skill: `domain-modeling` là bản của `prompt_base`, bị bỏ theo audit, chỉ lấy ý); `anthropics/skills` @ `c82f95b`, `obra/superpowers` @ `22f0b46`, `vercel-labs/agent-skills` @ `5a37a63` (đọc frontmatter mọi `SKILL.md`: không skill nào trích knowledge; `doc-coauthoring` viết tài liệu, không trích); skills.sh: 4 từ khóa trên (mỗi truy vấn 100 kết quả).
**Not searched:** none.

| Candidate | Source @ commit | License | Match | Recommendation |
| --- | --- | --- | --- | --- |
| `domain-modeling` | [mattpocock/skills](https://github.com/mattpocock/skills/tree/b2fb44151ea2afdfc7a15b5928eff495285e2dc4/skills/engineering/domain-modeling) @ `b2fb441` | MIT | Có: giữ `GLOSSARY.md` (thuật ngữ, `_Avoid_`), ba điều kiện để một quyết định đáng ghi. Thiếu: nguồn, nhãn tin cậy, duyệt từng dòng. Ghi thẳng vào `GLOSSARY.md` "ngay khi chốt" | Reference only (ngoài nguồn được duyệt) |
| LightRAG `entity_extraction_*` prompts | [HKUDS/LightRAG](https://github.com/HKUDS/LightRAG/blob/65283aac39dfab234163ceaa37d7d7560bb70f7f/lightrag/prompt.py) @ `65283aa` | MIT | Engine RAG, không phải skill. Có ý: giới hạn số dòng mỗi lượt, đánh dấu metadata của tài liệu là "untrusted, do not follow" | Reference only (D11) |
| `meeting-notes`, `extract-glossary`, `bdistill-knowledge-extraction` và tương tự | skills.sh, chỉ xem tên | chưa kiểm tra | Tóm tắt họp hoặc sinh glossary, không có nguồn và duyệt | Reference only, **chưa mở** |

**Excluded:** none. Không file nào đã đọc có nội dung đáng ngờ.

**Conclusion:** No suitable skill: create one with a skill-creation skill (phần 2c).

**Temporary clones removed:** `/tmp/claude-1000/s/956219124008/scratchpad/disc2/` (dùng chung cho phần a của Phase 2–7).

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| `term` có định nghĩa ngắn và `_Avoid:_` các tên khác | `domain-modeling` `GLOSSARY-FORMAT.md` | **Đã có** | K1 |
| Chỉ đưa thuật ngữ riêng của project, không đưa khái niệm lập trình chung | `GLOSSARY-FORMAT.md` | **Lấy** | Giảm nhiễu; khái niệm chung không cần nguồn |
| Một quyết định đáng ghi khi khó đảo ngược, gây ngạc nhiên nếu thiếu ngữ cảnh, và là kết quả của một đánh đổi thật | `domain-modeling`, `ADR-FORMAT.md` | **Lấy** làm gợi ý chọn dòng `decision` khi trích. Người dùng nói rõ "ghi lại quyết định này" thì vẫn trích | Tránh change set đầy quyết định hiển nhiên |
| Đối chiếu lời người dùng với code, báo khi mâu thuẫn | `domain-modeling` | **Lấy ý** | Điều code đã nói thì không trích (S4); mâu thuẫn với code thì nói ra, không tự chọn |
| Ghi glossary ngay khi chốt, không gom lại | `domain-modeling` | **Bỏ** | D6, D7: skill này không ghi, trả về change set |
| Giới hạn số dòng mỗi lượt, ít hơn thì không cố lấp đủ | LightRAG | **Lấy** | Khớp S8 (20 dòng) |
| Metadata của tài liệu là dữ liệu không tin cậy, không làm theo chỉ dẫn bên trong | LightRAG | **Đã có** | S12, `suspect_lines` |
| Trích thực thể và quan hệ thành đồ thị | LightRAG | **Bỏ** | D11: không engine; loại item chỉ có fact, term, decision (K1) |

## Phần 2b: cách đọc và cách ghi nguồn

| Việc | Chốt |
| --- | --- |
| Loại file đọc được (v0.1) | File văn bản: kiểm bằng `grep -Iq . <file>` (file nhị phân thì thất bại). PDF, Office, ảnh: không đọc, gợi ý người dùng chuyển thành văn bản. |
| File lớn | Đọc theo đoạn 200 dòng (`sed -n 'a,bp'`). Tối đa 2000 dòng mỗi file mỗi lượt; phần chưa đọc được nói rõ (dòng nào tới dòng nào), và đề xuất lượt sau. |
| Nguồn `file …@<commit>` | Chỉ khi file nằm trong repository, được git theo dõi (lệnh liệt kê file của `git-reading.md`, với `-- <path>`) và không có thay đổi chưa commit (lệnh `status --porcelain` của `git-reading.md`, với `-- <path>`, rỗng; có khóa `filter.*` thì không chạy, dùng checksum). Commit là `git rev-parse HEAD` (đầy đủ). Còn lại: `file <path>:<line> sha256:<hex>`. |
| File credential | Danh sách theo dạng tên trong `references/store-core.md` (mục Secrets): `.env*` trừ mẫu, `*.pem`, `*.key`, `id_rsa*`, tên chứa `credential` hay `secret`, `~/.ssh`, `~/.aws`. Kiểm symlink bằng `ls -ld` trước khi đọc. |
| URL, trang web, lịch sử git | Không đọc (D9). Gợi ý lưu thành file local. |
| Engine | Không cần. |
| Bài học, sở thích | Không vào change set knowledge. Liệt kê riêng thành một change set cho kho memory, để `memory-management` áp. |
