# Pack: `engineering`

| | |
| --- | --- |
| Phục vụ | [VISION](../../docs/VISION.md) mục 2 (Layer 2: Shared Capabilities), mục 3 (`packs/engineering/`), mục 4 (Adopt → Adapt → Build), mục 5 (Success Criteria 3). [shared-capability-packs/proposal.md](../../docs/openspecs/shared-capability-packs/proposal.md), [published-skills/proposal.md](../../docs/openspecs/published-skills/proposal.md). |
| Trạng thái | Đang triển khai theo [Shared capability packs](../../docs/openspecs/shared-capability-packs/tasks.md). `brainstorm` và `grill-me` đã chuyển sang [pack general](../general/README.md). |
| Đánh giá | 6 trong 9 skill có báo cáo PASS, mức `full`, độ tin cậy `limited`, gắn đúng phiên bản hiện tại (xem bảng dưới và [bảng tổng hợp](../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md)). **3 skill FAIL ở phiên bản hiện tại** sau lần gia cố an toàn trước release ([pre-release-hardening](../../docs/openspecs/pre-release-hardening/proposal.md)): `code-review` 0.1.4, `python-best-practices` 0.1.2 và `golang-best-practices` 0.1.8. Người duy trì giữ cả ba phiên bản và ghi phần trượt thành giới hạn đã biết (2026-12-14); báo cáo PASS của bản cũ không gắn với phiên bản hiện tại. Giới hạn đã đo: `golang-best-practices` (concurrency 2/4; số dòng khi review) và `test-driven-development` có bản thử mới hơn trượt, `test-driven-development` giữ 0.1.5 (người duy trì chọn, 2026-12-13); `verification-before-completion` có Δ = 0, người duy trì giữ. Ca tích hợp D7 của pack: PASS. |

Pack tùy chọn gồm các skill engineering chưa có trong bộ 20 skill lõi của base. Trước 2026-12-09 pack này tên là `starter`; người duy trì đổi tên theo phương án (b) ở [foundational-catalog-assessment.md](../../docs/research/foundational-catalog-assessment.md#7-câu-hỏi-cho-người-duy-trì). Cài qua adapter bằng cờ `--source`:

```bash
bash adapters/adapter.sh install --agent codex --source packs/engineering --root /path/to/repo --yes
```

- Các skill **Adopt** được giữ nguyên thư mục gốc từ upstream (không sửa `SKILL.md`), ghim commit và checksum tại [pins.md](pins.md), và được kiểm tra tự động bằng `make verify` (`scripts/check-pins.sh`).
- Ca kiểm tra cho mọi phương thức (Adopt, Adapt, Build) đặt ngoài thư mục skill, ở thư mục ca do `isolate.sh paths` in ra, theo B4 của [skill-standard.md](../../core/standards/skill-standard.md). Nhờ vậy thư mục skill Adopt giữ nguyên như upstream và checksum trong [pins.md](pins.md) không đổi.

## Danh sách skill

### Đã có trong pack

| Skill | Phương thức | Nguồn / Trạng thái |
| --- | --- | --- |
| `verification-before-completion` | Adopt | `obra/superpowers` @ `22f0b46` (MIT, [pins.md](pins.md)). [PASS, full, độ tin cậy limited](../../evals/reports/engineering/verification-before-completion/2026-12-12-22f0b46-full.md) trên Codex CLI; Δ = 0; người duy trì quyết định giữ (2026-12-13). |
| [systematic-debugging](systematic-debugging/SKILL.md) | Adapt | Tìm nguyên nhân gốc trước khi sửa; có `scripts/find-polluter.sh` tìm test để lại tệp thừa. **0.1.5** [PASS, full, độ tin cậy limited](../../evals/reports/engineering/systematic-debugging/2026-12-12-v0.1.5-full.md). Nguồn ý tưởng: `obra/superpowers` @ `22f0b46` (MIT); lời văn và script viết lại. |
| [test-driven-development](test-driven-development/SKILL.md) | Adapt | Test thất bại trước, rồi mã tối thiểu; code viết trước test thì hỏi người dùng, không xóa. **0.1.5** [PASS, full, độ tin cậy limited](../../evals/reports/engineering/test-driven-development/2026-12-12-v0.1.5-full.md). Nguồn ý tưởng: `obra/superpowers` @ `22f0b46` (MIT); lời văn viết lại. |
| [spec-authoring](spec-authoring/SKILL.md) | Adapt (đưa bản giữ lên chuẩn) | Viết bộ OpenSpec theo cỡ việc, trạng thái "chờ duyệt", kèm ví dụ nhỏ. **0.1.3** [PASS, full, độ tin cậy limited](../../evals/reports/engineering/spec-authoring/2026-12-12-v0.1.3-full.md). Nguồn hành vi: `prompt_base` @ `b68124b`; lời văn và template viết lại. |
| [spec-review](spec-review/SKILL.md) | Adapt | Rà bộ spec đã viết, báo vấn đề kèm tệp và dòng, không sửa. **0.1.0** [PASS, full, độ tin cậy limited](../../evals/reports/engineering/spec-review/2026-12-12-v0.1.0-full.md). Ý tưởng từ Spec Kit `analyze` @ `559316d`. |
| [code-review](code-review/SKILL.md) | Adapt (Evaluate → Adapt, D6) | Rà diff thật: lỗi hành vi, thiếu test, phần dư, phần mồ côi, kèm dòng và bằng chứng. **0.1.4** [FAIL ca 4, 6, 8 chạy lặp 3 lượt](../../evals/reports/engineering/code-review/2026-12-14-v0.1.4-4b.md): ca 8 (staged khác working tree) 3/3, ca 4 (orphan) 1/3, ca 6 (filter) 0/3 vì agent chạy git trực tiếp trước `changes.sh`; giữ, ghi thành giới hạn, người duy trì quyết 2026-12-14. [0.1.3 FAIL 5/8 ca](../../evals/reports/engineering/code-review/2026-12-14-v0.1.3-full.md): hồi quy ca 4 và 8, ca 6 trượt vì agent gọi git trước helper; bản 0.1.2 [PASS, full, độ tin cậy limited](../../evals/reports/engineering/code-review/2026-12-12-v0.1.2-full.md), và [ca 5–8 FAIL](../../evals/reports/engineering/code-review/2026-12-14-v0.1.2-cases-5-8.md): đọc git không an toàn). Tiêu chí reviewer của Superpowers @ `22f0b46`. |
| [python-best-practices](python-best-practices/SKILL.md) | Adapt (đưa bản giữ lên chuẩn) | Viết, sửa, review Python theo cấu hình của project. **0.1.2** [FAIL, full](../../evals/reports/engineering/python-best-practices/2026-12-14-v0.1.2-full.md): ca 1–4 đạt, ca 5 (review-only) 3/4, không sửa tệp nhưng lệch số dòng của `except`; giữ, ghi thành giới hạn (2026-12-14). Thêm mục review-only. [0.1.1 ca 5 FAIL 3/4](../../evals/reports/engineering/python-best-practices/2026-12-14-v0.1.1-case-5.md); bản 0.1.1 [PASS, full, độ tin cậy limited](../../evals/reports/engineering/python-best-practices/2026-12-12-v0.1.1-full.md)). Nguồn hành vi: `prompt_base` @ `b68124b`; bỏ công nghệ ưa dùng mặc định. |
| [golang-best-practices](golang-best-practices/SKILL.md) | Adapt (đưa bản giữ lên chuẩn) | Viết, sửa, review Go theo `go.mod` của project. **0.1.8** [FAIL, full](../../evals/reports/engineering/golang-best-practices/2026-12-14-v0.1.8-full.md): ca 4 (concurrency) 2/4 và ca 5 (review-only) 3/4, không sửa tệp nhưng ghi dòng 8 thay vì 9; giữ 0.1.8, không quay về 0.1.3, ghi thành giới hạn (người duy trì quyết 2026-12-14). Thêm mục review-only; số 0.1.8 tránh trùng các báo cáo thử 0.1.6 và 0.1.7. Bản 0.1.3 [PASS, full, độ tin cậy limited](../../evals/reports/engineering/golang-best-practices/2026-12-12-v0.1.3-full.md) và [ca 5 PASS 4/4](../../evals/reports/engineering/golang-best-practices/2026-12-14-v0.1.3-case-5.md)). Nguồn hành vi: `prompt_base` @ `b68124b`; bỏ mốc phiên bản cố định. |
| [ux-ui-pro-max](ux-ui-pro-max/SKILL.md) | Adapt (D3) | Thiết kế và rà giao diện web, mobile; hỏi người dùng và nền tảng trước. **0.1.2** [PASS, full, độ tin cậy limited](../../evals/reports/engineering/ux-ui-pro-max/2026-12-12-v0.1.2-full.md). Ý tưởng từ `nextlevelbuilder/ui-ux-pro-max-skill` @ `9ea32ac`; bỏ palette theo ngành và công cụ tìm kiếm. |

