# Pack: `engineering`

| | |
| --- | --- |
| Phục vụ | [VISION](../../docs/VISION.md) mục 2 (Layer 2: Shared Capabilities), mục 3 (`packs/engineering/`), mục 4 (Adopt → Adapt → Build), mục 5 (Success Criteria 3). [starter-profile/spec.md](../../docs/openspecs/starter-profile/spec.md), [published-skills/proposal.md](../../docs/openspecs/published-skills/proposal.md). |
| Trạng thái | Đang xây từng đợt theo [starter-profile/spec.md](../../docs/openspecs/starter-profile/spec.md#L99-L112) (Đợt 1: `verification-before-completion`; Đợt 2: `brainstorm` và `grill-me` đã đánh giá 09/12, đều FAIL chờ duyệt; xem báo cáo ở từng dòng bên dưới). |

Pack tùy chọn gồm các skill engineering chưa có trong bộ 20 skill lõi của base. Trước 2026-12-09 pack này tên là `starter`; người duy trì đổi tên theo phương án (b) ở [foundational-catalog-assessment.md](../../docs/research/foundational-catalog-assessment.md#7-câu-hỏi-cho-người-duy-trì). Cài qua adapter bằng cờ `--source`:

```bash
bash adapters/adapter.sh install --agent codex --source packs/engineering --root /path/to/repo --yes
```

- Các skill **Adopt** được giữ nguyên thư mục gốc từ upstream (không sửa `SKILL.md`), ghim commit và checksum tại [pins.md](pins.md), và được kiểm tra tự động bằng `make verify` (`scripts/check-pins.sh`).
- Chỗ đặt ca kiểm tra phụ thuộc phương thức:
  - **Adopt:** `packs/engineering/evals/<skill-name>/cases.md`, ngoài thư mục skill, để thư mục skill giữ nguyên như upstream và checksum trong [pins.md](pins.md) còn đúng.
  - **Adapt hoặc Create:** `<skill-name>/evals/cases.md`, trong thư mục skill, theo B4 của [skill-standard.md](../../core/standards/skill-standard.md). Ca kiểm tra đi cùng skill khi cài.

## Danh sách skill

### Đã có trong pack

| Skill | Phương thức | Nguồn / Trạng thái |
| --- | --- | --- |
| `verification-before-completion` | Adopt | `obra/superpowers` @ `22f0b46` (MIT, [pins.md](pins.md)) |
| `brainstorm` | Adapt | Viết lại từ ý của `obra/superpowers` `brainstorming` @ `22f0b46` (MIT) và bản `prompt_base` @ `b70da65`; bỏ gate `writing-plans`, đường dẫn `docs/superpowers/` và server trình duyệt. Đánh giá 09/12: [0.1.0 full](../../evals/brainstorm/2026-12-09.md) FAIL; [0.1.1 quick](../../evals/brainstorm/2026-12-09-luna-quick.md) FAIL (ca 1 C4: nhãn `unknown` cho thứ README nói không có); [0.1.2 quick, ca 1](../../evals/brainstorm/2026-12-09-v0.1.2-case-1-quick.md) FAIL 6/7 (cùng lỗi C4). Chờ duyệt |
| `grill-me` | Adapt | Viết lại từ `grill-me` và `grilling` của `prompt_base` @ `b68124b` (gộp hai skill thành một; bỏ tham chiếu quy tắc R5/R6 và `docs/ai/`; mỗi lượt một câu hỏi). Đánh giá 09/12: [0.1.1 full](../../evals/grill-me/2026-12-09-v0.1.1-full.md) FAIL (ca 2 thiếu `Your calls`); [0.1.2 quick](../../evals/grill-me/2026-12-09-v0.1.2-case-2-quick.md) FAIL (ca 2: nhãn `Decided` sai, thiếu `Assumptions`); [0.1.3 quick](../../evals/grill-me/2026-12-09-v0.1.3-case-2-quick.md) FAIL 5/6 (ca 2: ba quyết định giao agent vẫn nằm ở `Decided`). Chờ duyệt |

### Các skill đã có sẵn trong base (không lặp lại trong pack)

Theo [starter-profile/spec.md](../../docs/openspecs/starter-profile/spec.md#L14-L26): `skill-discovery` (`find-skills`), `skill-creator` (`build-skill`), `project-bootstrap` (`init-context`), `rule-discovery`, `memory-management` (`project-memory`), `knowledge-management` (`domain-modeling`), `session-reflection` (`retro`).
