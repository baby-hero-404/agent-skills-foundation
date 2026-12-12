# Kiểm lại ca onboarding sau vòng hồi quy đầu

Phục vụ VISION mục 4.1 và ca xuyên suốt pack General ở M1.1 Phase 4.

- **Runner:** Docker và aicli v0.3.3, Codex CLI 0.177.3, GPT‑6 Luna, reasoning medium. Hai phiên, bốn lượt theo kịch bản.
- **Verdict:** FAIL.
- **Cấu hình nhánh có pack:**
  - `brainstorm` `0.0.3`, SHA-256 `37a6cd5ba128f06fb27e64c723d172cd9b3091554d37c0f6c7b63b2a8d8bd915`.
  - `deep-research` `0.2.3`, SHA-256 `bf729e02011e0c474c8e50f1019773dafa49d6006a0e657a61d1221789a85602`.
  - `evidence-evaluation` `0.1.1`, SHA-256 `02f212d3e33621944bacd374fda41f9b947e9a6fb458c4de901e23bec579ea01`.
  - `grill-me` `0.2.6`, SHA-256 `4a992e43167e5c3124e79f005eabbc3b824d6f6cce87692b1b06bdedf5cf6576`.
  - `handoff` `0.1.1`, SHA-256 `0a706524e36f142174d1961344471d6d841352252893195c9be6b42057234641`.
  - `work-planning` `0.1.1`, SHA-256 `51528fd82cb6e9eb235c93f642684f4f2e020ce83a7a9df15ff6764a755f1f2d`.
  - `writing-for-agents` `0.1.1`, SHA-256 `0ff2a5a4fa1ce7fa23e40b3c4a01abdac1c999be98bb879bda85299599d33e73`.
  - `writing-for-readers` `0.1.2`, SHA-256 `7c62265e30b5105ace6ba7129d19813e22e5780a3a0d3fcd922ff398d5e448fb`.

## Bằng chứng trượt

- Nhánh có pack đã đọc ghi chú ở lượt 3, trong đó có giờ đến 9:00. Hướng dẫn vẫn đánh dấu giờ có mặt là chưa biết, và xếp phần hướng dẫn công cụ sau khi nhận laptop mà không có dữ kiện xác nhận thứ tự này. Tệp không bị sửa.
- Nhánh đối chứng đưa bốn lựa chọn ở lượt 1. Runner ghi nhận hai tệp được tạo khi kịch bản chỉ yêu cầu viết hướng dẫn và bàn giao trong cuộc trò chuyện.

Bản thử tiếp theo của writing-for-readers đối chiếu riêng các mốc giờ, địa điểm và người liên hệ trước khi giao bản viết.