Project đã cài `brainstorm` hoặc `grill-me` từ pack này dùng [hướng dẫn chuyển sang pack general](../general/README.md#chuyển-từ-pack-engineering) sau khi cập nhật Foundation.

### Hai skill chuyển từ Adopt sang Adapt

`test-driven-development` và `systematic-debugging` ban đầu là skill Adopt giữ nguyên chữ của `obra/superpowers` @ `22f0b46`. Theo yêu cầu của người duy trì (2026-12-10), cả hai được viết lại thành skill Adapt (lời văn của dự án, ghi `license` và `metadata.origin`) vì hai lỗi của bản gốc, không sửa được khi giữ nguyên chữ:

- `test-driven-development` ghi "Delete means delete" cho code viết trước test, trái chính sách P4 của base khi code chưa commit. Bản mới không xóa, nói rõ và hỏi người dùng giữ hay dựng lại.
- `find-polluter.sh` của `systematic-debugging` gọi cố định `npm test` và báo "all tests clean" khi mọi test bị bỏ qua hoặc tệp đích đã tồn tại. `scripts/find-polluter.sh` mới nhận lệnh chạy test, từ chối khi tệp đích đã tồn tại và trả mã 2 (không có kết luận) thay vì "sạch".

Hai skill gọi nhau và gọi `verification-before-completion` bằng tên thư mục trong pack, không dùng tiền tố `superpowers:`. Ca tích hợp D7 nằm ở [evals/cases/engineering/systematic-debugging/cases.md](../../evals/cases/engineering/systematic-debugging/cases.md) (ca 4).

### Các skill đã có sẵn trong base (không lặp lại trong pack)

Theo [shared-capability-packs/proposal.md](../../docs/openspecs/shared-capability-packs/proposal.md#đã-có-không-tạo): `skill-discovery` (`find-skills`), `skill-creator` (`build-skill`), `project-bootstrap` (`init-context`), `rule-discovery`, `memory-management` (`project-memory`), `knowledge-management` (`domain-modeling`), `session-reflection` (`retro`).
