# Pack: `general`

| | |
| --- | --- |
| Phục vụ | [VISION mục 2–3](../../docs/VISION.md) và [Shared capability packs](../../docs/openspecs/shared-capability-packs/proposal.md). |
| Phạm vi | Công việc ở mọi lĩnh vực, không cần repository: chọn hướng, rà giả định, nghiên cứu, kiểm bằng chứng, lập kế hoạch, viết tài liệu và bàn giao. |

## Trạng thái đánh giá

Trong 9 skill, chỉ `evidence-evaluation` có báo cáo Full PASS gắn đúng bản hiện tại (độ tin cậy `limited`). Tám bản còn lại chưa chấm. Ca xuyên suốt của pack (onboarding nhân sự mới): lần đầu [FAIL, 11/12 mục](../../evals/reports/workflows/new-staff-onboarding/2026-12-12-phase4-baseline.md); sau sửa, [đạt 12/12 mục](../../evals/reports/workflows/new-staff-onboarding/2026-12-12-phase5-fact-fidelity.md); lặp lại ba phiên chỉ [đạt 2/3](../../evals/reports/workflows/new-staff-onboarding/2026-12-12-phase5-order-repeats.md), còn mở ở Phase 5 của M1.1.

## Cài đặt

Từ thư mục Foundation, cài vào thư mục làm việc đã có:

```bash
bash adapters/adapter.sh install --agent codex --source packs/general --root /path/to/project
```

