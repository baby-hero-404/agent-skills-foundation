# Example: starter profile

Một profile khởi đầu: hai pack và các skill Base nên dùng cùng nhau. Nó chỉ là một README, không có cơ chế riêng. Trong Foundation, profile là danh sách pack, extension và skill Base ([extensions/design.md, mục 4](../../docs/openspecs/extensions/design.md)).

| | |
| --- | --- |
| Phục vụ | [VISION](../../docs/VISION.md) mục 3 (`examples/`), mục 4 (Adopt → Adapt → Build) và mục 5 (Success Criteria 1). [Shared capability packs](../../docs/openspecs/shared-capability-packs/proposal.md). |
| Trạng thái | **Chờ duyệt** (cùng Phase A). Các skill trong hai pack chưa được đánh giá; xem cột trạng thái ở README của từng pack. |
| Nội dung | Danh sách để chọn từ đó. Không phải thiết lập của riêng ai |

## Chọn pack theo người dùng

| Bạn là | Cài | Có gì |
| --- | --- | --- |
| Người làm việc ở mọi lĩnh vực, không viết code | [`packs/general/`](../../packs/general/README.md) | Chọn hướng, rà giả định, nghiên cứu, kiểm bằng chứng, lập kế hoạch, viết tài liệu, bàn giao |
| Lập trình viên hoặc kỹ sư | Base, `packs/general/` và [`packs/engineering/`](../../packs/engineering/README.md) | Thêm: spec, debug, TDD, review, kiểm trước khi báo xong, Python, Go, giao diện |

## Cài đặt

Từ thư mục Foundation, cài từng pack một lần cho một thư mục làm việc. Dùng cùng `--root` cho các lần cài:

```bash
# Base (mặc định: thư mục skills/)
bash adapters/adapter.sh install --agent codex --root /path/to/project --yes
# Nhóm 1 (người dùng chung)
bash adapters/adapter.sh install --agent codex --source packs/general --root /path/to/project --yes
# Nhóm 2 (lập trình viên)
bash adapters/adapter.sh install --agent codex --source packs/engineering --root /path/to/project --yes
bash adapters/adapter.sh check --agent codex --root /path/to/project
```

Người dùng nhóm 1 chỉ cần dòng thứ hai. Nếu đã cài `brainstorm` hoặc `grill-me` từ `packs/engineering/`, dùng [hướng dẫn chuyển pack](../../packs/general/README.md#chuyển-từ-pack-engineering).

## Skill Base nên dùng cùng

Các skill dưới đây đã có trong Base, không lặp lại trong pack.

| Dùng cho | Skill Base |
| --- | --- |
| Tạo skill mới hoặc đưa skill lên chuẩn | `skill-creator`, `skill-discovery` |
| Rút kiến thức từ biên bản, tài liệu | `knowledge-extraction`, `knowledge-management` |
| Rút bài học và lưu cho phiên sau | `session-reflection`, `memory-management` |
| Hiểu một project và phạm vi ảnh hưởng của thay đổi | `project-bootstrap`, `project-analysis`, `architecture-review` |

## Gọi skill nào khi nào

| Khi bạn muốn | Dùng | Không dùng |
| --- | --- | --- |
| Chọn giữa vài hướng | `brainstorm` | `grill-me` |
| Rà một kế hoạch đã có, lộ giả định | `grill-me` | `brainstorm` |
| Chia một hướng đã chọn thành việc cụ thể | `work-planning` | `spec-authoring` khi là phần mềm cần OpenSpec |
| Viết yêu cầu và tiêu chí nghiệm thu cho phần mềm | `spec-authoring` | `work-planning` |
| Rà một bộ spec đã viết | `spec-review` | `code-review` |
| Viết tài liệu cho người đọc | `writing-for-readers` | `writing-for-agents` |
| Viết hoặc rút gọn `AGENTS.md`, `SKILL.md`, giữ nguyên hành vi | `writing-for-agents` | `writing-for-readers` |
| Tạo skill hoặc đưa skill lên chuẩn | `skill-creator` | `writing-for-agents` |
| Trả lời câu hỏi mở bằng nhiều nguồn | `deep-research` | `evidence-evaluation` |
| Kiểm nhận định với nguồn đã có | `evidence-evaluation` | `deep-research` |
| Tiếp tục ở phiên sau hoặc bàn giao cho người khác | `handoff` | `session-reflection`, `memory-management` |
| Thêm hành vi hoặc sửa lỗi có test trước | `test-driven-development` | `systematic-debugging` khi chưa biết nguyên nhân |
| Tìm nguyên nhân một lỗi chưa rõ | `systematic-debugging` | `test-driven-development` |
| Báo "xong" | `verification-before-completion` | |
| Rà diff trước khi gộp | `code-review` | `spec-review` |
