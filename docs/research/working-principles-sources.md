# R2 · Nguồn có sẵn cho working principles

**Đã duyệt (người duy trì, 2026-12-16) · 2026-12-16** · [VISION](../VISION.md) mục 4 (Adopt → Adapt → Build: "Muốn Build phải ghi lại đã tìm ở đâu và vì sao nguồn có sẵn không đạt"). Phase 0 của [working-principles](../openspecs/working-principles/tasks.md#phase-0-research-người-duy-trì-hoặc-agent-được-giao-một-lượt).

**Kết luận: Build, lấy ý từ hai nguồn MIT.** Không nguồn nào dùng nguyên được: nguồn tốt nhất chỉ nói về viết mã, dài hơn ngân sách của khối, và gộp luôn mức tự chủ (thuộc extension theo D5). W1…Wn được viết lại bằng lời của Foundation, ghi nguồn cảm hứng trong `core/policies/working-principles.md`. Không chép câu nào nguyên văn.

## 1. Đã tìm ở đâu

- Tìm web (2026-12-16): mẫu `CLAUDE.md` và `AGENTS.md` về hành vi agent, "verify before claiming done", "ask before".
- Đọc hai repository ứng viên ở commit dưới đây, bản clone nông trong thư mục tạm, không chạy gì trong đó.
- Các bài blog mẫu `AGENTS.md` (betterclaw.io, markdific.com, the-main-thread.com, agents-md.app) không ghi giấy phép cho nội dung mẫu, nên chỉ dùng để đối chiếu ý, không lấy câu.
- Trong repository này: pack `engineering` đã Adopt `verification-before-completion` ([pins.md](../../packs/engineering/pins.md)). Đó là skill, chỉ chạy khi được nạp, nên không thay được khối.

## 2. Ứng viên

| Nguồn | Commit, ngày | Giấy phép | Nội dung | Dùng được gì | Vì sao không Adopt |
| --- | --- | --- | --- | --- | --- |
| [multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) `CLAUDE.md` | `2c606141936f1eeef17fa3043a72095b4765b9c2`, 2026-04-20 | MIT, chỉ ghi trong `README.md` (không có tệp `LICENSE`); `SKILL.md` đi kèm ghi `license: MIT` | 65 dòng, 4 mục: Think Before Coding, Simplicity First, Surgical Changes, Goal-Driven Execution. Có thêm bản skill `karpathy-guidelines` | Bốn ý trùng khớp với nhóm "Base" trong bảng phân loại của proposal: nói giả định ra, chọn cách đơn giản, chỉ sửa phần cần sửa, đặt tiêu chí kiểm chứng rồi kiểm | Chỉ nói về viết mã; Foundation cũng phục vụ research, tài liệu. 65 dòng, gấp ba ngân sách của khối. "If uncertain, ask" là mức tự chủ (D5). Không có tệp `LICENSE` để giữ theo B3 |
| [TheRealSeanDonahoe/agents-md](https://github.com/TheRealSeanDonahoe/agents-md) `AGENTS.md` | `90c7198cfa97ff1868f0600952098fee7fc86ef9`, 2026-05-31 | MIT (tệp `LICENSE`) | 206 dòng, mẫu cho một project: non-negotiables, goal-driven execution, "When to ask, when to proceed", self-improvement loop, phần stack và lệnh để điền | Mục 8 "When to ask, when to proceed" là ví dụ tốt cho rule record mức tự chủ ở Phase 5 (chỉ lấy ý). Câu "Never report done based on a plausible-looking diff alone" khớp W về kiểm chứng | Là mẫu cho một project, có phần riêng của project. Quá dài cho khối luôn nạp. Trộn quy tắc phổ quát với sở thích làm việc |

## 3. Quan sát

- Cả hai nguồn đều có **bản skill** của cùng nội dung (`karpathy-guidelines`). Bản skill chỉ chạy khi `description` khớp ("Use when writing, reviewing, or refactoring code"), nên ngoài việc viết mã nó không có tác dụng. Đây là lý do proposal không chọn kênh skill (Non-goals).
- Cả hai nguồn tự nhận thiên về thận trọng ("bias toward caution over speed") và dặn tự cân nhắc với việc nhỏ. Foundation tách phần này ra: mức sàn ở base (P3, P4), mức tự chủ ở extension (D5).
- Không nguồn nào có ca kiểm chứng. Tiêu chí "đang có tác dụng" của nguồn thứ nhất ("fewer unnecessary changes in diffs…") là quan sát, không phải eval. D9 thay bằng ca A/B cho từng dòng.
