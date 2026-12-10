# Pack: `general`

| | |
| --- | --- |
| Phục vụ | [VISION mục 2–3](../../docs/VISION.md) và [Shared capability packs](../../docs/openspecs/shared-capability-packs/proposal.md). |
| Phạm vi | Công việc ở mọi lĩnh vực, không cần repository: chọn hướng, rà giả định, nghiên cứu, kiểm bằng chứng, lập kế hoạch, viết tài liệu và bàn giao. |

## Cài đặt

Từ thư mục Foundation, cài vào thư mục làm việc đã có:

```bash
bash adapters/adapter.sh install --agent codex --source packs/general --root /path/to/project
```

| Skill | Phương thức | Công việc và đánh giá |
| --- | --- | --- |
| [brainstorm](brainstorm/SKILL.md) | Adapt | So sánh các hướng và đánh đổi trước khi chọn. **0.1.5 chưa đánh giá**. Bản 0.1.0 [FAIL, full](../../evals/brainstorm/2026-12-09.md). Bản 0.1.4 [PASS, quick, riêng ca 1](../../evals/brainstorm/2026-12-09-v0.1.4-case-1-fixture-rerun-quick.md). [Lịch sử](../../evals/brainstorm/). |
| [grill-me](grill-me/SKILL.md) | Adapt | Rà một kế hoạch đã có, hỏi từng quyết định và ghi lại phần còn mở. **0.2.2 chưa đánh giá**. Bản 0.2.0 [FAIL, quick](../../evals/grill-me/2026-12-09-v0.2.0-cases-1-2-3-5-quick.md). [Lịch sử](../../evals/grill-me/). |
| [handoff](handoff/SKILL.md) | Adapt | Viết ghi chú bàn giao cho người hoặc phiên agent khác, tách điều đã kiểm khỏi điều chưa kiểm. **0.1.0 chưa đánh giá.** |
| [deep-research](deep-research/SKILL.md) | Adapt | Trả lời câu hỏi mở bằng nhiều nguồn, có trích dẫn, mức tin cậy và khoảng trống. **0.1.0 chưa đánh giá.** Cần công cụ web của agent. |
| [evidence-evaluation](evidence-evaluation/SKILL.md) | Adapt | Kiểm các nhận định với ghi chú nguồn đã có: nguồn độc lập, thiếu bằng chứng, bằng chứng mâu thuẫn hay bị bác bỏ. **0.1.0 chưa đánh giá.** |
| [work-planning](work-planning/SKILL.md) | Build | Chia một hướng đã chọn thành việc, người phụ trách, thời gian và dấu hiệu hoàn thành; trỏ về plan có sẵn nếu project đã có. **0.1.0 chưa đánh giá.** |
| [writing-for-readers](writing-for-readers/SKILL.md) | Adapt | Viết tài liệu cho người đọc từ ghi chú cho trước, đánh dấu chỗ thiếu thông tin. **0.1.0 chưa đánh giá.** |
| [writing-for-agents](writing-for-agents/SKILL.md) | Adapt | Rút gọn câu chữ tài liệu cho agent đọc, giữ nguyên hành vi và báo từng phần bỏ. **0.1.0 chưa đánh giá.** |

## Chuyển từ pack engineering

Nếu đã cài một trong hai skill từ `packs/engineering/`, sau khi cập nhật **chính checkout Foundation đã dùng để cài**, chạy từ gốc checkout đó. Dùng cùng `--root` với lần cài ban đầu:

```bash
python3 scripts/migrate-general-pack.py --root /path/to/project
bash adapters/adapter.sh check --root /path/to/project
```

Công cụ cập nhật riêng các mục của `brainstorm` và `grill-me` đang trỏ tới chỗ cũ. Với symlink, nó nối lại tới nguồn mới. Với bản copy, nó chuyển toàn bộ thư mục cũ vào `.foundation-general-backup/` bên trong project, in đường dẫn `Backup:` rồi cài bản mới. Dùng bản sao lưu đó để đối chiếu và áp lại các chỉnh sửa cá nhân nếu cần. Kiểm tra các mục vừa chuyển có trạng thái `OK`. Có thể chạy lại cùng lệnh khi bị ngắt, kể cả khi tiến trình bị kết thúc đột ngột: khóa của tiến trình đã chết được tự thu hồi. Một khóa còn thuộc về tiến trình đang chạy thì không bị thu hồi, và lệnh báo `could not acquire manifest lock`. Khóa không ghi pid chỉ được thu hồi sau 30 giây.
