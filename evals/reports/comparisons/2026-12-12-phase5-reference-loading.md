# Pilot nạp reference theo mode

Phục vụ [VISION](../../../docs/VISION.md) mục 4.1, Phase 5 M1.1. **Chờ duyệt.**

Cùng fixture, Codex CLI 0.177.3, GPT-6 Luna reasoning medium và Docker. Hai ứng viên nạp heading theo nhánh đang dùng. Số byte là đầu ra của các nhóm heading tương ứng khi gọi trực tiếp helper có sẵn. Token là input đã gồm cache, cộng output. Một lượt mỗi bản.

| Skill và ca | Byte reference | Tổng token | Input cache | Lệnh shell |
| --- | ---: | ---: | ---: | ---: |
| `knowledge-management`, Case 3 | 23.649 → 17.453 | 102.999 → 173.907 | 88.960 → 153.984 | 7 → 10 |
| `knowledge-validation`, Case 2 | 19.296 → 9.526 | 142.838 → 157.749 | 116.864 → 134.272 | 7 → 8 |

Cả hai phiên bản thử đọc ít byte reference theo mode nhưng tổng token tăng trong lần đo. Số lần gọi shell cũng tăng. Giữ phiên bản hiện tại của hai skill và ưu tiên thử gom các lookup lặp lại bằng thao tác đã có, đo trên cùng fixture. Các helper Store dùng chung với mục đang do agent khác phụ trách nên pilot này chỉ thay cách đọc heading trong draft.

Riêng `skill-improvement` đã có thử nghiệm và báo cáo mới. Tiết kiệm của quick là giảm số lượt gọi trong điều kiện reuse hợp lệ. Số đo cache và token của mỗi mode cần báo riêng.
