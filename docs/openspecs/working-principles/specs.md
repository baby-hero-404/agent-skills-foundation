# Expected Behavior: Working principles theo bản cài

Quyết định D1–D11 nằm trong [proposal.md](proposal.md). Tiến độ theo dõi trong [tasks.md](tasks.md). Trạng thái: các quyết định D1–D11 và câu hỏi 1–5 của proposal đã duyệt (người duy trì, 2026-12-16). Bản specs này **đã duyệt** (người duy trì, 2026-12-16).

## Khối nguyên tắc (D3, D7, D8)

### Scenario: Cài mặc định

**When:**
- Người dùng cài skill bằng adapter mà không chọn khối nguyên tắc, kể cả khi có `--yes`.

**Then:**
- Không file quy tắc nào bị tạo hay sửa. Hành vi giống hệt trước OpenSpec này (D10 của adapter).
- Đầu ra nói có thể thêm khối nguyên tắc và chỉ ra tùy chọn để thêm.

### Scenario: Chọn khối, scope `project`, `AGENTS.md` đã có

**When:**
- Người dùng cài với tùy chọn khối nguyên tắc cho một project đã có `AGENTS.md`.

**Then:**
- Trước khi ghi: kiểm `AGENTS.md` theo Rule Standard C1 (nằm trong repository, không phải symlink). Không đạt thì không đọc, không ghi, và báo đường dẫn.
- Hiện đường dẫn, toàn bộ nội dung khối, diff, rồi hỏi. Không có câu trả lời đồng ý thì không ghi gì.
- Ghi khối giữa hai marker, cách văn bản phía trên một dòng trống. Mọi byte ngoài khối giữ nguyên.
- Manifest ghi đường dẫn, `sha256` của khối và phiên bản Foundation.

### Scenario: Chọn khối, project chưa có `AGENTS.md`

**When:**
- Người dùng chọn khối cho một project chưa có `AGENTS.md`.

**Then:**
- Sau khi người dùng đồng ý, tạo `AGENTS.md` chỉ gồm khối. Với Claude Code, việc nối `CLAUDE.md` vẫn theo cách adapter đang làm.
- Đầu ra nói rõ tệp được tạo mới và tạo vì người dùng đã chọn khối.

### Scenario: Chọn khối, scope `personal`

**When:**
- Người dùng chọn khối khi cài ở scope `personal`.

**Then:**
- Ghi vào file quy tắc toàn cục của agent, theo đường dẫn khai trong `adapters/agents/<agent>.env` (research R1). Agent chưa khai đường dẫn thì từ chối và nói chưa hỗ trợ; không đoán đường dẫn.
- Trước khi ghi, báo rằng tệp này nằm ngoài workspace (P3), rồi hỏi như ở scope `project`.

### Scenario: Khối có ở cả hai scope

**When:**
- Cùng một agent có khối ở scope `personal` và ở một project.

**Then:**
- `adapter.sh check --measure` in một dòng `WARN` nêu hai đường dẫn. Mã thoát không đổi (D8).

### Scenario: Cập nhật khối

**When:**
- Khối đã cài, còn đúng `sha256` trong manifest, và phiên bản Foundation mới có nội dung khối khác.

**Then:**
- Hiện diff giữa khối cũ và khối mới, hỏi, rồi mới thay. Không đồng ý thì giữ khối cũ.

### Scenario: Người dùng đã sửa khối

**When:**
- `sha256` của khối khác với manifest.

**Then:**
- Không ghi đè và không gỡ. Báo xung đột kèm đường dẫn, như với tệp người dùng đã sửa (D11 của adapter).

### Scenario: Marker hỏng

**When:**
- Thiếu marker, marker lặp, marker `end` đứng trước `begin`, hoặc dòng marker có thêm ký tự.

**Then:**
- Không ghi gì. Báo số dòng của marker hỏng. Không đoán khối kết thúc ở đâu (giống Rule Standard C3).

