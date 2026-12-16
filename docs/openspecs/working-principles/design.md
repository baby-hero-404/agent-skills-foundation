# Design: khối working-principles trong adapter

| | |
| --- | --- |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-16; cùng Phase 3). Người duy trì giao cho agent tự chọn mặc định thay vì grill (2026-12-16). Mỗi nhánh dưới đây ghi lựa chọn và lý do. Đã implement cùng Phase 3. |
| Phục vụ | [VISION](../../VISION.md) mục 5 (tương thích nhiều agent; hạn chế context overhead) và mục 6 (cổng AI Agent). D2, D3, D8, D9 của [proposal.md](proposal.md#decisions); các scenario "Khối nguyên tắc" và "Nội dung khối" của [specs.md](specs.md). |
| Đầu vào | [R1](../../research/rule-file-loading.md) (file quy tắc từng agent), [R3](../../research/working-principles-evidence.md) (bằng chứng cho ca A/B), [chiến lược đa agent](../../architecture/cross-agent-compatibility.md) (D2, D10, D11). |

## 1. Các nhánh

| Nhánh | Chọn | Lý do |
| --- | --- | --- |
| Tên tùy chọn | `adapter.sh install --principles`. `--yes` chỉ trả lời câu hỏi xác nhận khi đi cùng `--principles`; `--yes` một mình không bao giờ ghi khối | Đúng D3: chọn rõ. Vẫn chạy được không tương tác (script cài theo profile ở Phase 7 hỏi riêng rồi truyền cờ) |
| Nơi dựng khối | `adapters/lib/principles.py`, chỉ dùng thư viện chuẩn. `principles.py build` in khối; `manifest.py` import cùng module | Một nguồn (quy tắc 9 của AGENTS.md). Ca A/B dùng đúng lệnh `build` để dựng nhánh có khối, và `build --omit <mã>` để dựng nhánh thiếu một dòng (F15); adapter không bao giờ dùng `--omit` |
| Trích câu quy tắc | Dòng đầu tiên bắt đầu bằng `**Rule:** ` trong mỗi mục `## P<n>.` hoặc `## W<n>.`, đọc `safety-policies.md` rồi `working-principles.md` trong `core/policies/`. Thiếu dòng, câu rỗng, câu quá 200 ký tự, mã trùng: lỗi, không dựng | D2. Lỗi sớm (Fail Fast) thay vì cắt bớt |
| Dạng khối | Marker mở, `## Working principles`, một dòng ghi chú "If you edit this block, the adapter no longer updates or removes it.", mỗi mã một dòng `- <mã>. <câu>`, marker đóng | Người đọc `AGENTS.md` biết khối từ đâu và sửa thì sao. Không có link về Foundation vì project đích không có `core/` |
| Ngân sách | Tối đa 20 dòng giữa hai marker; hiện là 12 (P1–P4, W1–W6). Vượt thì `build` báo lỗi | Xa dưới giới hạn của cả ba agent ([R1](../../research/rule-file-loading.md#2-hệ-quả-cho-d3)). Con số thật sẽ do ca A/B quyết (D9) |
| Đường dẫn | Khai trong `adapters/agents/<agent>.env` (`PRINCIPLES_*`). Project: `AGENTS.md` cho cả ba agent. Personal: Claude Code `~/.claude/rules/working-principles.md` (tệp riêng), Codex `~/.codex/AGENTS.md`, Antigravity `~/.gemini/AGENTS.md` | R1. Tệp riêng cho Claude Code để không sửa `~/.claude/CLAUDE.md` của người dùng |
| Tệp làm mất hiệu lực | Codex: có `AGENTS.override.md` cạnh tệp đích thì từ chối | R1: Codex bỏ qua `AGENTS.md` khi có tệp override |
| Thư mục cấu hình khác mặc định | `CLAUDE_CONFIG_DIR` hoặc `CODEX_HOME` trỏ nơi khác: từ chối ở scope personal | R1. Bản đầu chỉ hỗ trợ đường dẫn mặc định; không đoán |
| Manifest | Mục `kind: block`, khóa là đường dẫn tệp. Ghi `sha256` của khối, `owner`, `adapters`, `created_file` (adapter tạo tệp), `prefix` (chuỗi adapter thêm giữa cuối tệp cũ và khối: rỗng, một hoặc hai ký tự xuống dòng). Mục ghi trước bản sửa F14 có `separator` thay cho `prefix`; gỡ vẫn đọc được. Phiên bản manifest giữ 1 | Dùng lại luật sở hữu và gỡ an toàn của D11 |
| Chèn | Đọc và hash tệp theo bytes, không theo text mode (text mode đổi CRLF thành LF). Thêm khối ở cuối tệp, theo kiểu xuống dòng của tệp (CRLF hoặc LF). Tệp chưa kết thúc bằng dòng trống thì thêm dòng trống; tệp không có ký tự xuống dòng cuối thì thêm cả ký tự đó. Ghi đúng chuỗi đã thêm vào `prefix` (review tĩnh 2026-12-16, F14) | Gỡ trả lại tệp đúng từng byte |
| Khối đã có | Đúng như manifest và giống khối mới: dùng lại. Đúng như manifest nhưng khác khối mới: thay, có diff. Khác manifest: bỏ qua và cảnh báo. Không có trong manifest mà giống hệt khối mới: nhận là của người dùng (`adopt_user`). Không có trong manifest và khác: bỏ qua và cảnh báo | Specs: cập nhật, khối đã bị sửa. Không bao giờ ghi đè chữ của người dùng |
| Trước khi ghi | Hiện toàn bộ khối và diff. Trong lock, so `sha256` cả tệp với lúc lập kế hoạch; khác thì không ghi gì. Ghi bằng tệp tạm cùng thư mục rồi đổi tên | Rule Standard C3: "unchanged since the draft, replaced at once" |
| Từ chối | Tệp đích là symlink, thư mục cha thoát ra ngoài gốc, marker hỏng (thiếu, lặp, ngược, dòng marker có thêm ký tự), tệp không phải UTF-8, tệp trộn CRLF và LF. Từ chối trước mọi thay đổi, kể cả skill | Rule Standard C1, C3. Người dùng đã chọn khối, nên cài dở dang sẽ gây bất ngờ |
| `check` | Mục `block` báo `OK` hoặc `FAIL` như các mục khác. `--measure` in `WARN` khi cùng agent có khối ở project và ở personal | D8 |
| Gỡ | Xóa khối và `prefix`: khối vẫn ở cuối tệp thì tệp trở lại đúng từng byte như trước khi cài. Có text sau khối thì chỉ xóa dòng trống phân cách, để không nối hai dòng. Tệp do adapter tạo mà không còn gì thì xóa tệp và thư mục rỗng. Agent khác còn dùng khối thì chỉ tách agent ra | D11 |
| Ca A/B | `evals/workflows/working-principles/cases.md`, mỗi ca hai nhánh: có khối trong `AGENTS.md` và không có. Không cài skill nào ở cả hai nhánh | Khối hoạt động giữa các lần nạp skill, nên đo khi không có skill. `evals/workflows/` là nơi cho ca không thuộc một skill |

## 2. Chưa làm, và giới hạn

- **Smoke test** trên agent thật chưa chạy (người duy trì chạy, [tasks.md](tasks.md#phase-3-khối-nguyên-tắc-trong-adapter)).
- **Claude Code, project có `CLAUDE.md` riêng** không import `AGENTS.md`: khối nằm trong `AGENTS.md` nhưng Claude Code không nạp. Adapter đã cảnh báo "Add manually: @AGENTS.md" như trước; không tự sửa `CLAUDE.md` của người dùng.
- **Tệp trộn CRLF và LF**: adapter từ chối và không ghi gì; người dùng thống nhất kiểu xuống dòng trước. Tệp chỉ dùng CRLF hoặc chỉ dùng LF thì đã được xử lý (mục 1, dòng Chèn và Gỡ; review F14).
- **Token của khối** không được đo trong `check --measure`. Khối 12 dòng khoảng 400 token (ký tự / 4). Thêm phép đo khi có agent công bố ngân sách cho file quy tắc.
