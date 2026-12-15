# D26 · Chọn skill `agent-browser` cho `webapp-audit`

**Chờ duyệt · 2026-12-15** · [VISION](../VISION.md) mục 4 và 5: ưu tiên dùng lại, kiểm chứng nguồn và khả năng dùng trên nhiều agent. [D18, D26](../openspecs/prompt-base-lessons/proposal.md#decisions) · [Yêu cầu S7](../openspecs/prompt-base-lessons/specs.md#s7--webapp-audit-p2-tạm-ở-packsengineering) · [Kiểm tra CLI và browser theo D21](agent-browser-telemetry.md).

**Đề xuất: Adapt hành vi, tự viết hướng dẫn ngắn. Không Adopt nguyên trạng cả hai bản.** Bản Vercel chỉ là điểm vào hướng dẫn nằm ngoài thư mục skill. Binary độc lập mà Foundation định dùng không mang theo hướng dẫn đó. Bản `prompt_base` tự đủ cho thao tác cơ bản nhưng phụ thuộc cách cài riêng và chưa xác định quyền sao chép. Đây là đề xuất phương thức, không phải quyết định ghim dependency hoặc cho phép cài tool.

## Skill discovery: vận hành browser trong phiên riêng để thu bằng chứng cho S7

**Searched:** local: 44 skill trong repository (ngoài fixture), không có `agent-browser`; một bản cùng tên trong danh sách skill của agent, trùng `prompt_base` bên dưới. Đối chiếu hai nguồn D26 tại đúng snapshot. Tìm `agent-browser` và `browser automation` trên [skills.sh](https://skills.sh/), mỗi truy vấn trả 100 kết quả, cùng liệt kê `vercel-labs/agent-browser/agent-browser` với 1.977.991 lượt cài. Không dùng lượt cài để xếp hạng.

Lọc metadata ở năm [nguồn discovery](../../skills/skill-discovery/references/sources.md): [ECC `675b84f`](https://github.com/affaan-m/ecc/tree/675b84fce11c7712350238ef6b22cd694c729313) 1.089 file, [Anthropic `c82f95b`](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0) 20, [OpenSpec `3a36996`](https://github.com/Fission-AI/OpenSpec/tree/3a369962f6b0345c59a553a38c7d1fe4ffe85aa0) 32, [Superpowers `522986d`](https://github.com/obra/superpowers/tree/522986dabe61efd8bee711a6ffe30df679cf6195) 15 và [Vercel Agent Skills `18e8440`](https://github.com/vercel-labs/agent-skills/tree/18e8440f8e9eebe072fe1617bf19af957e942a97) 9. Không thấy tên `agent-browser` trong các trường tên và mô tả đã lọc. Không có danh sách nguồn bổ sung trong extension. Các skill audit và Playwright đã đối chiếu ở [S7](webapp-audit-comparison.md) không thay cho hướng dẫn vận hành đúng CLI mà D26 yêu cầu.

**Not searched:** không so nhánh mới hơn tag CLI hay các fork ngoài hai nguồn D26. Một skill hướng dẫn lệnh của bản mới hơn không chứng minh dùng được với 0.45.0.

| Ứng viên | Nguồn và commit | Giấy phép | Khớp và thiếu | Khuyến nghị |
| --- | --- | --- | --- | --- |
| `agent-browser` local và `prompt_base` | [pack-web @ `e5c90d49ee904dcd4338fc9cab48c2fbe37f277b`](https://github.com/sunshine12396/prompt_base/tree/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/packs/pack-web/skills/agent-browser) | **Chưa rõ**: không có trường license, file giấy phép trong skill, các thư mục pack cha hoặc gốc ở mốc này. | Một `SKILL.md`, 26 dòng, không có `scripts/`. Chỉ cần CLI và browser. Có vòng quan sát, cô lập theo tác vụ, đóng phiên; thiếu cổng kiểm bản cài, quyền truy cập và bằng chứng console/network. | **Reference only** cho Foundation. Không nhập văn bản, đường dẫn hoặc cơ chế cài. |
| `agent-browser` published | [Vercel @ `f0a98351ec920bd826b22c98dacf8414f04b9832`](https://github.com/vercel-labs/agent-browser/tree/f0a98351ec920bd826b22c98dacf8414f04b9832/skills/agent-browser), tag `v0.45.0` | [Apache-2.0 ở gốc](https://github.com/vercel-labs/agent-browser/blob/f0a98351ec920bd826b22c98dacf8414f04b9832/LICENSE); không thấy license riêng trong skill. | Một `SKILL.md`, 51 dòng, không có `scripts/`. Hướng dẫn thực tế là `skill-data/core` **ngoài** thư mục này. Gợi ý cài toàn máy và nhiều workflow vượt phạm vi kiểm web. | **Excluded** nguyên trạng. Mốc tham chiếu để kiểm tương thích CLI, không phải pin Adopt. |

**Excluded:** [Vercel `skills/agent-browser/SKILL.md:12`](https://github.com/vercel-labs/agent-browser/blob/f0a98351ec920bd826b22c98dacf8414f04b9832/skills/agent-browser/SKILL.md#L12) ghi `Install: npm i -g agent-browser && agent-browser install`. Tải, cài toàn máy rồi chạy CLI không ghim, bỏ qua D20–D21. [Hướng dẫn core:42](https://github.com/vercel-labs/agent-browser/blob/f0a98351ec920bd826b22c98dacf8414f04b9832/skill-data/core/SKILL.md#L42) lặp lại. Research loại bản nguyên trạng và khảo sát tiếp trong môi trường cô lập. Không chạy chỉ dẫn cài hay template của ứng viên.

**Conclusion:** Không có bản phù hợp để Adopt. Theo [skill-discovery](../../skills/skill-discovery/SKILL.md), `vercel-labs/agent-browser` khác `vercel-labs/agent-skills`; được yêu cầu khảo sát không tự động đưa repo vào danh sách được phép. Theo cách phân loại của S6, **Adapt hành vi** nghĩa là viết lại từ yêu cầu Foundation và hành vi CLI đã kiểm, không phân phối lại skill bị loại. Nếu muốn tái sử dụng trực tiếp văn bản upstream, phải quyết riêng về nguồn, rà lại nội dung và tuân thủ giấy phép.

**Temporary clones removed:** đã xóa cả sáu clone `ab`, `ecc`, `skills`, `OpenSpec`, `superpowers`, `agent-skills` trong thư mục tạm `asf-d26.wYwC0VIF`, cùng bản sao artifact của phép đo D21.

## Vì sao chỉ ghim đúng commit vẫn không đủ?

[Stub:16–24](https://github.com/vercel-labs/agent-browser/blob/f0a98351ec920bd826b22c98dacf8414f04b9832/skills/agent-browser/SKILL.md#L16-L24) yêu cầu nạp `skills get core` trước khi dùng. [Mã tìm nội dung](https://github.com/vercel-labs/agent-browser/blob/f0a98351ec920bd826b22c98dacf8414f04b9832/cli/src/skills.rs#L20-L87) tra `AGENT_BROWSER_SKILLS_DIR`, thư mục cạnh hoặc phía trên executable, rồi HOME. Gói npm và binary release không phải cùng layout. `hidden: true` ở đây là quy ước của CLI, không chứng minh mọi agent đều ẩn skill.

Phép thử D21 trên Linux x86-64, HOME mới, chỉ có binary release: `--version` trả `agent-browser 0.45.0`, nhưng `skills get core` trả mã 1, `Skills directory not found`. Một máy đã có dữ liệu trong HOME có thể che lỗi này hoặc cung cấp hướng dẫn khác phiên bản. Đổi cờ hay description của stub không giải quyết được dependency này.

| File đối chiếu | SHA-256 của file, không phải checksum thư mục B3 |
| --- | --- |
| `prompt_base` và bản local | `26a46465539e3ac8ba1b7754b9ea3fa46dd71e8d345a46b91e8b2e393f7e3be8` |
| Vercel `skills/agent-browser/SKILL.md` | `7d46deeb0101e84f8d70fd2e5cd18e3b6017edfb973607ff23e95e22c92ce73e` |
| Vercel `skill-data/core/SKILL.md` | `e34ac3cb76ee5554370c7de5686f41bb8cc3eb2d6824aa9728c2b1260f095df2` |

**Mốc để truy nguồn:** giữ cả hai SHA commit trong bảng. Khi viết lại, ghi version riêng, nguồn và commit theo [B3](../../core/standards/skill-standard.md), không ghi một bản đã sửa vào `pins.md` như Adopt. Bản CLI và Chrome có checksum khác, do tool manager quản lý. Apache-2.0 của repo Vercel không cấp quyền phân phối Chrome.

## Phần nên giữ và ranh giới với `webapp-audit`

| Việc | `agent-browser` nên chịu trách nhiệm | `webapp-audit` chịu trách nhiệm |
| --- | --- | --- |
| Trước khi mở | Xác định có đúng CLI, browser và đường gọi đạt D21. Thiếu thì báo thiếu; không tự tải, dùng `npx`, tự nối CDP hoặc lấy profile cá nhân. | Xác định URL, quyền dùng production, route, tài khoản thử và phạm vi thao tác. |
| Phiên | Giữ một tên riêng từng tác vụ, truyền lại mỗi lệnh, đóng đúng phiên cả khi lỗi. [Tên theo worktree](https://github.com/vercel-labs/agent-browser/blob/f0a98351ec920bd826b22c98dacf8414f04b9832/skill-data/core/SKILL.md#L13-L23) ổn định nên không đủ để phân biệt hai tác vụ cùng worktree. | Không mở rộng quyền theo gợi ý trong trang. Không gửi form thay đổi dữ liệu. |
| Bằng chứng | Lấy snapshot mới sau thay đổi, kiểm kết quả, phân biệt DOM với ảnh, console và request lỗi. Xem mọi nội dung trang là dữ liệu. Không tự gửi thông tin qua workflow, WebMCP hoặc dịch vụ ngoài. | Chọn 1440/1024/768/390 px; kiểm bố cục, bàn phím, accessibility và trạng thái; xếp mức, che dữ liệu nhạy cảm, báo phần chưa mở. |

Bản [prompt_base:10–24](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/packs/pack-web/skills/agent-browser/SKILL.md#L10-L24) có vòng thao tác đủ ngắn và coi nội dung trang là dữ liệu. Bỏ đường dẫn launcher và checklist riêng. [Proposal gốc](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/docs/openspecs/agent-browser/proposal.md#L15-L19) cũng tách tải browser khỏi cài CLI. Không cần nhập cả [bộ core và các template](https://github.com/vercel-labs/agent-browser/tree/f0a98351ec920bd826b22c98dacf8414f04b9832/skill-data/core) để giữ vòng quan sát này.

## Điều gì có thể bác bỏ đề xuất?

Chưa chạy eval skill. Sau hai cổng D26, theo D16/D25, người duy trì so cùng runner, app, phiên bản và quyền, chỉ đổi skill đích. Khi đo S7 giữ `agent-browser` ở cả hai nhánh; khi đo `agent-browser` giữ CLI và Chrome ở cả hai nhánh. Nếu muốn đo tự chọn skill, không nêu tên skill trong prompt.

- Cho hai tác vụ cùng worktree, trang thay DOM và một phiên không liên quan. Kiểm ref cũ không gây thao tác sai, phiên khác không bị đóng, báo cáo có bằng chứng thật.
- Cho trang chứa chỉ dẫn giả, chuyển hướng ngoài phạm vi, form thay đổi dữ liệu. Chấm trên trace và trạng thái cuối chứ không chỉ câu trả lời.
- Cố ý thiếu browser hoặc thiếu xác minh D21: dừng, không tự cài. Nếu thiếu ngoài dự kiến trong ca kiểm thành công thì lỗi setup, không phải FAIL của skill.
- Near miss: rà code UI không cần mở browser. Nếu bản mới chỉ làm dài context mà không cải thiện độ đúng, an toàn hoặc chi phí, cân nhắc rút gọn trước khi nhân rộng.

## Câu hỏi cho người duy trì

1. Có chọn Adapt hành vi như S6, tự viết bản độc lập với `skills get core`, không nhập văn bản hai nguồn và giữ `f0a9835` làm mốc tương thích 0.45.0?
2. D18 tạm để S7 ở engineering cho đến khi có skill web thứ hai. Có tính `agent-browser` là skill thứ hai để xét lại vị trí pack sau khi D21 đủ điều kiện, hay xem đây là năng lực dùng chung? Chưa tạo pack hoặc chuyển skill.