### Scenario: Gỡ adapter

**When:**
- Người dùng gỡ adapter khỏi một project hay scope đã có khối.

**Then:**
- Khối còn đúng `sha256` thì bị xóa cùng hai marker và dòng trống adapter đã thêm. Mọi byte khác giữ nguyên.
- `AGENTS.md` do adapter tạo mà sau khi gỡ khối không còn gì thì bị xóa. Có nội dung khác thì giữ.
- Khối đã bị sửa thì giữ nguyên và báo.

### Scenario: Skill đọc rule gặp khối (D7)

**When:**
- `rule-discovery`, `rule-audit`, `context-audit` hoặc `project-bootstrap` đọc một `AGENTS.md` có khối nguyên tắc.

**Then:**
- Không ghi dòng nào trong khối thành rule của project. Có thể nói "có khối nguyên tắc của Foundation".
- Một commit chỉ đổi nội dung trong khối không làm project context bị cũ.

## Nội dung khối (D2, D5, D9)

### Scenario: Dựng khối

**When:**
- Script dựng khối từ `core/policies/safety-policies.md` và `core/policies/working-principles.md`.

**Then:**
- Mỗi dòng của khối là câu quy tắc của đúng một mã (P1–P4, W1…Wn) và mang mã đó. Không có câu nào được viết tay trong adapter.
- Khối không vượt ngân sách dòng mà `design.md` chốt. Vượt thì script báo lỗi, không cắt bớt.
- Có test cho cả đường thành công và đường thất bại (thiếu mã, câu quy tắc rỗng, vượt ngân sách).

### Scenario: Mức sàn khi không có extension

**When:**
- Khối có mặt và project không có rule về mức tự chủ.

**Then:**
- Agent hỏi trước mọi việc thuộc P3 và P4. Với các việc khác, agent theo quy tắc của project về lúc nào cần hỏi; không có quy tắc đó thì làm như agent mặc định.

### Scenario: Extension đặt mức tự chủ

**When:**
- `AGENTS.md` của project tham chiếu một rule record về mức tự chủ từ extension.

**Then:**
- Agent theo record đó cho các việc ngoài P3 và P4. Record không gỡ được mức sàn: việc thuộc P3 và P4 vẫn phải hỏi.

## B9 trong skill (D4)

### Scenario: Tạo skill mới

**When:**
- `skill-creator` tạo một skill có bước ghi, chạy, cài hay gửi.

**Then:**
- Bản nháp có bước đọc trạng thái trước lần ghi đầu tiên, bước kiểm chứng cuối nêu bằng chứng, và điều kiện dừng và hỏi.
- Skill tạo thứ mới có bước tìm thứ có sẵn trước khi tạo.

### Scenario: Audit thư viện skill

**When:**
- `skill-audit` chạy trên `skills/` và các pack.

**Then:**
- Với mỗi skill, báo từng phần của B9: có (kèm số dòng), thiếu, hoặc không áp dụng (skill chỉ đọc). Skill Adopt giữ nguyên thì báo "miễn (Adopt, B3)".
- Không sửa skill nào.

## Cài trên máy mới (Phase 7, phụ thuộc P1 của tool manager)

### Scenario: Cài theo profile

**When:**
- Người dùng chạy script cài theo profile trên máy chưa có gì của Foundation.

**Then:**
- In kế hoạch trước: skill nào, toolset nào (kèm những gì mỗi tool gửi đi, theo `tools.py plan`), khối nguyên tắc cho scope nào và ở đường dẫn nào.
- Hỏi đồng ý riêng cho từng phần: skill, toolset, khối. Từ chối một phần thì các phần khác vẫn chạy.
- Một phần thất bại thì dừng và báo; phần đã cài xong giữ nguyên, được ghi trong manifest của nó và gỡ được.
- Cuối cùng chạy `adapter.sh check` và `tools.py doctor`, rồi in kết quả.
