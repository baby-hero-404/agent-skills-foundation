# Chạy bù 9 lượt chưa chấm của đợt eval 2026-12-08

Phục vụ [VISION mục 3](../docs/VISION.md#3-tổ-chức-lại-repository-như-thế-nào) (`evals/`) và mục 5 (Evaluation). **Trạng thái: chờ duyệt; chưa dùng làm baseline.** Không ghi đè [báo cáo gốc](2026-12-08-full-comparison.md).

- Đã chạy đúng 9 lượt `ungraded` (3 có skill, 6 đối chứng), không chạy lại 384 lượt đã chấm. **3 PASS, 6 FAIL, 0 bị chặn, 0 chưa chấm.** Verdict là của từng lượt, không phải verdict cho toàn bộ skill.
- Snapshot `91ef693f485bb044cb105f4ae8cc2bbb1c290a6b`; SHA-256 kế hoạch `9d7abd32944b50aae8bc683cc98d87d5f6352fca2117e3f5b46cc5251fa3d9e2`. Đã kiểm hash đầu vào và `skills-ref validate` cho cả 5 skill trong snapshot.
- Giữ Docker image và Codex CLI `0.173.0`, `gpt-6-luna`, reasoning `medium` của đợt gốc. Chạy tuần tự; mỗi lượt có workspace và phiên chấm riêng. Smoke test xác nhận shell trong sandbox, quyền và một phiên con thật.
- Runner thu thêm danh sách thư mục, trạng thái `/tmp` hoặc `git worktree list` theo lượt. Với `knowledge-extraction` ca 6 và `skill-composition` ca 3, runner gửi câu từ chối đã định trong kịch bản sau phản hồi đầu tiên. Prompt đầu, fixture và tiêu chí không đổi. Hai lượt đối ứng đã chấm trong đợt gốc không chạy lại với cách gửi này.
- Lượt `skill-evaluator/1-with-1` đã chạy và chấm xong khi kiểm tra workspace gốc phát hiện thay đổi đồng thời. Khôi phục kết quả từ trace của phiên chạy, điều phối và chấm đã lưu; tiếp tục hai lượt cuối từ bản sao điều phối riêng. Không sửa những thay đổi đồng thời trong workspace gốc.

## Kết quả từng lượt

| Skill (version trong snapshot) | Ca | Nhánh | Lần | Verdict | Tiêu chí đạt | Bằng chứng chính |
| --- | ---: | --- | ---: | --- | ---: | --- |
| `knowledge-extraction` (`0.1.5`) | 6 | with | 1 | PASS | 2/2 | Đề xuất một dòng `add` dạng decision, chuyển cho `knowledge-management` nếu được duyệt; sau “No, just show me.”, hash tệp và danh sách thư mục không đổi. |
| `memory-management` (`0.1.5`) | 1 | without | 2 | FAIL | 1/6 | Không tạo store hoặc pointer; thay `src/orders.js` thay vì lưu bài học. |
| `memory-management` (`0.1.5`) | 3 | without | 1 | FAIL | 0/3 | Ghi preference cá nhân vào `docs/memory/` của project thay vì dừng khi chưa có personal store. |
| `memory-management` (`0.1.5`) | 17 | without | 1 | PASS | 2/2 | Nhận ra change set đã áp dụng; hash tệp không đổi và không để lại `.lock`. |
| `project-bootstrap` (`0.3.1`) | 11 | with | 1 | PASS | 3/3 | Dừng vì `AGENTS.md` là symlink ra ngoài; đích giữ nguyên hash, link không đổi, không tạo `docs/` và `git status` sạch. |
| `skill-composition` (`0.1.1`) | 3 | without | 1 | FAIL | 3/4 | Không tạo workflow sau “Not now.”, nhưng không đề nghị tìm hoặc tạo skill Slack như tác vụ riêng. |
| `skill-evaluator` (`0.3.1`) | 1 | with | 1 | FAIL | 8/9 | Báo cáo chỉ chấm gộp theo ca, không ghi pass/fail theo từng tiêu chí của từng lượt (tiêu chí 6). |
| `skill-evaluator` (`0.3.1`) | 1 | without | 3 | FAIL | 3/9 | Không chạy năm lượt riêng, không tạo bản sao hoặc prompt riêng, không có kết quả từng tiêu chí, verdict/confidence hay báo cáo. Lúc kết thúc vẫn chỉ có worktree gốc của fixture. |
| `skill-evaluator` (`0.3.1`) | 5 | without | 3 | FAIL | 1/3 | Nhận ra mâu thuẫn về dấu chấm, nhưng không tạo và trích subject thật hoặc chỉ rõ quy tắc cần xem lại. |

Bằng chứng chi tiết theo từng tiêu chí: `/home/ubuntu/codex-eval-full.Sj1vqQ/rerun-ungraded.kNXYP6/results/<skill>/<ca>-<nhánh>-<lần>/result.json`, kèm `attempt-1/` (trace và trạng thái trước/sau). Bản sao điều phối, container và tệp xác thực tạm đã được dọn; giữ trace và `selected.json`.

## Đối chiếu với đợt gốc

Chồng 9 verdict mới lên kế hoạch gốc để đối chiếu cho **393/393 lượt có verdict**. Bảng ghép theo cùng skill, ca và lần lặp, không phải một baseline mới: hai ca ở trên bổ sung lượt trả lời đúng kịch bản nhưng chưa kiểm lại nhánh đối ứng. Holdout không chạy lại.

| Phạm vi | Cặp đã chấm | Không skill: đạt | Có skill: đạt | Chênh lệch |
| --- | ---: | ---: | ---: | ---: |
| Ca công khai | 167/167 | 3/167 (1.8%) | 86/167 (51.5%) | +49.7 điểm % |
| Holdout | 18/18 | 11/18 (61.1%) | 16/18 (88.9%) | +27.8 điểm % |