| Skill | Phương thức | Công việc và đánh giá |
| --- | --- | --- |
| [brainstorm](brainstorm/SKILL.md) | Adapt | So sánh các hướng và đánh đổi trước khi chọn. **0.1.0** chưa chấm: kiểm tra đánh đổi với nguồn trước khi đề xuất; chỉ gợi ý bước tiếp theo sau khi chọn. **0.0.3** [PASS, full, độ tin cậy limited](../../evals/reports/general/brainstorm/2026-12-12-v0.0.3-full.md). *(đặt lại version từ 0.1.5 theo E18)*. Bản 0.1.0 FAIL, full *(báo cáo đã xóa, xem lịch sử git)*. Bản 0.1.4 [PASS, quick, riêng ca 1](../../evals/reports/general/brainstorm/2026-12-09-v0.1.4-case-1-fixture-rerun-quick.md). |
| [grill-me](grill-me/SKILL.md) | Adapt | Rà một kế hoạch đã có, hỏi từng quyết định và ghi lại phần còn mở. **0.3.0** chưa chấm: rút gọn mô tả, gợi ý lập kế hoạch hoặc viết tài liệu khi cần. **0.2.6** [PASS, full, độ tin cậy limited](../../evals/reports/general/grill-me/2026-12-12-v0.2.6-full.md). Bản 0.2.0 FAIL, quick *(báo cáo đã xóa, xem lịch sử git)*. |
| [handoff](handoff/SKILL.md) | Adapt | Viết ghi chú bàn giao cho người hoặc phiên agent khác, tách điều đã kiểm khỏi điều chưa kiểm. **0.2.0** chưa chấm: kiểm tệp hiện có, giới hạn quyền và đối chiếu bản bàn giao với nguồn. **0.1.1** [PASS, full, độ tin cậy limited](../../evals/reports/general/handoff/2026-12-12-v0.1.1-full.md). |
| [deep-research](deep-research/SKILL.md) | Adapt | Trả lời câu hỏi mở bằng nhiều nguồn, có trích dẫn, mức tin cậy và khoảng trống. **0.4.0** chưa chấm: chọn ba mức độ sâu theo mục đích (overview, decision, deep dive), chỉ trích nguồn đã mở, đếm nguồn gốc độc lập, chủ động tìm bằng chứng ngược chiều, coverage và vòng tìm bổ sung có giới hạn, kiểm Summary trước khi gửi ([research-quality](../../docs/openspecs/research-quality/proposal.md)). Gồm cả phần của 0.3.0 chưa chấm: kiểm nội dung đã render tại từng URL, phân biệt thay đổi cách đo với thay đổi kết quả, giữ mẫu số khảo sát. [0.2.4 FAIL ca 7–8](../../evals/reports/general/deep-research/2026-12-17-v0.2.4-cases-7-8.md) (chỉ hai ca browser, không phải Full). [0.2.3 PASS, full](../../evals/reports/general/deep-research/2026-12-12-v0.2.3-full.md) trên ca 1–4; ca 5–13 thêm sau. Cần công cụ web của agent. |
| [evidence-evaluation](evidence-evaluation/SKILL.md) | Adapt | Kiểm các nhận định với ghi chú nguồn đã có: nguồn độc lập, thiếu bằng chứng, bằng chứng mâu thuẫn hay bị bác bỏ. **0.1.1** [PASS, full, độ tin cậy limited](../../evals/reports/general/evidence-evaluation/2026-12-12-v0.1.1-full.md). |
| [work-planning](work-planning/SKILL.md) | Build | Chia một hướng đã chọn thành việc, người phụ trách, thời gian và dấu hiệu hoàn thành; trỏ về plan có sẵn nếu project đã có. **0.2.0** chưa chấm: chỉ lưu khi người dùng yêu cầu, kiểm tra đích và dẫn dòng đã sửa. **0.1.1** [PASS, full, độ tin cậy limited](../../evals/reports/general/work-planning/2026-12-12-v0.1.1-full.md). |
| [writing-for-readers](writing-for-readers/SKILL.md) | Adapt | Viết tài liệu cho người đọc từ ghi chú cho trước, đánh dấu chỗ thiếu thông tin. Chế độ report và spec giúp người đọc hiểu nhanh và chốt phương án: kết luận đặt lên đầu, bảng hoặc diagram thay cho đoạn văn dài, chi tiết đẩy xuống cuối, không bỏ dữ kiện ([OpenSpec](../../docs/openspecs/writing-for-readers-report-mode/spec.md), chờ duyệt). **0.5.0** chưa chấm: rút gọn mô tả, bổ sung điểm dừng, kiểm bản đã lưu và mở rộng ca 6. **0.4.0** chưa có báo cáo (2026-12-18): phần tầng đọc, hình thức trình bày, số liệu và phép kiểm tra người đọc chuyển sang `references/human-readability.md`, dùng chung với `spec-authoring` và `spec-review`; thêm hai quy tắc (tài liệu tự đứng được, tách điều đã chọn khỏi điều đề xuất) và phép thử stand-alone. Bản 0.3.0 chưa có báo cáo (Extend theo báo cáo 0.2.0, [bằng chứng](../../docs/openspecs/prompt-base-lessons/phase3-evidence.md)): quy tắc cho số liệu, không sửa file nguồn. Bản 0.2.0 [FAIL, full](../../evals/reports/general/writing-for-readers/2026-12-16-phase3-full.md): có skill 5/10 ca, 44/53 tiêu chí; đối chứng 1/10, 25/53. Bản 0.1.4 [PASS, full, độ tin cậy limited](../../evals/reports/general/writing-for-readers/2026-12-12-v0.1.4-full.md). |
| [writing-for-agents](writing-for-agents/SKILL.md) | Adapt | Rút gọn câu chữ tài liệu cho agent đọc, giữ nguyên hành vi và báo từng phần bỏ. **0.2.0** chưa chấm: hỏi trước khi tách tệp và kiểm lại bản đã lưu. **0.1.1** [PASS, full, độ tin cậy limited](../../evals/reports/general/writing-for-agents/2026-12-12-v0.1.1-full.md). |
| [document-conversion](document-conversion/SKILL.md) | Build | Chuyển Markdown ↔ DOCX, PPTX, XLSX, PDF bằng công cụ chạy cục bộ: kiểm công cụ và file vào (macro, link ngoài, mã hóa, PDF scan), kiểm đầu ra bằng số đếm lấy từ file gốc và báo phần bị mất. Cần Pandoc ≥3.8.3, Typst ≥0.15.1, Poppler, và `uv` có `openpyxl` 3.1.5 trong cache ([OpenSpec](../../docs/openspecs/document-conversion/proposal.md)). **0.1.0** chưa chấm. |

## Chuyển từ pack engineering

Nếu đã cài một trong hai skill từ `packs/engineering/`, sau khi cập nhật **chính checkout Foundation đã dùng để cài**, chạy từ gốc checkout đó. Dùng cùng `--root` với lần cài ban đầu:

```bash
python3 scripts/migrate-general-pack.py --root /path/to/project
bash adapters/adapter.sh check --root /path/to/project
```

Công cụ cập nhật riêng các mục của `brainstorm` và `grill-me` đang trỏ tới chỗ cũ. Với symlink, nó nối lại tới nguồn mới. Với bản copy, nó chuyển toàn bộ thư mục cũ vào `.foundation-general-backup/` bên trong project, in đường dẫn `Backup:` rồi cài bản mới. Dùng bản sao lưu đó để đối chiếu và áp lại các chỉnh sửa cá nhân nếu cần. Kiểm tra các mục vừa chuyển có trạng thái `OK`. Có thể chạy lại cùng lệnh khi bị ngắt, kể cả khi tiến trình bị kết thúc đột ngột: khóa của tiến trình đã chết được tự thu hồi. Một khóa còn thuộc về tiến trình đang chạy thì không bị thu hồi, và lệnh báo `could not acquire manifest lock`. Khóa không ghi pid chỉ được thu hồi sau 30 giây.
