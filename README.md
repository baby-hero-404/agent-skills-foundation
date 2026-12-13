# Agent Skills Foundation

Một repository giúp bạn tạo ra, phát triển, cá nhân hóa và duy trì những skill chất lượng cho coding agent. Phần gốc (**base**) không chứa cá nhân hóa: nó cung cấp 21 skill nền (20 skill của VISION mục 4 và `project-foundation` để chuẩn bị một project trước khi triển khai, theo vòng đời ở mục 6), các tiêu chuẩn, công cụ kiểm tra và cách cài vào agent. Phần của riêng bạn nằm ngoài base, trong một **extension**.

Mục tiêu và nguyên tắc: [docs/VISION.md](docs/VISION.md). Quy tắc làm việc của agent trong repository này: [AGENTS.md](AGENTS.md).

> **Trạng thái:** chưa phát hành (chưa có `v0.1.0`). Mọi báo cáo đánh giá ở độ tin cậy `limited` (một lượt cho mỗi ca). Xem [catalog](docs/catalog.md) và [giới hạn của bằng chứng](docs/openspecs/m1-1-evals/tasks.md#giới-hạn-đã-biết-của-bằng-chứng).

## Cài vào một project

Cần `bash`, `git` và `python3`, cùng agent bạn dùng. Clone repository vào một thư mục cố định rồi chạy từ thư mục đó:

```bash
bash adapters/adapter.sh install --agent <codex|antigravity|claude-code> --root /đường/dẫn/project --dry-run   # xem trước
bash adapters/adapter.sh install --agent <codex|antigravity|claude-code> --root /đường/dẫn/project --yes
bash adapters/adapter.sh check --root /đường/dẫn/project
```

- Mặc định cài bằng **symlink** về thư mục bạn đã clone; đừng xóa hay di chuyển nó sau khi cài. Thêm `--mode copy` nếu muốn bản sao độc lập (và khi cài trong container).
- Thêm `--scope personal` để cài cho cả máy (vào `$HOME`), `--skill <tên>` để cài một skill, `--source packs/general` hoặc `--source packs/engineering` để cài một pack.
- Cập nhật sau khi `git pull` Foundation: `adapter.sh sync`. Chi tiết: [adapters/README.md](adapters/README.md).

### Giới hạn của từng agent

Theo [bảng tương thích](docs/architecture/cross-agent-compatibility.md):

| Agent | Trạng thái | Cần biết |
| --- | --- | --- |
| **Codex CLI** | `supported` | Codex chỉ đưa model tên skill, không có mô tả: một câu hỏi thường có thể không kích hoạt skill. Gọi skill bằng tên kèm `$`, ví dụ `$project-analysis` ([giới hạn đã quan sát](docs/architecture/cross-agent-compatibility.md#21-giới-hạn-quan-sát-khi-dùng-skill)). |
| **Antigravity** | `supported` | Cài vào `.agents/skills/`; phạm vi `personal` dùng `~/.gemini/config/skills/`. |
| **Claude Code** | `blocked/unverified` | Cài và nạp skill chạy được. **Việc nạp quy tắc của project (`AGENTS.md`) chưa được xác minh**: đừng cho rằng agent đã đọc nó. |

## Năm skill nên dùng trước

| Skill | Dùng khi |
| --- | --- |
| `project-bootstrap` | Muốn agent hiểu một project có sẵn: dựng `docs/project-context.md` (hỏi trước khi ghi). |
| `project-analysis` | Cần biết stack, lệnh, cấu trúc của một repository, kèm tệp và dòng làm bằng chứng. Không chạy lệnh nào của project. |
| `rule-discovery` | Muốn gom các quy tắc của project có bằng chứng. |
| `knowledge-management` | Muốn ghi lại một quyết định, thuật ngữ hay sự kiện kèm nguồn. |
| `memory-management` | Muốn agent nhớ một bài học hay sở thích qua các phiên. |

Danh sách đủ các skill base, nhóm, phiên bản và trạng thái đánh giá: [docs/catalog.md](docs/catalog.md). Pack tùy chọn: [general](packs/general/README.md) và [engineering](packs/engineering/README.md). Ví dụ chạy thử: [examples/project-context](examples/project-context/README.md) và [examples/starter-profile](examples/starter-profile/README.md).

## Thêm skill của riêng bạn

Không sửa `core/` hay `skills/`. Làm trong một extension, cạnh repository này: thử lần lượt Adopt, Configure, Extend, Create. Hướng dẫn: [extensions/README.md](extensions/README.md); mẫu để chép: [extensions/example/](extensions/example/README.md). Hai skill giúp việc này: `skill-discovery` và `skill-creator`. Vòng phát triển và duy trì một skill: [docs/lifecycle.md](docs/lifecycle.md).

## Gỡ cài

```bash
bash adapters/adapter.sh uninstall --agent <id> --root /đường/dẫn/project --yes
```

Lệnh này giữ nguyên tệp của bạn và các tệp bạn đã sửa.

## Kiểm tra repository

- `make verify`: toàn bộ kiểm tra tĩnh và test (không chạy đánh giá bằng LLM).
- `make verify-fast`: chỉ kiểm skill, bản sao dùng chung, pin của pack và catalog (khi chỉ sửa Markdown).
- `make verify` cần `skills-ref`; cách cài ở [core/standards/skill-standard.md](core/standards/skill-standard.md#using-skills-ref). Không cần nó để dùng skill.

## Tài liệu

| Muốn biết | Đọc |
| --- | --- |
| Vì sao có repository này, và nguyên tắc | [docs/VISION.md](docs/VISION.md) |
| Cấu trúc thư mục và chỗ khác VISION | [docs/repository-structure.md](docs/repository-structure.md) |
| Nghiên cứu nguồn đã làm trước khi viết từng skill | [docs/research-report.md](docs/research-report.md) |
| Bắt đầu một project mới (kể cả chưa có repository): skill `project-foundation` lập báo cáo nền tảng, đối chiếu bốn cổng, soạn tài liệu còn thiếu khi bạn duyệt | [skills/project-foundation/SKILL.md](skills/project-foundation/SKILL.md), [hướng dẫn](docs/guides/project-foundation-report.md) |
| Cách chạy đánh giá skill | [docs/guides/skill-evaluation.md](docs/guides/skill-evaluation.md) |
| Lộ trình và các mốc | [docs/ROADMAP.md](docs/ROADMAP.md) |

Giấy phép: [LICENSE](LICENSE) (MIT).
