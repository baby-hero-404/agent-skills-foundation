# Tasks: đưa ca đánh giá ra khỏi thư mục skill

Mỗi bước chờ người duy trì duyệt rồi mới làm bước sau. Chỉ người duy trì ghi "đã duyệt".

## Phase 0: Duyệt proposal

- [ ] Người duy trì duyệt [proposal.md](proposal.md) và xác nhận hai điểm còn mở ở mục 7 (ngoại lệ hẹp cho báo cáo, câu chữ). *(chờ duyệt)*

## Phase 1: Sửa chuẩn

- [ ] Áp văn bản mục 4 (gồm câu ngoại lệ về cập nhật đường dẫn trong báo cáo) vào [skill-standard.md](../../../core/standards/skill-standard.md): B4, mẫu ca, đoạn `evals/`, B7, hàng B8 mới (tên skill duy nhất), checklist, dòng Status.
- [ ] Sửa D4 trong [shared-capability-packs](../shared-capability-packs/proposal.md) cho khớp (gỡ ghi chú "đề xuất đổi").
- [ ] `make verify-fast` xanh. Báo cáo; dừng chờ duyệt.

## Phase 2: Sửa công cụ

- [ ] `isolate.sh`: một công thức tìm thư mục ca; `unchanged` so sánh cả thư mục ca; cập nhật `isolate` test.
- [ ] `skill-evaluator`: SKILL.md, `references/` (gồm bản sao `case-format.md`), đường dẫn ca trong ví dụ; `make copies` xanh.
- [ ] `skill-creator`, `skill-audit`: nơi đặt và nơi tìm `cases.md`.
- [ ] `make validate`: kiểm tên skill duy nhất và tên `cases` bị cấm (E9, E4), kèm kiểm thử.
- [ ] `Makefile`: glob `TESTS` thêm `tests/*/*.test.sh`.
- [ ] Kiểm thử adapter: cả copy và symlink không hiện `evals/`.
- [ ] `make verify` xanh. Báo cáo; dừng chờ duyệt.

## Phase 3: Chuyển

- [ ] Viết script di chuyển (chạy khô, in danh sách, `git mv`) và kiểm thử.
- [ ] Chạy khô, người duy trì xem danh sách.
- [ ] Chạy thật. Chuyển các `*.test.sh` của script sang `tests/<tên skill>/` và sửa cách tìm script (từ gốc repo).
- [ ] Sửa đường dẫn trong README của pack, guide đánh giá, tasks của các OpenSpec.
- [ ] Cập nhật đường dẫn ca trong 36 báo cáo cũ ở `evals/<tên skill>/` bằng script có chạy khô: chỉ đổi chuỗi đường dẫn trỏ tới vị trí ca trong repo, thêm dòng ghi chú ở đầu mỗi báo cáo, không đổi kết quả hay trích dẫn; người duy trì xem diff trước khi áp.
- [ ] `make verify` xanh; số `*.test.sh` được chạy không giảm.

## Phase 4: Nghiệm thu

- [ ] Đối chiếu bảy tiêu chí ở mục 6 của proposal, ghi kết quả.
- [ ] Báo cáo; dừng chờ duyệt. Sau đó mới tiếp tục Phase B của shared-capability-packs.
