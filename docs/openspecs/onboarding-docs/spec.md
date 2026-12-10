# Spec: Tài liệu giới thiệu và deliverable còn lại (chặng G)

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** việc của chặng G được theo dõi ở [m1-4-newcomer-guide](../m1-4-newcomer-guide/spec.md), thêm bước thử từ môi trường sạch. Các quyết định D1–D6 bên dưới vẫn là nguồn; nội dung giữ nguyên.

| | |
| --- | --- |
| Phục vụ | [ROADMAP](../../ROADMAP.md) chặng G. [VISION](../../VISION.md) mục 3 (`README.md`), mục 5 (Expected Deliverables: Research & Evidence Report, Foundational Skills Catalog, Skill Development & Maintenance Lifecycle, Target Repository Structure; Success Criteria 1). |
| Quy mô | Small |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08). Chưa implement; các câu hỏi trong tài liệu vẫn mở và cần trả lời trước khi bắt đầu chặng tương ứng. |

## Goal

Một người chưa từng thấy repository cài được Foundation trên agent của mình và bắt đầu dùng, chỉ bằng `README.md`. Mỗi deliverable còn thiếu của VISION mục 5 có một tài liệu.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | `README.md` ngắn, gồm: Foundation là gì (một đoạn), cài cho từng agent (lệnh adapter), 5 skill nên dùng đầu tiên, thêm skill riêng qua extension, gỡ cài, `make verify`. Chi tiết thì trỏ tới tài liệu khác, không chép lại. | Phân cấp tài liệu (VISION mục 6): không sao chép kiến thức. |
| D2 | `README.md` ghi rõ giới hạn của từng agent theo [bảng tương thích](../../architecture/cross-agent-compatibility.md). Với Claude Code: chấp nhận không validate thêm (quyết định của người duy trì, ROADMAP chặng C), nhưng việc nạp quy tắc của project chưa được xác minh. | Người dùng cần biết rủi ro trước khi tin agent làm theo `AGENTS.md`. |
| D3 | Catalog là **bảng viết tay**, mỗi skill một dòng: nhóm và priority (theo VISION mục 4; skill không có trong mục 4 thì ghi "chưa xếp nhóm" cho tới khi người duy trì quyết định), phiên bản, trạng thái đánh giá. Một script nhỏ theo B7 (kèm test) chỉ **kiểm**, không sinh: mọi skill trong `skills/` có đúng một dòng, và phiên bản trong bảng bằng `metadata.version` của `SKILL.md`. Script chạy trong `make verify`. | `SKILL.md` không chứa nhóm và priority, nên không sinh được hết bảng; kiểm tra tự động vẫn giữ bảng không lệch. |
| D4 | Research & Evidence Report là một trang trỏ tới các `docs/research/*-comparison.md`, mỗi tệp một dòng: skill, nguồn chính, quyết định chính. Không chép lại nội dung. | D1. |
| D5 | Skill Development & Maintenance Lifecycle: vòng discover → create → evaluate → improve → audit → compose, mỗi bước trỏ tới skill và standard tương ứng. | VISION mục 5. |
| D6 | Target Repository Structure viết sau chặng D–F, từ cấu trúc thật, có cột "khác VISION mục 3 ở đâu và vì sao". | Chỉ mô tả cái đã có (VISION mục 3: "chỉ tạo khi cần"). |

## Constraints

- Script kiểm catalog theo B7: chỉ đọc, không dùng mạng, có test thành công và thất bại, chạy trong `make verify`.
- `README.md` và catalog không chứa nội dung cá nhân hóa hay thông tin của project thử nghiệm (`AGENTS.md`, quy tắc 5).
- Ngôn ngữ của `README.md` theo câu hỏi 1 bên dưới.

## Verify

- [ ] Người duy trì làm theo `README.md` trên một máy hay thư mục sạch, cho từng agent, không cần tài liệu khác. Với Claude Code, mức kiểm theo quyết định đã chốt ở chặng C ([ROADMAP](../../ROADMAP.md)): cài chạy được là đủ, không cần smoke test cô lập; `README.md` ghi giới hạn đã nêu ở D2.
- [ ] Catalog khớp với 20 skill hiện có (và skill mới, nếu có); `make verify` bắt được khi lệch (nếu dùng script ở D3).
- [ ] Mỗi deliverable trong bảng "Expected Deliverables" của ROADMAP có một tài liệu.
- [ ] Mọi link tương đối trong các tài liệu mới trỏ tới tệp có thật.

## Câu hỏi cho người duy trì

1. `README.md` viết bằng tiếng Anh hay tiếng Việt? `AGENTS.md` quy định tài liệu bằng tiếng Việt, nhưng `README.md` là trang đầu cho người dùng bên ngoài, và skill viết bằng tiếng Anh (B5).
