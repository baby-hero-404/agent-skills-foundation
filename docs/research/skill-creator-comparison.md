# So sánh nguồn cho `skill-creator`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.1: `skill-creator`, "Tạo skill đúng tiêu chuẩn" (P0). Bước 6a trong lộ trình. |
| Tiêu chuẩn đối chiếu | [Skill Standard](../../core/standards/skill-standard.md) |
| Trạng thái | **Đã duyệt** (2026-12-03) |

## Ba nguồn

| | A. `build-skill` | B. `create-skill` | C. `skill-creator` của Anthropic |
| --- | --- | --- | --- |
| Nguồn | `prompt_base` commit `6e2c070` | `prompt_base` commit `6e2c070` | `anthropics/skills` commit `e4bb5d9` (2026-11-16) |
| Giấy phép | Của bạn | Của bạn | Apache-2.0 |
| Kích thước | 99 dòng | 43 dòng và 1 script | 485 dòng, 8 script, 3 tệp hướng dẫn subagent, 1 trang xem kết quả |
| Làm gì | Tạo skill dựa trên nghiên cứu, qua 9 phase: xác định phạm vi, kiểm kê, nghiên cứu nguồn, báo cáo, hỏi quyết định, OpenSpec, scaffold, viết nội dung, kiểm tra | Tạo thư mục và `SKILL.md` mẫu bằng script, cập nhật registry, cài cho mọi agent | Hỏi ý định, viết skill, chạy thử có skill và không có skill, chấm điểm, cải thiện lặp lại, tối ưu description, đóng gói |

## Lấy gì, bỏ gì

| Ý tưởng | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Hỏi rõ ý định: skill làm gì, khi nào kích hoạt, đầu ra thế nào | C | **Lấy** | Đây là bước đầu tiên cần có của mọi skill tốt. |
| Kiểm tra đã có skill tương tự chưa trước khi tạo mới | A | **Lấy, rút gọn** | VISION: "Không nên mặc định mỗi yêu cầu mới đều cần tạo một `SKILL.md` mới". Phần tìm published skill thuộc `skill-discovery`, sẽ làm sau. |
| Chọn cách mở rộng trước khi viết: Adopt, Configure, Extend hay Create | VISION | **Lấy** | VISION mục 4, bốn phương thức mở rộng. |
| Hướng dẫn viết skill: nạp theo tầng, giải thích "vì sao" thay vì viết hoa MUST, có ví dụ, định dạng đầu ra | C | **Lấy, viết lại** | Khớp với Skill Standard phần A. |
| Description hơi "chủ động" để agent không bỏ sót skill | C | **Lấy** | Cũng có trong ghi chú 2026 bạn đánh giá là tin cậy. |
| Ca kiểm tra "không nên kích hoạt" phải là ca gần giống, không phải ca hiển nhiên | C | **Lấy** | Giúp đáp ứng quy tắc B4 một cách có ý nghĩa. |
| Ghi nguồn khi nghiên cứu, chỉ trích dẫn nguồn đã mở đọc | A | **Lấy** | Khớp quy tắc B3 (`metadata.origin`). |
| Chạy thử có skill và không có skill, chấm điểm, benchmark, trang xem kết quả, tối ưu description | C | **Để cho `skill-evaluator`** | VISION tách `skill-evaluator` (P0) và `skill-improvement` (P1) thành skill riêng. Quy tắc B2: một skill làm một việc. |
| Dùng `claude -p`, subagent, hướng dẫn riêng cho Claude.ai và Cowork | C | **Bỏ** | VISION yêu cầu tương thích nhiều agent. Skill của base không được gắn với một agent. |
| Báo cáo nghiên cứu, OpenSpec bắt buộc, bắt buộc hỏi ít nhất 3 câu | A | **Bỏ** | Đây là quy tắc cách làm việc riêng, đã bỏ ở bước 4. |
| Registry, `make install`, cập nhật số đếm trong `ARCHITECTURE.md`, bộ nhớ `docs/ai` | A, B | **Bỏ** | Gắn với cấu trúc `prompt_base`. |
| Script scaffold riêng (`create_skill.py`) | B | **Bỏ ở v1** | Tạo một thư mục và một tệp từ mẫu thì agent tự làm được. Việc kiểm tra đã có `skills-ref validate` (B6). Tránh xây thừa. |
| Khung thân skill cố định (tối đa 150 dòng, mục "NEVER Do", bảng nạp chọn lọc…) | A | **Bỏ** | Khung này thiết kế cho skill ngôn ngữ lập trình, không hợp với mọi loại skill. |

