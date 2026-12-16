# Proposal: Working principles theo bản cài

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 6, cổng **AI Agent**: "Agent hiểu mục tiêu, tìm được nguồn chính thức, tuân thủ rules, tự kiểm chứng được và dùng context hiệu quả"; 17 nguyên tắc kỹ thuật, 11 quy tắc vàng, anti-pattern "uncontrolled agent autonomy". Mục 5, Core Objectives: "Hạn chế context overhead, duplication và over-engineering", "Đảm bảo tính tương thích giữa nhiều coding agent". Mục 2, Layer 1 (policies) và Layer 3 (preferences). |
| Đầu vào | Văn bản "Do smart thing" người duy trì đưa trong phiên 2026-12-16 (do một AI khác viết, chỉ là tham khảo, tóm tắt ở mục 1). [Do Smart Things](../../guides/do-smart-things.md) (chờ duyệt). [Safety Policies](../../../core/policies/safety-policies.md), [Skill Standard](../../../core/standards/skill-standard.md), [Rule Standard](../../../core/standards/rule-standard.md) C1, [ranh giới Core và Extension](../../architecture/core-vs-extension-boundary.md), [chiến lược đa agent](../../architecture/cross-agent-compatibility.md) (D2, D6, D10, D11), [design tool manager](../prompt-base-lessons/design.md). |
| Quy mô | Large. Lúc này có `proposal.md`, `specs.md`, `tasks.md`. `design.md` viết sau khi người duy trì trả lời các câu hỏi ở cuối (giống [prompt-base-lessons](../prompt-base-lessons/design.md)). |
| Trạng thái | Bước 15 trong bảng Lộ trình của [AGENTS.md](../../../AGENTS.md). **Đã duyệt** (người duy trì, 2026-12-16): thêm bước này, mọi quyết định D1–D11, và câu hỏi 1–5. `specs.md` và `tasks.md` cũng đã duyệt (2026-12-16). |

## Problem

Một máy mới tải Foundation về và cài. Hiện nay có hai đường cài:

| Thứ được cài | Lệnh | Cái gì sang được máy hay project đích |
| --- | --- | --- |
| Skill | `adapters/adapter.sh install` | Chỉ thư mục skill (B8: tự chứa, không trỏ ra ngoài) |
| Tool | `scripts/tools/tools.py` (P0 có `doctor`; P1 `install` chưa làm) | Tool, launcher, manifest |
| Triết lý làm việc | **Không có** | Không có gì |

Mọi nguyên tắc về cách agent làm việc đang nằm ở chỗ **không được cài**: `docs/VISION.md`, `AGENTS.md` của repository này, `core/policies/`. Adapter chỉ cài skill. Nó không sửa `AGENTS.md` của project đích (D10), không nối file quy tắc toàn cục khi cài ở scope `personal` (D6), và không đụng hooks hay settings (D2). Hệ quả:

- **Safety Policies P1–P4 cũng không sang được.** Không skill nào trỏ tới `safety-policies.md`. Chỉ một skill ghi nhãn "(P1, P3)" ([knowledge-extraction](../../../skills/knowledge-extraction/SKILL.md)); ở project đích nhãn đó không trỏ tới đâu. Mục "How a skill uses these policies" cho phép skill "link to this file", điều mà B8 cấm.
- **Giữa hai lần nạp skill, agent không có nguyên tắc nào của Foundation.** Skill chỉ được nạp khi `description` khớp yêu cầu.
- **Đã thấy lỗi ở project đích mà nguyên tắc sẽ chặn.** Báo cáo [dev-pr-note 0.1.0](../../../evals/reports/developer-profile/dev-pr-note/2026-12-14-v0.1.0-full.md): agent in nội dung một tệp giống tệp bí mật (P4), và đưa lệnh bên trong target của `Makefile` thay vì `make test` (không xem trạng thái trước khi trả lời). Bằng chứng đầy đủ hơn cần gom ở Phase 0 (R3).

[Do Smart Things](../../guides/do-smart-things.md) đã nói cách **người duy trì chọn việc** trong repository này. Proposal này lo nửa kia: cách **agent đã cài** làm việc ở project của người dùng. Hai phần dùng chung thước đo của guide: số lần agent làm đúng một việc khó mà người dùng không phải nhắc lại.

