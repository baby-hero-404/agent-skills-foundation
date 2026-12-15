# Cross-agent Adapters

Adapter đưa skill của Foundation (hoặc extension) vào từng coding agent mà không tạo bản thứ hai để chỉnh sửa riêng, và nối `AGENTS.md` của repository đích vào file quy tắc mà agent đọc.

Tài liệu thiết kế: [design.md](../docs/openspecs/cross-agent-adapters/design.md). Bảng tương thích: [cross-agent-compatibility.md](../docs/architecture/cross-agent-compatibility.md).

## Sử dụng

```bash
# Xem trước những gì sẽ tạo trong project đích
bash adapters/adapter.sh install --agent claude-code --root /path/to/repo --dry-run

# Cài một skill cụ thể (mặc định cài toàn bộ skills/ của Foundation)
bash adapters/adapter.sh install --agent claude-code --root /path/to/repo --skill memory-management --yes

# Kiểm tra trạng thái manifest và liên kết
bash adapters/adapter.sh check --root /path/to/repo

# Thêm hai phép đo chỉ đọc: skill trùng tên ở scope personal của cùng agent, và số token metadata ước tính
bash adapters/adapter.sh check --root /path/to/repo --measure

# Gỡ adapter (giữ nguyên file của người dùng và file đã bị sửa)
bash adapters/adapter.sh uninstall --agent claude-code --root /path/to/repo --yes
```

- Phạm vi mặc định là `project`. Chỉ truyền `--scope personal` khi muốn cài vào thư mục `$HOME`.
- Chỉ dùng `--source <extension-skills-dir>` khi cài skill từ một extension, hoặc `--source packs/<tên>` khi cài một pack tùy chọn (ví dụ `packs/engineering`). Mỗi lần chạy nhận một `--source`: cài base rồi extension hoặc pack bằng các lệnh liên tiếp. Skill trùng tên với skill đã cài từ nguồn khác bị từ chối. Xem [extensions/README.md](../extensions/README.md) và [packs/engineering/README.md](../packs/engineering/README.md).
- Chạy bộ kiểm thử: `bash adapters/tests/adapter.test.sh`.
- Trạng thái từng agent nằm ở [bảng tương thích](../docs/architecture/cross-agent-compatibility.md). `Codex CLI` và `Antigravity` là `supported`. `Claude Code` cài và nạp skill được, nhưng việc nạp quy tắc của project (`AGENTS.md`) **chưa được xác minh**; đừng giả định quy tắc đó có hiệu lực.
