# Pack: `starter`

| | |
| --- | --- |
| Phục vụ | [VISION](../../docs/VISION.md) mục 2 (Layer 2: Shared Capabilities), mục 3 (`packs/`), mục 5 (Success Criteria 3). [starter-profile/spec.md](../../docs/openspecs/starter-profile/spec.md), [published-skills/proposal.md](../../docs/openspecs/published-skills/proposal.md). |
| Trạng thái | Đang xây từng đợt theo [starter-profile/spec.md](../../docs/openspecs/starter-profile/spec.md#L99-L112) (Đợt 1: `verification-before-completion`). |

Pack tùy chọn gồm các skill khởi đầu chưa có trong bộ 20 skill lõi của base. Cài qua adapter bằng cờ `--source`:

```bash
bash adapters/adapter.sh install --agent codex --source packs/starter --root /path/to/repo --yes
```

- Các skill **Adopt** được giữ nguyên thư mục gốc từ upstream (không sửa `SKILL.md`), ghim commit và checksum tại [pins.md](pins.md), và được kiểm tra tự động bằng `make verify` (`scripts/check-pins.sh`).
- Ca kiểm tra của các skill Adopt đặt tại `packs/starter/evals/<skill-name>/cases.md`.

## Danh sách skill

### Đã có trong pack

| Skill | Phương thức | Nguồn / Trạng thái |
| --- | --- | --- |
| `verification-before-completion` | Adopt | `obra/superpowers` @ `22f0b46` (MIT, [pins.md](pins.md)) |

### Các skill đã có sẵn trong base (không lặp lại trong pack)

Theo [starter-profile/spec.md](../../docs/openspecs/starter-profile/spec.md#L14-L26): `skill-discovery` (`find-skills`), `skill-creator` (`build-skill`), `project-bootstrap` (`init-context`), `rule-discovery`, `memory-management` (`project-memory`), `knowledge-management` (`domain-modeling`), `session-reflection` (`retro`).
