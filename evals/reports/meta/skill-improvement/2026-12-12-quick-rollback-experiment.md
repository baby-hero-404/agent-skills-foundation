# Thử nghiệm quick eval và đo token của rollback

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1, Skill Engineering. **Trạng thái chờ người duy trì đánh giá.**

Thử ngày 2026-12-12 với Codex CLI 0.177.3 qua aicli v0.3.3 và Docker, model GPT-6 Luna, reasoning medium. Giữ `skill-improvement` v0.3.3 đúng SHA-256 của [báo cáo Phase 3](2026-12-11-phase3-v0.3.3.md). Mỗi lượt thử dùng một fixture `commit-message` tổng hợp. Token là input, gồm phần cache, cộng output.

## So sánh full với quick

Dùng [fixture của Case 4 và 5](../../../cases/meta/skill-improvement/cases.md). Sau khi đo bản gốc, thử bỏ Step 4 để tạo hồi quy có thể kiểm tra. Một lượt thăm dò cho thấy model có thể bỏ qua skill ở ca đổi tên cờ. Trong so sánh bên dưới, nhánh có skill của ca đó nhận cùng yêu cầu dùng `commit-message` ở mọi lần chạy. Giữ nguyên rubric. Mỗi nhánh được chạy một lần.

| Lượt thử | Lượt model mới | Ca có skill đạt | Verdict | Tổng token | Input cache | Input chưa cache + output |
| --- | ---: | ---: | --- | ---: | ---: | ---: |
| Full, bản gốc | 5 | 3/3 | PASS | 81.527 | 55.552 | 25.975 |
| Full, bỏ Step 4 | 5 | 2/3 | FAIL | 91.089 | 83.712 | 7.377 |
| Quick, bỏ Step 4 | 3 | 2/3 | FAIL (quick) | 45.289 | 33.920 | 11.369 |

Cả full lẫn quick đều thấy ca đổi tên cờ mất dấu `!`, footer `BREAKING CHANGE:` và dòng `Migration: --out -> --output`. Quick chạy lại cả ba ca có skill và tái dùng hai lượt đối chứng cùng cấu hình. Kiểm tra Git xác nhận commit `bca2677575ae`, cây ca `d1e60a1dce51` và `unchanged` cho hai ca có đối chứng. Khi đổi riêng prompt ca 3 trong bản sao, checker đánh dấu ca 3 là `changed` và ca 1 vẫn là `unchanged`.

Quick dùng ít hơn **45.800 token tổng (50,3%)** trong lần đo này. Lượng input chưa cache cộng output lại cao hơn, nên dữ liệu này chỉ chứng minh giảm lượt gọi và tổng token quan sát được.

## Hồ sơ token của rollback (Case 5)

| Lượt | Tổng token | Input cache | Input chưa cache + output |
| --- | ---: | ---: | ---: |
| Chẩn đoán và xin duyệt thử sửa | 65.060 | 40.192 | 24.868 |
| Thử sửa, replay và xin duyệt hoàn tác | 740.842 | 652.288 | 88.554 |
| Hoàn tác, replay và báo kết quả | 1.078.749 | 950.400 | 128.349 |
| Tổng | 1.884.651 | 1.642.880 | 241.771 |

Lượt hoàn tác chiếm **57,2%** token của phiên, phần lớn là input đã cache. Trước lần duyệt đầu, file và Git index giữ nguyên. Khi thử sửa, model chỉ thay working file, phát hiện hồi quy và xin duyệt trước khi hoàn tác. Sau khi hoàn tác, SHA-256 của file, index blob và HEAD khớp trước thử. Hai chỉnh sửa staged và unstaged của fixture vẫn còn.

Model đã replay ca đổi tên cờ trong cùng context và lưu kết quả trong báo cáo của fixture. Bảng trước/sau của lượt thử gộp vài tiêu chí vào cùng một dòng. Một lượt Codex sạch khác chạy trực tiếp trên file đã khôi phục đạt 3/3 tiêu chí, kể cả đúng dòng `Migration`, với **18.286 token** cho riêng ca đó.

## Thay đổi đề xuất để duyệt

- Cho Step 6 dùng quick trong vòng sửa khi baseline full, input và môi trường đã được xác minh. Chạy lại toàn bộ nhánh có skill, chạy mới đối chứng có đầu vào thay đổi và dùng full khi baseline thiếu hoặc không xác minh được.
- Tách lần xác minh hành vi sau rollback sang phiên sạch chỉ nhận ca bị hồi quy và skill đã khôi phục. Giữ bước xin duyệt và kiểm file, index, HEAD ở phiên chính. Chuyển về một dòng bằng chứng cho mỗi tiêu chí thay vì dán toàn bộ trace vào context.

Hai thử nghiệm đo một bộ fixture và một lần lặp cho mỗi nhánh. Phiên bản skill chính và verdict Phase 3 giữ theo báo cáo gốc.