## Đề xuất cho `skill-creator` v1

**Phạm vi:** chỉ **tạo** skill mới và **sửa** skill có sẵn cho đúng tiêu chuẩn. Phần đánh giá sâu chuyển sang `skill-evaluator`.

**Quy trình, không phụ thuộc agent nào:**
1. **Chọn cách mở rộng.** Nếu skill có sẵn hoặc chỉ cần đổi cấu hình là đủ, dừng lại và đề xuất cho người dùng.
2. **Hỏi ý định:** skill làm gì, khi nào kích hoạt, đầu ra thế nào. Xác định skill thuộc base, pack hay extension. Skill có cá nhân hóa thì thuộc extension (B1).
3. **Viết `SKILL.md` từ mẫu**, bằng tiếng Anh: frontmatter đúng A2, `metadata.version`, description nói rõ làm gì và khi nào dùng. Nội dung dài thì tách sang `references/`.
4. **Viết 3 ca kiểm tra** (B4): một ca nên kích hoạt, một ca gần giống nhưng không nên kích hoạt, và một đầu ra mong đợi.
5. **Kiểm tra:** chạy `skills-ref validate`, rồi đi qua checklist của Skill Standard.
6. **Cho người dùng xem và sửa.** Muốn đo hiệu quả thì chuyển sang `skill-evaluator`.

**Tệp dự kiến:**

```text
skills/skill-creator/
├── SKILL.md                  # quy trình 6 bước, mục tiêu dưới 150 dòng
├── assets/SKILL.template.md  # mẫu SKILL.md theo tiêu chuẩn
├── evals/cases.md            # 3 ca kiểm tra (câu 3)
├── evals/files/              # tệp mẫu cho các ca kiểm tra
└── references/writing-guide.md  # hướng dẫn viết skill
```

Mẫu `SKILL.md` đặt trong thư mục của skill, không đặt ở `core/templates/`. Lý do: khi được cài cho một agent, skill phải tự đủ, không được tham chiếu ra ngoài thư mục của nó (A4).

## Quyết định của người duy trì (2026-12-03)

Đồng ý cả bốn đề xuất bên dưới. Với câu 4: chỉ ghi `metadata.origin`, không gắn giấy phép Apache-2.0.

## Các câu hỏi đã trả lời

1. **Phạm vi v1:** chỉ tạo và sửa skill, còn đánh giá để `skill-evaluator` làm. Đồng ý không?
2. **Không viết script scaffold ở v1:** agent dùng mẫu, kiểm tra bằng `skills-ref`. Đồng ý không?
3. **Nơi lưu 3 ca kiểm tra tạm thời** (định dạng chính thức chốt ở `skill-evaluator`): đề xuất tệp `evals/cases.md` trong thư mục skill. Đồng ý không?
4. **Ghi nguồn:** quy tắc B3 yêu cầu giữ giấy phép của nguồn khi *lấy hoặc điều chỉnh* một skill. Ở đây mình viết mới theo ý tưởng, không chép văn bản của Anthropic, nên đề xuất coi đây là "tham khảo": ghi `metadata.origin` trỏ về hai nguồn để truy được, nhưng không gắn giấy phép Apache-2.0. Cách thận trọng hơn là ghi thêm `license: Apache-2.0` kèm chú thích nguồn. Bạn chọn cách nào?
