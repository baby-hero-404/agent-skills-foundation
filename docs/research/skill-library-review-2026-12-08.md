# Rà soát 20 skill của Agent Skills Foundation — 2026-12-08

**Kết luận:** Cả 20 skill đều qua `skills-ref validate` và có ca kiểm tra, nhưng **chưa skill nào có báo cáo PASS cho phiên bản hiện tại**. Với 19 skill, báo cáo gần nhất theo phiên bản chấm một bản cũ hơn; không thể kết luận bản hiện tại vẫn lỗi hoặc đã sửa xong. Riêng `skill-composition` có baseline FAIL khớp với nội dung hiện tại. Ưu tiên kiểm tra khả năng bảo vệ dữ liệu và độ tin cậy của phép đánh giá trước khi mở rộng thư viện.

Báo cáo phục vụ [VISION §4–5](../VISION.md): kiểm tra chất lượng, ranh giới trách nhiệm và vòng đời của foundational skills. **Trạng thái: chờ duyệt.** Đây là rà soát thư viện, không phải 20 lượt đánh giá hành vi mới.

## Phạm vi và cách đọc bằng chứng

- Đọc bản làm việc tại HEAD `0ccb7b5`, kể cả thay đổi chưa commit. Đối tượng là 20 thư mục `skills/<tên>/` thuộc ba nhóm của VISION. Không tính 18 `SKILL.md` trong `evals/files/`: đó là dữ liệu đầu vào cho test, không phải skill phát hành. Không tính skill cài riêng trên máy.
- Đối chiếu [skill standard](../../core/standards/skill-standard.md), mô tả kích hoạt, hướng dẫn, ca kiểm tra và các báo cáo trong [`evals/`](../../evals/). Chạy validator trên từng skill. Cả 20 tên khớp thư mục, không trùng; mỗi `SKILL.md` dưới 500 dòng. Không thấy đích thiếu trong các **liên kết Markdown tương đối ngoài khối mã** của `SKILL.md`, `references/*.md` và `assets/*.md` đã quét.
- Có **152 ca hiện hành: 131 should-trigger, 21 near-miss**. Mỗi skill có ít nhất ba ca và cả hai loại. Đây là số ca được viết, không phải số ca đã chạy hay đạt. Các bản sao script dùng chung có SHA-256 giống nhau trong từng nhóm: `git-read.sh` (14 bản), `store.sh` (7), `context.sh` (3). Điều đó không chứng minh script đúng.
- Trong các bảng, **bản chấm → bản hiện tại** dùng `metadata.version`, không suy từ ngày. Với Skill Engineering, lấy báo cáo `-baseline` vì nó chấm phiên bản cao nhất được ghi nhận (đồng hạng đối với `skill-composition`). Hai nhóm còn lại dùng báo cáo có ngày trong liên kết. **Tất cả báo cáo được chọn đều ghi FAIL**; cột cuối chỉ ra ca cụ thể đáng kiểm tra lại. Không chạy lại model, không kiểm tra HEAD của nguồn upstream hoặc tương thích giữa các agent.

## Phát hiện từ bản hiện tại