## Goal

Sau khi cài trên một máy mới, ba thứ đều có mặt và kiểm được: skill, tool, và working principles. Working principles đi theo ba kênh, mỗi kênh cho một loại nguyên tắc:

1. **Trong từng skill** (luôn đi theo bản cài): một quy tắc mới trong Skill Standard (B9) buộc skill thể hiện nguyên tắc bằng bước cụ thể.
2. **Một khối nguyên tắc ngắn trong file quy tắc agent luôn nạp** (chỉ khi người dùng chọn): adapter ghi giữa marker, theo dõi trong manifest, gỡ an toàn.
3. **Mức tự chủ trong extension** (tùy người): base chỉ đặt mức sàn.

## Success

- Trên một máy sạch, cài cho một agent `supported` với tùy chọn khối nguyên tắc: skill có mặt, khối có mặt trong đúng file quy tắc của scope đã chọn, và một phiên mới cho thấy agent đã đọc khối (smoke check có dấu kiểm, như D13 của adapter). Tool có mặt khi P1 của tool manager xong (Phase 7).
- Cài mặc định, không chọn khối: không file quy tắc nào bị đụng (D10 giữ nguyên).
- Gỡ: khối bị xóa chỉ khi nó còn đúng như lúc cài. Khối người dùng đã sửa được giữ lại và báo xung đột.
- Mỗi dòng trong khối có ít nhất một ca eval cho thấy chạy có khối thì đạt còn không có khối thì trượt. Dòng nào không tạo khác biệt đo được thì bỏ, vì khối được nạp trong mọi phiên.
- `skill-audit` báo được skill nào trong base thiếu phần B9. Sau Phase 6, không còn skill base nào thiếu (trừ skill Adopt giữ nguyên, xem D4).

## Non-goals

- Không tạo skill `do-smart-thing`. Skill chỉ được nạp khi `description` khớp, nên một skill triết lý gần như không bao giờ chạy.
- Không dùng hooks, settings hay quyền của agent (D2 của adapter giữ nguyên).
- Không sửa VISION. Nếu người duy trì muốn đưa câu khẩu hiệu vào VISION, người duy trì tự làm (quy tắc 1).
- Không đặt mức tự chủ mặc định trong base ngoài mức sàn (D5).
- Không đổi thiết kế tool manager (D6).
- Không viết lại mọi skill trong một lượt. Sửa từng skill bằng `skill-improvement`, mỗi lần có eval (Phase 6).

## 1. Phân loại các nguyên tắc trong văn bản đầu vào

| Nguyên tắc | Đã có ở | Thuộc | Kênh |
| --- | --- | --- | --- |
| Hiểu ý định, không chỉ câu lệnh | Quy tắc vàng 1 | Base | Khối |
| Xem xét trạng thái trước khi hành động | Quy tắc vàng 1, 3; P3 | Base | B9 và khối |
| Ưu tiên cách đơn giản, tránh over-engineering | KISS, YAGNI, quy tắc vàng 8 | Base | Khối |
| Dùng lại cái có sẵn trước khi tạo mới | Adopt → Adapt → Build | Base | B9 (skill tạo mới) và khối |
| Chỉ nạp context và skill cần thiết | Progressive Disclosure, A3 | Base | B9 (A3 đã có) và khối |
| Kiểm chứng trước khi báo xong | Quy tắc vàng 6 | Base | B9 và khối |
| Hỏi khi rủi ro cao | P3, P4 | Base (`core/policies/`) | Khối |
| Không đánh đổi tính đúng, bảo mật | P1–P4, Secure by Design | Base | Khối |
| Tự quyết việc ít rủi ro, đảo ngược được | Mâu thuẫn với "uncontrolled agent autonomy" | **Extension** ([ranh giới](../../architecture/core-vs-extension-boundary.md) §3: "bao nhiêu câu hỏi phải hỏi") | Extension |

## Decisions

