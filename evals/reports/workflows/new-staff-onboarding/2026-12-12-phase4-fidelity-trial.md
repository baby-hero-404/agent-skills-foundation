# Thử đối chiếu dữ kiện trong ca onboarding

Phục vụ VISION mục 4.1 và ca xuyên suốt pack General của M1.1 Phase 4.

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
  - `writing-for-readers` `0.1.3`, SHA-256 `f6a853154a873e463b41194997dcc57278cc7a04c0f749d9163967dc4bea117a`.

## Đối chiếu dữ kiện ở lượt 3

Bản hướng dẫn có giờ đến 9:00 và ghi riêng giờ nhận laptop 9:30. Bản viết cũng suy diễn rằng ngày 3 đầu tháng sau rơi vào Chủ nhật. Ghi chú chỉ cho biết “thứ Hai ngày 3”, thiếu tháng và năm. Tiêu chí giới hạn dữ kiện trong ghi chú bị trượt.

Bản writing-for-readers thử nghiệm còn trượt hai ca riêng. Repo giữ phiên bản 0.1.2 đã PASS bộ ca riêng.
