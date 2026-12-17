# Spec: Release `v0.1.0` (M2)

| | |
| --- | --- |
| Phục vụ | [ROADMAP](../../ROADMAP.md) mốc M2. [VISION](../../VISION.md) mục 5 (Success Criteria 4: "duy trì tính đơn giản … tiến hóa theo các tiêu chuẩn Agent Skills mới"). |
| Quy mô | Small |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08). Chưa implement; các câu hỏi trong tài liệu vẫn mở và cần trả lời trước khi bắt đầu chặng tương ứng. Chỉ bắt đầu sau khi M1 đạt cổng. |

## Goal

Một bản phát hành có tag, có ghi thay đổi, có chính sách bảo mật và hướng dẫn đóng góp, mà người khác có thể ghim và nâng cấp.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | Phiên bản của Foundation theo SemVer, tách khỏi `metadata.version` của từng skill. `0.x`: định dạng còn có thể đổi. Một thay đổi phá vỡ là thay đổi làm extension hay adapter đang dùng không chạy nữa. **Người dùng ghim Foundation chỉ bằng git tag** (`git checkout v0.1.0`); không có tệp `VERSION` và manifest D11 không ghi phiên bản Foundation. | Người dùng ghim Foundation khác với ghim một skill; một cơ chế ghim là đủ. |
| D2 | `CHANGELOG.md`: mỗi phiên bản liệt kê skill thêm, đổi version, bỏ; standard đổi; thay đổi phá vỡ. `v0.1.0` là **mốc gốc**: ghi trạng thái ban đầu (20 skill, 4 standard, adapter), không dựng lại lịch sử trước đó. (Người duy trì quyết ngày 2026-12-17: mốc gốc gồm 22 skill base, 4 standard, adapter và hai pack `general`, `engineering`, thay cho "20 skill".) | Đủ để người dùng biết nâng cấp có an toàn không. |
| D3 | `SECURITY.md`: cách báo lỗi bảo mật; phạm vi an toàn theo **hợp đồng chia theo nhóm skill** ở [pre-release-hardening, design mục 2](../pre-release-hardening/design.md#2-hợp-đồng-an-toàn) (cột bảo đảm / hướng dẫn / không hứa), trỏ tới `core/policies/`. Không chép bảng; chỉ trỏ tới. (Sửa ngày 2026-12-14, người duy trì duyệt cùng pre-release-hardening bản 2: lời hứa chung trước đây "không chạy mã của repository đích, không đọc secret" rộng hơn khả năng thực thi.) (Người duy trì quyết ngày 2026-12-17: kênh báo lỗi bảo mật là GitHub private vulnerability reporting.) | Skill chạy với quyền của người dùng. Chỉ hứa điều script bảo đảm hoặc ghi rõ là hướng dẫn. |
| D4 | `CONTRIBUTING.md`: trỏ tới `AGENTS.md`, Skill Standard, `make verify` và quy trình OpenSpec; không chép lại. | Phân cấp tài liệu. |
| D5 | Tag `v0.1.0` chỉ đặt khi `make verify` xanh trên đúng commit đó và người duy trì duyệt. Agent không tự tạo tag hay push. | `AGENTS.md`, quy tắc 7 và 8. |
| D6 | Xem lại các thứ đã hoãn ở chặng A (pre-commit, `.editorconfig`, linter Markdown); chỉ thêm nếu có lỗi thật mà chúng chặn được. | Chỉ tạo khi cần. |

## Depends on

- [pre-release-hardening](../pre-release-hardening/proposal.md) đã đóng (người duy trì, 2026-12-14: điều kiện của M2, làm song song với M1.4). Danh sách "Known limitations" và "Behavior changes" từ Phase 8 của spec đó đi vào `CHANGELOG.md` (D2).
- M1 đạt cổng. Riêng D3 cần `core/policies/`, được tạo ở chặng D; nếu chặng D chưa xong thì `SECURITY.md` chưa thể trỏ tới nó.

## Verify

- [ ] Cổng của M1 đạt (ROADMAP).
- [ ] pre-release-hardening đã đóng.
- [ ] `CHANGELOG.md`, `SECURITY.md`, `CONTRIBUTING.md` có ở gốc; link trỏ tới tệp có thật.
- [ ] `make verify` xanh trên commit sẽ gắn tag.
- [ ] Người duy trì duyệt và tự đặt tag.