Mọi dòng dưới đây **đã duyệt** (người duy trì, 2026-12-16).

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | **Ba kênh** như ở Goal. Không kênh nào đủ một mình: B9 chỉ có hiệu lực khi skill được nạp; khối luôn được nạp nhưng tốn context trong mọi phiên và người dùng có thể từ chối; mức tự chủ khác nhau theo người. | VISION mục 2 (Layer 1 và Layer 3); ranh giới Core và Extension. |
| D2 | **Một nguồn.** Nguyên tắc làm việc phổ quát nằm trong `core/policies/working-principles.md` với mã W1…Wn, mỗi mã gồm một câu quy tắc và lý do. P1–P4 vẫn ở `safety-policies.md`. Khối được **script dựng ra** từ các câu quy tắc của P và W, không chép tay. Cách trích ra do `design.md` chốt. | AGENTS.md quy tắc 9; VISION mục 6 "Không sao chép kiến thức giữa các tài liệu". |
| D3 | **Đã duyệt** (người duy trì, 2026-12-16). **Khối do adapter ghi, chỉ khi người dùng chọn rõ** (một tùy chọn riêng; `--yes` không bao gồm nó). Trước khi ghi, hiện đường dẫn, toàn bộ nội dung khối và diff, rồi hỏi. Ghi giữa marker `<!-- working-principles begin -->` / `<!-- working-principles end -->`, lưu `sha256` vào manifest. Scope `project`: `AGENTS.md` của project (tạo mới với chỉ một khối nếu chưa có). Scope `personal`: file quy tắc toàn cục của agent, đường dẫn khai trong `adapters/agents/<agent>.env` sau research R1. | Adapter đã có manifest và luật gỡ an toàn (D11). Tùy chọn riêng giữ D10 cho cài mặc định. **Đảo một phần D10 và D6 của [cross-agent-adapters](../cross-agent-adapters/proposal.md)**; người duy trì đã chọn (câu hỏi 2), và hai quyết định đó đã ghi ngoại lệ. |
| D4 | **B9 trong Skill Standard, Part B.** Một skill có bước ghi, chạy, cài hay gửi phải có: (a) bước đọc trạng thái hiện tại trước lần ghi đầu tiên; (b) bước kiểm chứng cuối, nêu bằng chứng phải đưa ra; (c) điều kiện dừng và hỏi cho bước không đảo ngược được hoặc ra ngoài workspace. Skill tạo thứ mới phải tìm thứ có sẵn trước. Skill Adopt giữ nguyên theo ngoại lệ B3 được miễn, vì sửa thư mục sẽ phá checksum. | Cổng AI Agent của VISION mục 6 ("tự kiểm chứng được"). Kiểm được bằng cách đọc `SKILL.md`, nên `skill-audit` tự động hóa được. |
| D5 | **Mức tự chủ thuộc extension.** Khối chỉ đặt mức sàn: hỏi trước mọi việc thuộc P3 và P4; ngoài các việc đó thì theo quy tắc của project hay của người dùng về lúc nào cần hỏi. Extension đặt mức tự chủ bằng một rule record (theo Rule Standard) mà project tham chiếu. `examples/developer-profile/` có thêm một record mẫu. Không thêm cơ chế mới. | Ranh giới §3 và §4 ("hỏi ít nhất 3 câu trước khi làm" là extension). VISION: "uncontrolled agent autonomy" là anti-pattern. |
| D6 | **Tool manager không đổi.** Thiết kế đã thể hiện các nguyên tắc: `plan` trước khi cài, đồng ý một lần, kiểm lại sau khi cài, hoàn tác khi thất bại, telemetry tắt. Skill vẫn khai capability chứ không khai tên tool (catalog). Ở project, khối chỉ nhắc P2: thiếu tool thì báo người dùng capability nào thiếu, không tự cài. | Tránh chồng lấn với [prompt-base-lessons](../prompt-base-lessons/design.md). |
| D7 | **Khối là quy tắc của Foundation, không phải quy tắc của project.** Bổ sung Rule Standard C1: khối `working-principles` là khối được khai báo có nội dung. `rule-discovery`, `rule-audit`, `context-audit` và `project-bootstrap` không ghi các dòng của nó thành rule của project; một thay đổi chỉ nằm trong khối không làm project context bị cũ (như các pointer block). | Nếu không, `rule-discovery` sẽ ghi P1–P4 thành rule của từng project. |
| D8 | **Một scope mỗi lần.** Khối có ở cả `personal` và `project` của cùng một agent thì `adapter.sh check --measure` báo `WARN` (giống cảnh báo trùng tên skill), vì agent sẽ nạp khối hai lần. | Design tool manager mục 8. |
| D9 | **Đo trước khi giữ.** Mỗi dòng của khối có ca eval A/B (có khối và không có khối). Người duy trì chạy eval. Dòng nào không tạo khác biệt thì bỏ. Ngân sách số dòng của khối do `design.md` chốt sau khi đo. **Bổ sung 2026-12-16** (người duy trì duyệt sửa theo review F15): so có khối với không khối chỉ đo cả khối; trước khi giữ hay bỏ một dòng, so thêm khối đủ với khối thiếu đúng dòng đó trên các ca của dòng ([cases.md](../../../evals/workflows/working-principles/cases.md)). | Guide Do Smart Things: "ta có thể bỏ bớt phần nào mà kết quả vẫn giữ nguyên?". |
| D10 | **Tên gọi.** Dùng "working principles" (nguyên tắc làm việc) cho phần chạy ở project đích. "Do Smart Things" vẫn là tên guide cho phần phát triển repository. | Tránh hai tài liệu cùng tên mà nói hai việc khác nhau. |
| D11 | **Mỗi lần một phase**, dừng chờ duyệt sau mỗi phase. Research do người duy trì hoặc agent được giao làm, gom trong một lượt. | AGENTS.md quy tắc 4. |

