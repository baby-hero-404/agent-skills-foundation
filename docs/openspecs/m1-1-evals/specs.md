# Specs: M1.1 — Evals cho toàn bộ skill

Quyết định D1–D9 đã được người duy trì duyệt (2026-12-10). Bối cảnh ở [proposal.md](proposal.md); công việc ở [tasks.md](tasks.md).

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Phạm vi là **37 skill**: 20 của base và 17 của hai pack (người duy trì chọn, 2026-12-10). | Cổng Delivery của VISION mục 6 chỉ đạt khi skill được chứng minh; M1 dùng cả base lẫn pack. |
| D2 | **Thứ tự:** (1) hạ tầng chạy eval; (2) `skill-evaluator`, vì là công cụ chấm mọi skill khác; (3) 19 skill base còn lại theo thứ tự ROADMAP chặng B; (4) 17 skill pack, kèm ca xuyên suốt và ca tích hợp; (5) sửa và chạy lại đúng phiên bản cuối; (6) published skills; (7) đóng. | Chấm bằng công cụ chưa được chấm thì kết quả không đáng tin. |
| D3 | **Người duy trì chạy mọi eval; agent không chạy.** Agent liệt kê lượt cần chạy, chờ kết quả, rồi viết hoặc kiểm báo cáo. | Eval sạch trong môi trường của người duy trì mới có độ tin cậy `full` (đã ghi trong memory của dự án, 2026-12-09). |
| D4 | **Điều kiện đạt của một skill:** có báo cáo cho **đúng phiên bản cuối** với verdict PASS. Skill FAIL hoặc INCOMPLETE sau vòng sửa do người duy trì quyết riêng từng skill: bỏ, hoặc giữ kèm ghi "chưa kiểm chứng" và điều kiện còn thiếu trong README của pack (người duy trì đồng ý mặc định này, 2026-12-10). | Không để một skill khó làm kẹt cả chuỗi, nhưng không âm thầm bỏ qua. |
| D5 | **Sửa lỗi qua `skill-improvement`.** Skill FAIL: ca tái hiện → sửa → chạy lại mức nhanh. Mọi skill bị đổi sau báo cáo gần nhất của nó phải chạy lại cho đúng phiên bản cuối trước khi đóng. | Báo cáo của một phiên bản cũ không chứng minh phiên bản mới. |
| D6 | **Lỗi muộn quay về đây.** Lỗi của một skill tìm thấy ở M1.2, M1.3 hoặc M1.4 được ghi vào mục "Mở lại" của [tasks.md](tasks.md) (skill, bước phát hiện, ca tái hiện). Chỉ skill đó được sửa và chạy lại; các bước đã duyệt không mở lại. | Giữ chuỗi tuần tự mà không bỏ lỗi thật. |
| D7 | **Báo cáo cũ không là baseline quick.** Lần đầu sau đợt chuyển `evals/` của mỗi skill phải chạy **full**. | Quyết định của evals-relocation. |
| D8 | **Published skills** được kiểm bằng một lần thay thật: ghim → cập nhật → rollback, kèm Replacement Matrix chốt. Đây là bằng chứng cho Success Criteria 3. | Phần còn chờ duyệt của published-skills Phase 2–4. |
| D9 | Spec cũ **không bị viết lại**. Mỗi spec có phần chuyển sang đây được thêm một khối đánh dấu ở đầu tasks.md (hoặc spec.md) trỏ tới spec này. | Giữ lịch sử và bằng chứng đã duyệt. |

## Scenarios

### Chạy một batch eval

**Given:** hạ tầng đã kiểm trên máy người duy trì, và skill đã qua `make verify`.
**When:** agent gửi danh sách lượt cần chạy (skill, ca, có/không skill, số lần lặp, baseline).
**Then:** người duy trì chạy và gửi kết quả; agent viết báo cáo bằng đầu báo cáo do `report-header.sh` in ra. Không có kết quả thì không có verdict.

### Skill FAIL

**When:** báo cáo của một skill kết luận FAIL.
**Then:** agent viết ca tái hiện, sửa qua `skill-improvement`, báo lượt chạy lại cần có. Sau khi chạy lại PASS mà phiên bản đã đổi, báo cáo cuối phải khớp phiên bản cuối (D5).

### Lỗi phát hiện ở bước sau

**When:** M1.2, M1.3 hoặc M1.4 gặp một skill làm sai.
**Then:** thêm một dòng vào mục "Mở lại"; chỉ skill đó chạy lại vòng sửa và eval (D6). Bước đang làm tiếp tục với phần không bị ảnh hưởng.

### Skill không đạt sau vòng sửa

**When:** một skill vẫn FAIL hoặc INCOMPLETE.
**Then:** agent dừng và đề xuất, người duy trì quyết (D4). Agent không tự bỏ skill hay hạ chuẩn.

## Constraints

- Không có đường dẫn hay chuỗi lệnh lặp lại chép vào Markdown mới; gọi hoặc trích từ script (`AGENTS.md`, quy tắc 9).
- Không thêm kiến thức chuyên ngành vào `core/` và `skills/` trong lúc sửa skill (`AGENTS.md`, quy tắc 5).
- Không đổi `docs/VISION.md`.
- Agent chỉ ghi "chờ duyệt", không ghi "đã duyệt" (`AGENTS.md`, quy tắc 3).

## Verify (cổng của M1.1)

- [ ] Bảng 37 skill: mỗi skill có đúng một báo cáo cho phiên bản cuối và verdict PASS, hoặc một quyết định riêng của người duy trì (D4).
- [ ] Hạ tầng runner kiểm trên máy người duy trì: smoke offline xanh, smoke `--live` dương với prompt resume mới, ca nhiều lượt, và web search riêng cho `deep-research`.
- [ ] Published skills đã qua một lần ghim → cập nhật → rollback thật, có ghi bằng chứng.
- [ ] README của hai pack và profile ghi trạng thái đánh giá, mỗi dòng trỏ tới báo cáo của phiên bản cuối.
- [ ] Các OpenSpec ở bảng chuyển giao đã đóng hoặc ghi rõ phần không làm.
- [ ] `make verify` xanh.
