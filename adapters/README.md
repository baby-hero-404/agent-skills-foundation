# Cross-agent Adapters

Adapter đưa skill của Foundation (hoặc extension) vào từng coding agent mà không tạo bản thứ hai để chỉnh sửa riêng, và nối `AGENTS.md` của repository đích vào file quy tắc mà agent đọc.

Tài liệu thiết kế: [design.md](../docs/openspecs/cross-agent-adapters/design.md). Bảng tương thích: [cross-agent-compatibility.md](../docs/architecture/cross-agent-compatibility.md).

## Sử dụng

```bash
# Xem trước những gì sẽ tạo trong project đích
bash adapters/adapter.sh install --agent claude-code --root /path/to/repo --dry-run

# Cài một skill cụ thể (mặc định cài toàn bộ skills/ của Foundation)
bash adapters/adapter.sh install --agent claude-code --root /path/to/repo --skill memory-management --yes

# Cài kèm khối working-principles (P1–P4, W1–W6) vào file quy tắc agent luôn nạp; hiện khối và diff trước khi ghi
bash adapters/adapter.sh install --agent codex --root /path/to/repo --principles

# Kiểm tra trạng thái manifest và liên kết
bash adapters/adapter.sh check --root /path/to/repo

# Thêm hai phép đo chỉ đọc: skill trùng tên ở scope personal của cùng agent, và số token metadata ước tính
bash adapters/adapter.sh check --root /path/to/repo --measure

# Gỡ adapter (giữ nguyên file của người dùng và file đã bị sửa)
bash adapters/adapter.sh uninstall --agent claude-code --root /path/to/repo --yes
```

- Phạm vi mặc định là `project` (`check`, `sync`, `uninstall` cũng nhận `--scope personal` để trỏ về `$HOME` khi không truyền `--root`). Chỉ truyền `--scope personal` khi muốn cài vào thư mục `$HOME`.
- Chỉ dùng `--source <extension-skills-dir>` khi cài skill từ một extension, hoặc `--source packs/<tên>` khi cài một pack tùy chọn (ví dụ `packs/engineering`). Có thể truyền nhiều `--source` trong cùng một lệnh (hoặc cài lần lượt từng nguồn); mặc định không truyền `--source` sẽ dùng `skills/` của Foundation. Skill trùng tên với skill đã cài từ nguồn khác (hoặc trùng giữa các `--source`) bị từ chối. Xem [extensions/README.md](../extensions/README.md) và [packs/engineering/README.md](../packs/engineering/README.md).
- **Khối working-principles** chỉ được ghi khi có `--principles`; `--yes` một mình không ghi nó. Scope `project` ghi vào `AGENTS.md` (tạo tệp nếu chưa có). Scope `personal`: Claude Code ghi tệp riêng `~/.claude/rules/working-principles.md`, Codex ghi vào `~/.codex/AGENTS.md`, Antigravity vào `~/.gemini/AGENTS.md`. Adapter từ chối khi tệp đích là symlink, marker hỏng, tệp trộn CRLF và LF, Codex có `AGENTS.override.md`, hoặc `CLAUDE_CONFIG_DIR`/`CODEX_HOME` trỏ nơi khác. Khối theo kiểu xuống dòng của tệp; gỡ khi khối còn ở cuối tệp trả lại tệp đúng từng byte. Sửa khối thì adapter không cập nhật hay gỡ nó nữa. Thiết kế: [design.md](../docs/openspecs/working-principles/design.md). Chưa smoke test trên agent thật.
- Chạy bộ kiểm thử: `bash tests/adapters/adapter.test.sh` và `bash tests/adapters/principles.test.sh`.

## Lối tắt qua `Makefile`

[Makefile](../Makefile) cung cấp năm target bọc sẵn `adapters/adapter.sh` (xem `make help`):

```bash
make install DRY_RUN=1          # Xem trước cài đặt mặc định (personal, 3 agent, skills + packs, kèm --principles)
make install YES=1              # Cài vào $HOME không cần nhắc từng agent
make reinstall YES=1            # Gỡ bản cài của adapter rồi cài lại (không tự xóa broken symlink ngoài adapter.sh)
make check                      # Kiểm tra manifest, symlink và block
make sync YES=1                 # Đồng bộ các skill cài ở chế độ copy
make uninstall YES=1            # Gỡ các mục do adapter quản lý
```

Biến có thể ghi đè trên dòng lệnh: `AGENTS` (`antigravity claude-code codex`), `SOURCES` (`skills packs/engineering packs/general`), `SCOPE` (`personal` khi không truyền `ROOT`, tự chuyển thành `project` khi có `ROOT`), `ROOT`, `SKILLS`, `MODE`, `PRINCIPLES` (`1`), `DRY_RUN` (`0`), `YES` (`0`), `MEASURE` (`0`).
- Trạng thái từng agent nằm ở [bảng tương thích](../docs/architecture/cross-agent-compatibility.md). `Codex CLI` và `Antigravity` là `supported`. `Claude Code` cài và nạp skill được, nhưng việc nạp quy tắc của project (`AGENTS.md`) **chưa được xác minh**; đừng giả định quy tắc đó có hiệu lực.