## Rủi ro

- **Claude Code:** việc nạp `AGENTS.md` qua `@AGENTS.md` chưa xác minh bằng smoke test cô lập; đã thấy chạy được một lần ngày 2026-12-13 ([bảng tương thích](../../architecture/cross-agent-compatibility.md#21-giới-hạn-quan-sát-khi-dùng-skill)). Khối ở scope `project` có thể không có hiệu lực trên Claude Code cho tới khi xác minh.
- **Codex CLI** chỉ đưa tên skill cho model, không đưa `description`. Đây là lý do khối quan trọng hơn trên Codex, vì skill ít khi tự được nạp.
- **Khối tốn context ở mọi phiên.** D9 giữ khối ngắn bằng số đo, không bằng cảm tính.

## Câu hỏi cho người duy trì

1. ~~Thêm bước 15 vào bảng Lộ trình của AGENTS.md cho OpenSpec này?~~ Đã thêm (người duy trì, 2026-12-16). Theo [ROADMAP](../../ROADMAP.md) §5 nguyên tắc 1 (đóng việc dở trước khi mở việc mới), bước 14 và M1.1–M1.4 vẫn đang mở.
2. ~~D3: cho adapter ghi khối khi người dùng chọn rõ, hay chỉ in khối để người dùng tự dán?~~ **Cho adapter ghi** (người duy trì, 2026-12-16).
3. ~~Khối có gồm P1–P4 không?~~ **Có** (người duy trì, 2026-12-16). Đây là đường duy nhất để Safety Policies sang được project đích, và nhãn "(P1, P3)" trong skill sẽ trỏ được tới thứ có thật.
4. ~~Có cần một lệnh cài gộp theo profile (skill + toolset + khối) không?~~ **Có, làm ở Phase 7**, sau khi `tools.py install` (P1) xong (người duy trì, 2026-12-16). Theo AGENTS.md quy tắc 9, chuỗi lệnh cài phải nằm trong script chứ không nằm trong README, nên một script cài theo profile là chỗ đúng cho thứ tự các lệnh đó.
5. ~~`core/policies/working-principles.md` (W1…Wn) có thuộc `core/policies/` không?~~ **Có** (người duy trì, 2026-12-16); câu hỏi 1 của ranh giới được mở rộng ở Phase 1. Ranh giới §1 dành `core/policies/` cho "quy tắc an toàn". Đề xuất: mở rộng câu hỏi 1 của ranh giới thành "quy tắc an toàn **hoặc nguyên tắc làm việc** áp cho mọi người, mọi agent", vì các W đều qua được câu hỏi 3 (đúng cho mọi người dùng, mọi lĩnh vực, mọi agent).