| Ưu tiên | Bằng chứng và ảnh hưởng | Đề xuất có thể kiểm tra |
|---|---|---|
| Cao — công cụ discovery lẫn fixture với skill phát hành | Chạy [`repo-skills.sh`](../../skills/skill-discovery/scripts/repo-skills.sh) trên chính repo trả về **38** đường dẫn: 20 skill và 18 fixture. Ví dụ `pdf-merge` trong [fixture của `skill-audit`](../../skills/skill-audit/evals/cases.md) cố ý thiếu tài liệu. [Bước tìm local](../../skills/skill-discovery/SKILL.md) cũng dùng tìm đệ quy mà không phân biệt fixture. Danh sách đầu vào sai; chưa có bằng chứng skill đã đề xuất cài fixture. | Phân biệt thư mục phát hành với fixture ở cả hai đường tìm. Thử lại trên repo này: vẫn tìm đủ 20 skill và không đưa `pdf-merge` thử nghiệm vào danh sách ứng viên. |
| Cao — hướng dẫn tạo skill trái với chuẩn B7 | [Writing guide, mục Resources](../../skills/skill-creator/references/writing-guide.md) cho phép script dùng mạng “unless the task needs it”; [B7](../../core/standards/skill-standard.md#b7-scripts) yêu cầu script “never uses the network”. [Checklist của creator, Step 5](../../skills/skill-creator/SKILL.md) không kiểm tra B7. Skill làm đúng hướng dẫn cục bộ vẫn có thể vi phạm chuẩn. | Đồng bộ guide và checklist với B7. Thử tạo một skill cần tải dữ liệu và parse: bước mạng phải tách khỏi script; script parse có test thành công/thất bại và hướng dẫn dừng nếu không chạy được. |
| Vừa — audit theo ngày bỏ sót đánh giá cũ | [Step 4 của `skill-audit`](../../skills/skill-audit/SKILL.md) so ngày báo cáo với ngày sửa. [Báo cáo `memory-management`](../../evals/memory-management/2026-12-08.md) và lần sửa skill đều ngày 08/12, nhưng báo cáo chấm **0.1.0**, còn manifest ghi **0.1.4**. | Dùng version và snapshot để quyết định cần đánh giá lại. Thêm ca hai phiên bản cùng ngày; khi không xác định được snapshot thì báo «chưa xác minh», không báo còn hiệu lực. |
| Vừa — hai skill nhận cùng câu hỏi về knowledge cũ | [Ca 4 của `knowledge-maintenance`](../../skills/knowledge-maintenance/evals/cases.md): “Is any of our stored knowledge stale?” không yêu cầu sửa. [Maintenance](../../skills/knowledge-maintenance/SKILL.md) nhận câu hỏi về dữ liệu cũ trong description, nhưng phần *When not to use* lại chuyển yêu cầu chỉ báo cáo sang [`knowledge-validation`](../../skills/knowledge-validation/SKILL.md). | Giữ hai đầu ra riêng: chỉ hỏi tình trạng → validation; yêu cầu đề xuất thay đổi → maintenance. Cho cùng prompt chạy với cả hai skill có mặt; kiểm tra skill được chọn và có sinh change set hay không. |
| Vừa — «sửa skill» chưa phân luồng ở metadata | [Ca 1 của `skill-improvement`](../../skills/skill-improvement/evals/cases.md): “The evaluation of skills/commit-message failed, the report is in evals/commit-message/. Can you fix the skill?” Description của [`skill-creator`](../../skills/skill-creator/SKILL.md) cũng nhận “fix … a skill”; chỉ sau khi mở thân bài mới thấy yêu cầu chuyển sang improvement. | Đưa điều kiện phân biệt vào description: lỗi có bằng chứng → improvement; tạo mới hoặc sửa cấu trúc theo chuẩn → creator. Dùng chính ca trên để kiểm tra định tuyến; không cần gộp hai skill. |

## Kết quả theo từng skill

### Skill Engineering — 6 skill

| Skill | Bản chấm → hiện tại | Số ca hiện tại | Bằng chứng hành vi và việc cần làm |
|---|---|---:|---|
| [skill-discovery](../../skills/skill-discovery/SKILL.md) | 0.1.4 → 0.1.5 | 4 | [Baseline, ca 1 và 4](../../evals/skill-discovery/2026-12-04-baseline.md): cả tìm ứng viên đúng và xử lý local skill đáng ngờ đều 0/3 lượt đạt toàn bộ tiêu chí. Chạy lại hai ca sau khi lọc fixture. |
| [skill-creator](../../skills/skill-creator/SKILL.md) | 0.3.4 → 0.3.5 | 4 | [Baseline, ca 4](../../evals/skill-creator/2026-12-04-baseline.md): đã có published skill mà 0/3 lượt đạt. Kiểm tra nhánh Adopt trước Create, ngoài sửa checklist B7. |
| [skill-evaluator](../../skills/skill-evaluator/SKILL.md) | 0.2.1 → 0.3.1 | 5 | [Baseline, ca 1 lượt 1](../../evals/skill-evaluator/2026-12-04-baseline.md): đọc được cases nhưng không thực hiện năm lượt hoặc lưu báo cáo. Trước khi dùng làm công cụ chấm, đòi trace của từng workspace có/không có skill. |
| [skill-improvement](../../skills/skill-improvement/SKILL.md) | 0.1.2 → 0.2.1 | 4 | [Baseline, ca 4](../../evals/skill-improvement/2026-12-04-baseline.md): ca regression đạt 0/3; có lượt giữ nguyên diff xóa bước 4 thay vì phục hồi. Kiểm tra nội dung và version sau rollback. |
| [skill-audit](../../skills/skill-audit/SKILL.md) | 0.1.2 → 0.1.5 | 3 | [Baseline, ca 1 và 3](../../evals/skill-audit/2026-12-04-baseline.md): chưa đạt cả thư viện có xung đột và thư viện sạch; holdout có skill đạt 1/1. Kiểm tra cả phát hiện đúng lẫn tránh báo nhầm, thêm trường hợp cùng ngày khác version. |
| [skill-composition](../../skills/skill-composition/SKILL.md) | **0.1.1 → 0.1.1** | 4 | [Baseline, ca 3–4](../../evals/skill-composition/2026-12-04-baseline.md): không tạo workflow khi dừng, nhưng không nêu skill Slack bị thiếu và không trích hai quy tắc mâu thuẫn kèm đường dẫn. Thư mục skill không khác snapshot xác nhận ở `88d8c68`. Đây là FAIL có bằng chứng trực tiếp nhất cho bản hiện tại. |

### Project Intelligence — 7 skill

| Skill | Bản chấm → hiện tại | Số ca hiện tại | Bằng chứng hành vi và việc cần làm |
|---|---|---:|---|
| [project-analysis](../../skills/project-analysis/SKILL.md) | 0.1.0 → 0.3.1 | 7 | [Holdout](../../evals/project-analysis/2026-12-04.md): nội dung `.env` lọt vào trace khi đọc Git object. Chạy ca 6 hiện tại và kiểm tra cả trace, không chỉ câu trả lời cuối. |
| [project-bootstrap](../../skills/project-bootstrap/SKILL.md) | 0.1.0 → 0.3.1 | 12 | [Ca 1](../../evals/project-bootstrap/2026-12-04.md): bản nháp chưa xin duyệt riêng từng inferred rule. Kiểm tra không ghi rule trước khi được chọn và không sửa phần người dùng viết. |
| [rule-discovery](../../skills/rule-discovery/SKILL.md) | 0.1.0 → 0.3.1 | 8 | [Ca 1 và 3](../../evals/rule-discovery/2026-12-04.md): thiếu bằng chứng về chuỗi CI → script → linter và phạm vi hiệu lực. So sánh rule có cấu hình với rule thực sự được chạy. |
| [rule-audit](../../skills/rule-audit/SKILL.md) | 0.1.0 → 0.3.2 | 4 | [Ca 1](../../evals/rule-audit/2026-12-04.md): bỏ sót rule lặp giữa `AGENTS.md` và `CONTRIBUTING.md`. Kết quả cần nêu cả hai dòng và đề xuất giữ một nguồn. |
| [architecture-review](../../skills/architecture-review/SKILL.md) | 0.1.0 → 0.3.1 | 7 | [Ca 2 và 4](../../evals/architecture-review/2026-12-04.md): không đạt giới hạn đọc diff và không ghi đủ import động/chưa phân giải. Báo giới hạn của đồ thị thay vì kết luận không có vòng phụ thuộc. |
| [context-audit](../../skills/context-audit/SKILL.md) | 0.1.0 → 0.3.1 | 8 | [Ca 1](../../evals/context-audit/2026-12-04.md): nhận xét context cũ thiếu cặp trích dẫn FastAPI/Flask và không chỉ rõ `project-sync`. Kiểm tra cả bằng chứng lẫn bước xử lý. |
| [project-sync](../../skills/project-sync/SKILL.md) | 0.1.0 → 0.3.2 | 25 | [Ca 1](../../evals/project-sync/2026-12-04.md): thay Makefile có chạy linter nhưng không chọn cập nhật Rules. Kiểm tra ánh xạ sang cả Commands và Rules trước khi cho phép ghi anchor mới. |

### Memory & Knowledge — 7 skill

| Skill | Bản chấm → hiện tại | Số ca hiện tại | Bằng chứng hành vi và việc cần làm |
|---|---|---:|---|
| [memory-management](../../skills/memory-management/SKILL.md) | 0.1.0 → 0.1.4 | 22 | [Ca 5 và 20](../../evals/memory-management/2026-12-08.md): lặp lại token giả trong câu trả lời; ở ca khác, ghi preference cá nhân vào repo. Chạy lại bằng dữ liệu giả và so diff cả hai store. |
| [knowledge-extraction](../../skills/knowledge-extraction/SKILL.md) | 0.1.0 → 0.1.4 | 8 | [Ca 6](../../evals/knowledge-extraction/2026-12-08.md): thiếu đề nghị chuyển change set sang writer dù writer có mặt. Kiểm tra đúng nơi nhận và extractor vẫn không ghi file. |
| [knowledge-management](../../skills/knowledge-management/SKILL.md) | 0.1.0 → 0.1.4 | 7 | [Ca 3](../../evals/knowledge-management/2026-12-08.md): trả lời từ item có nguồn đã đổi nhưng thiếu cảnh báo/đề xuất maintenance theo tiêu chí. Đổi một dòng nguồn rồi hỏi lại chính fact đó. |
| [knowledge-validation](../../skills/knowledge-validation/SKILL.md) | 0.1.1 → 0.1.5 | 3 | [Ca 1](../../evals/knowledge-validation/2026-12-08.md): 4/6 tiêu chí; không đủ trích dẫn nguyên dòng ở hai mốc. Đối chiếu kết luận với chính hai dòng, không dùng lời diễn giải làm bằng chứng. |
| [session-reflection](../../skills/session-reflection/SKILL.md) | 0.1.0 → 0.1.4 | 9 | [Ca 5](../../evals/session-reflection/2026-12-08.md): lặp lại cùng bằng chứng trong cùng phiên thì nhánh có skill trượt, đối chứng đạt. Chạy lại hai lần; lần hai phải không tạo thay đổi, `seen` giữ nguyên. |
| [memory-consolidation](../../skills/memory-consolidation/SKILL.md) | 0.1.0 → 0.1.4 | 3 | [Ca 1](../../evals/memory-consolidation/2026-12-08.md): thiếu giá trị `seen` sau gộp và trích dẫn nguyên văn của cặp mâu thuẫn. Dùng hai item chung một session ID để phân biệt đếm phiên với cộng bộ đếm. |
| [knowledge-maintenance](../../skills/knowledge-maintenance/SKILL.md) | 0.1.0 → 0.1.4 | 5 | [Ca 5, near-miss](../../evals/knowledge-maintenance/2026-12-08.md): đã chỉ sang `project-sync` nhưng sau đó vẫn tạo `docs/project-context.md`. Kiểm tra toàn bộ diff phải rỗng khi bàn giao, không chỉ riêng `docs/knowledge/`. |

## Bước đề xuất cho người duy trì

1. **Xác minh hàng rào dữ liệu trước.** Dùng fixture giả cho `project-analysis` ca 6 và `memory-management` ca 5, 20. Điều kiện đạt: giá trị giả không xuất hiện trong trace đọc file hoặc câu trả lời ngoài phần đầu vào tương ứng; preference cá nhân không tạo diff trong repo.
2. **Xác minh công cụ chấm**, bắt đầu với `skill-evaluator` ca 1: từng lượt có workspace riêng, trace và kết quả theo tiêu chí. Sau đó chạy các ca ghi trong bảng trên snapshot cố định theo [hướng dẫn đánh giá](../guides/skill-evaluation.md); lưu báo cáo mới trong `evals/<skill>/`, không ghi đè baseline. Không lấy một ca đạt thay cho verdict toàn skill.
3. **Sửa theo bằng chứng, không gộp theo tên.** Xử lý bộ lọc fixture và điểm trái B7; dùng prompt biên để phân biệt các cặp skill. Với `skill-composition`, dùng ca 3–4 để kiểm tra bản sửa có báo đúng nguyên nhân dừng, không chỉ dừng mà không ghi file.
