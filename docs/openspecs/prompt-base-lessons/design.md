# Design: tool manager (T1)

| Mục | Nội dung |
| --- | --- |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-15). Viết sau buổi grill Phase 4 ngày 2026-12-15. Người duy trì yêu cầu bắt đầu Phase 4 khi Phase 3 còn chờ eval (2026-12-15). |
| Phục vụ | [VISION](../../VISION.md) mục 2 (Layer 2, Shared Capabilities) và mục 5: chỉ bổ sung công cụ khi cần, giữ quyền kiểm soát ở người dùng. |
| Quyết định gốc | D6, D20–D23, D26 và D28–D29 ở [proposal.md](proposal.md#decisions). Hành vi phải có: T1 ở [specs.md](specs.md#t1--tool-manager-d6-d20-d21). |
| Research | [Tool và toolset](../../research/developer-tools.md), [telemetry](../../research/tool-privacy-and-telemetry.md), [context và routing](../../research/skill-context-and-routing.md), [xác minh D21 của agent-browser](../../research/agent-browser-telemetry.md). |

## 1. Kết quả buổi grill (người duy trì chọn, 2026-12-15)

| Nhánh | Câu hỏi | Lựa chọn |
| --- | --- | --- |
| D21 | Phạm vi | **Mọi gửi tự phát.** Mọi request tool tự gửi mà lệnh người dùng chạy không cần đều phải tắt được; không tắt được thì Foundation không quản lý. Probe kiểm mạng không mang dữ liệu chỉ ghi vào catalog. |
| D21 | User-Agent khi tải gói (uv, pip) | **Không tính, báo trước.** Đây là metadata của kênh tải người dùng đã đồng ý. Installer nói rõ trước khi cài. |
| D21 | Kênh cài Homebrew, npm | **Tắt cho đúng lệnh Foundation chạy** (biến môi trường, cờ dòng lệnh). Không sửa cấu hình chung của người dùng. |
| D21 | Chuẩn "không có kênh gửi" | **Source và quan sát:** rà source ở tag ghim, và một lượt chạy cô lập có mạng không thấy kết nối ra ngoài. Đổi phiên bản thì làm lại. |
| D21 | Tool chỉ tắt được qua biến môi trường | **Quản lý được** nếu binary thật nằm ngoài PATH, chỉ launcher nằm trong thư mục người dùng thêm vào PATH. Doctor kiểm bố cục và ghi "tắt qua launcher". |
| Doctor | Tool đầu tiên | `rg`, `fd`, `jq`, `uv`, `ast-grep`, `gitleaks` và `agent-browser` (chỉ báo trạng thái bản người dùng tự cài, D26). |
| Doctor | Nguồn phiên bản | **Đọc metadata của package manager** mà không chạy lệnh. Chỉ gọi lệnh phiên bản với tool trong danh sách đã kiểm là không dùng mạng, không ghi file. |
| Doctor | Pin | Người duy trì rà toàn bộ pin mỗi lần release Foundation, và cập nhật ngay khi có advisory. Catalog có trường advisory; doctor cảnh báo bản đang ghim. |
| Cấu trúc | Nơi đặt | Python 3, chỉ thư viện chuẩn, ở `scripts/tools/`. |
| Cấu trúc | Catalog | JSON, có phép kiểm định dạng trong `make verify`. |
| Cấu trúc | Capability | Ánh xạ skill → capability → tool nằm trong catalog. Không sửa `SKILL.md` hay skill-standard. |
| Cấu trúc | Nền tảng cài managed | Linux x86-64, Linux arm64 và macOS arm64, ngay từ P1. |
| Cấu trúc | Nơi cài | Thư mục XDG của user (mục 5). |
| Cấu trúc | Đo skill đã cài | `adapter.sh check`: kiểm trùng tên giữa các scope và ước tính token metadata. Chỉ cảnh báo khi agent có ngân sách công bố, kèm nguồn. |
| Installer | Toolset | **Đồng ý một lần cho cả toolset**, sau khi hiện danh sách tool và những gì mỗi tool và kênh cài gửi đi. |
| P2 | T2, nén context, probe routing | Hoãn tới P2; mặc định theo research (mục 10). |

## 2. Ranh giới

- Tool manager là một entry point, `scripts/tools/tools.py`. Lệnh con: `doctor` và `check-catalog` (P0); `plan`, `install`, `update`, `remove` (P1); `integrate` (P2). Phiên bản Python tối thiểu 3.9, vì đó là Python của Command Line Tools trên macOS.
- `adapters/adapter.sh` không cài, cập nhật hay gỡ tool (D22). Chỉ `adapter.sh check` có thêm hai phép đo chỉ đọc ở mục 8.
- Hai bên dùng chung dữ liệu (manifest), không gọi lẫn nhau.
- **B7:** đề xuất không sửa skill-standard. B7 chỉ áp cho script của skill (D20); ngoại lệ mạng của tool manager ghi ở D20 và ở đây (người duy trì duyệt cùng `design.md`, 2026-12-15).

## 3. Catalog

Một file JSON trong `scripts/tools/`. `tools.py check-catalog` kiểm định dạng và chạy trong `make verify`. Các khóa chính:

**Schema 2 (người duy trì duyệt, 2026-12-18; không đổi tiêu chuẩn D28).** `privacy.evidence.source` và `privacy.evidence.version` ghi nguồn và phiên bản đã rà. `privacy.evidence.observation` là object theo khóa nền tảng trong `platforms`, để `{}` nếu chưa đo. Mỗi mục ghi `version`, `artifact_sha256` và `reports` (danh sách không rỗng, dẫn tới bằng chứng có ngày và môi trường đo). Phiên bản và hash phải khớp bản ghim của chính tool trên nền tảng đó. Đổi bản hoặc đóng gói lại phải đo lại. `doctor` kiểm cả bằng chứng trước khi áp trạng thái của catalog cho bản cài. Không suy từ danh sách quan sát chung của schema 1.

- `capabilities`: tên capability → mô tả, danh sách tool cung cấp, và cách khác không cần cài (ví dụ "browser MCP của agent"). Có cách khác thì doctor không đề xuất cài.
- `skills`: tên skill → các capability nó cần. Ví dụ `webapp-audit` và `agent-browser` → `browser`.
- `toolsets`: tên toolset (D23) → danh sách tool, kèm ánh xạ gợi ý từ Skill Profile ở `examples/`.
- `tools`: mỗi tool có:
  - `license` và nguồn: loại (`github-release`, `pypi`, `npm`, `homebrew`), repo hoặc tên gói, bằng chứng danh tính (provenance hoặc liên kết ngược từ tài liệu chính thức, theo research R4);
  - `version`, và với mỗi nền tảng: tên asset, `sha256`, `verified` (đúng/sai);
  - `detect`: tên lệnh, nơi đọc phiên bản theo từng package manager;
  - `version_command`: chỉ có khi đã kiểm lệnh đó không dùng mạng, không ghi file;
  - `privacy`: từng kênh (`telemetry`, `crash`, `update`, `background`) với mặc định, cách tắt (`env`, `config`, hoặc không tắt được), bằng chứng (link source ở tag ghim, ngày và môi trường quan sát) và ghi chú về kênh cài (ví dụ User-Agent của uv). Trạng thái gộp: `không có kênh`, `tắt`, `tắt qua launcher`, `bật`, `chưa rõ`;
  - `runtime` (thêm theo review git 2026-12-15, F08): `network` (`none`, `optional`, `required`, `unknown`) cho biết tool có dùng mạng khi chạy không, `writes` là danh sách nơi tool ghi file (`["none"]` nếu không ghi), `evidence` là bằng chứng. Mặc định `unknown`; giá trị thật cần research. `check-catalog` từ chối giá trị đã biết mà không có bằng chứng, và tool có privacy được chấp nhận hoặc nền tảng `verified` mà `runtime` còn `unknown`;
  - `advisories`: mã, phiên bản bị ảnh hưởng, ghi chú.
- `check-catalog` từ chối:
  - SHA-256 sai dạng;
  - nền tảng `verified` mà thiếu quan sát riêng hoặc trạng thái privacy không được chấp nhận; quan sát không có nền tảng tương ứng, sai phiên bản, sai hash hoặc thiếu báo cáo;
  - trạng thái `không có kênh` mà thiếu một trong hai bằng chứng (source, quan sát);
  - trạng thái được chấp nhận hoặc nền tảng `verified` mà `privacy.evidence.version` khác `version` của tool. Nâng phiên bản thì phải làm lại bằng chứng (D28; thêm 2026-12-15, người duy trì duyệt);
  - toolset hay skill trỏ tới tên không tồn tại.

## 4. Doctor (P0, chỉ đọc)

**Nguồn phiên bản, theo thứ tự:**

1. Manifest của Foundation, và SHA-256 của file thật khớp với manifest.
2. Metadata của package manager, chỉ đọc file:
   - danh sách file trong dpkg để biết lệnh thuộc gói nào, rồi `status` để lấy phiên bản;
   - tên thư mục trong `Cellar` của Homebrew;
   - `*.dist-info/METADATA` trong môi trường của `uv tool` hoặc venv;
   - `package.json` của gói npm toàn cục.

   Cơ sở dữ liệu rpm cần chạy lệnh mới đọc được, nên là `chưa rõ`.
3. `version_command`, chỉ khi catalog có khai báo.
4. Còn lại là `chưa rõ`.

Doctor tìm lệnh bằng cách đi qua PATH và giải symlink, không chạy file nào.

**Báo cáo cho mỗi tool:**
- có hay không, phiên bản, nguồn;
- chủ sở hữu: `Foundation`, `người dùng`, hoặc `xung đột` khi manifest ghi Foundation mà SHA-256 khác;
- trạng thái privacy của bản cài này. Bằng chứng trong catalog chỉ áp cho bản Foundation cài, còn nguyên vẹn và đúng phiên bản ghim, và chỉ khi đủ ba điều kiện (thêm theo review git 2026-12-15, F04): catalog đã `verified` nền tảng đang chạy; manifest ghi đúng nền tảng đó và `artifact_sha256` trùng SHA-256 của artifact ghim; launcher nằm trong danh sách file manifest băm. Thiếu điều nào thì `chưa rõ`, kèm lý do. Một file doctor không đọc được chỉ làm tool đó `chưa rõ`, các tool khác vẫn được báo (F05). Mọi bản khác (của người dùng, build của package manager, bản Foundation cũ hơn pin) là `chưa rõ`, kèm trạng thái của bản ghim để so (thêm 2026-12-15, người duy trì duyệt). Bản của người dùng chỉ được báo, không sửa cấu hình (D21);
- advisory nếu phiên bản đang dùng bị ảnh hưởng;
- với `tắt qua launcher`: lệnh trên PATH có đúng là launcher không, và thư mục binary thật có nằm ngoài PATH không.

**Theo skill:** `doctor --skill <tên>` in các capability skill cần, tool nào đã có, và cách khác không cần cài.

Có `--json` cho máy đọc. Doctor không gọi model hay CLI của agent (specs T1).

## 5. Nơi cài và manifest (P1)

Gốc: `$XDG_DATA_HOME/agent-skills-foundation/` (mặc định `~/.local/share/agent-skills-foundation/`).

- `tools/<tool>/<version>/`: binary hoặc venv thật. Không nằm trên PATH.
- `bin/<tool>`: launcher. Dòng thứ hai là dấu nhận biết của Foundation. Launcher đặt các biến tắt kênh gửi rồi `exec` binary thật. Foundation chỉ in đường dẫn `bin/` để người dùng tự thêm vào PATH; không symlink, không sửa PATH (D20).
- `tools-manifest.json`, ghi atomic (file tạm rồi rename). Mỗi tool có:
  - phiên bản, nguồn, nền tảng (khóa `version`, `platform`);
  - SHA-256 của artifact đã tải (`artifact_sha256`) và của launcher (launcher là một khóa trong `files`; `launcher` ghi đường dẫn của nó);
  - danh sách file đã tạo;
  - các toolset đang dùng tool;
  - ngày cài, trạng thái privacy lúc cài.

## 6. Installer, cập nhật, gỡ (P1)

1. **`plan`** cho một tool hoặc một toolset in:
   - phiên bản, nguồn, asset của nền tảng, SHA-256, dung lượng;
   - những gì tool gửi (theo catalog) và những gì kênh cài gửi (User-Agent của uv và pip).

   `plan` từ chối các trường hợp sau:
   - nền tảng chưa `verified`;
   - trạng thái privacy khác `không có kênh`, `tắt`, `tắt qua launcher`;
   - tool đã có sẵn ngoài Foundation (chỉ báo, không cài đè).
2. **Đồng ý:** một lần cho cả toolset, hoặc một lần cho một tool cài riêng. Không có cờ bỏ qua bước đồng ý.
3. **Tải:** chỉ trong lệnh này (ngoại lệ mạng, D20).
   - Release: tải vào thư mục tạm, kiểm SHA-256 **trước** khi giải nén, và chỉ giải nén đường dẫn nằm trong đích.
   - Homebrew, npm: đặt `HOMEBREW_NO_ANALYTICS=1` và `HOMEBREW_NO_AUTO_UPDATE=1` cho lệnh đó; npm dùng `--no-audit --no-update-notifier --ignore-scripts`.
   - Gói Python: venv riêng, hoặc `uv tool` với thư mục của Foundation, không đọc cấu hình người dùng, không build từ source (D20).
4. **Áp cấu hình tắt:** biến môi trường trong launcher, hoặc file cấu hình trong thư mục của Foundation nếu tool cho trỏ tới. File cấu hình của người dùng chỉ được sửa khi họ cho phép riêng.
5. **Kiểm lại:** chạy doctor cho tool đó. Nếu doctor báo `bật` hoặc `chưa rõ`, xóa các file vừa tạo, giữ nguyên manifest và báo thất bại (D21).
6. **Ghi manifest** chỉ sau bước 5.

**Cập nhật:** cài bản mới cạnh bản cũ, kiểm như trên, rồi mới đổi launcher. Thất bại thì bản cũ vẫn dùng được. SHA-256 sau khi tải không khớp thì không kích hoạt bản mới.

**Gỡ:**
- Chỉ xóa file có trong manifest mà SHA-256 vẫn khớp.
- Launcher người dùng đã sửa thì giữ nguyên và báo xung đột.
- Tool còn toolset khác dùng thì không gỡ.
- Tool cài ngoài Foundation thì không cập nhật, không gỡ.
- Manifest hỏng thì dừng, không xóa gì.

## 7. Telemetry (D21) trong thiết kế

- Trạng thái `không có kênh` cần bằng chứng theo mục 1. `tắt qua launcher` cần bố cục ở mục 5.
- Kết nối nền gửi dữ liệu (như phần đồng bộ giờ và AI Mode của Chrome) thuộc kênh `background` và phải tắt được.
- **agent-browser:** Foundation tự tải Chrome for Testing theo URL có phiên bản, ghim SHA-256, rồi trỏ `AGENT_BROWSER_EXECUTABLE_PATH` tới đó. Không dùng `agent-browser install` (installer của nó luôn lấy bản Stable mới nhất và không kiểm hash).
- Theo research, thống kê và báo lỗi của CLI agent-browser vẫn `chưa rõ`. Muốn đổi sang `không có kênh` thì cần thêm một lượt quan sát có mạng. Tới lúc đó, S7 vẫn dùng bản người dùng tự cài (D26).

## 8. `adapter.sh check` (P0)

Thêm hai phép đo chỉ đọc trên skill do adapter quản lý:
- **Trùng tên:** cùng tên skill ở scope project và scope personal của cùng một agent.
- **Token metadata:** tổng ước tính theo cách đo của [research context và routing](../../research/skill-context-and-routing.md). Chỉ cảnh báo khi agent có ngân sách công bố; in số kèm nguồn. Không tự đặt ngưỡng.

Claude Code chưa được đo, nên ghi "chưa đo".

**Điều chỉnh khi làm P0 (người duy trì duyệt, 2026-12-15):** hai phép đo chỉ chạy khi gọi `adapter.sh check --measure`. Không có cờ thì đầu ra giữ nguyên, vì spec của [shared-capability-packs](../shared-capability-packs/specs.md) yêu cầu `check` trả mã 0 và mọi dòng là `OK`, và `migrate-general-pack.test.sh` kiểm điều đó. Dòng mới bắt đầu bằng `WARN` (trùng tên, vượt ngân sách) hoặc `INFO` (số token); chúng không đổi mã thoát. Ngân sách công bố ghi trong `adapters/agents/<agent>.env`; hiện chỉ Antigravity có. Với Codex và Claude Code, dòng `INFO` ghi "no published budget". `--measure` chỉ đọc các entry mà `check` vừa chấp nhận (nằm trong root và đúng như manifest ghi); entry bị `FAIL` không được đo (review git 2026-12-15, F07).

## 9. Test (không dùng mạng)

**Doctor:**
- Chạy với HOME, XDG, PATH và metadata của package manager đều giả, tất cả trong thư mục tạm.
- Executable giả sẽ ghi một file đánh dấu nếu bị chạy; test kiểm file đó không xuất hiện.
- `socket` bị thay bằng hàm báo lỗi.
- Cây thư mục giống hệt trước và sau khi chạy.

**`check-catalog`:** test catalog hợp lệ, và test từng điều kiện từ chối ở mục 3.

**Installer:** nguồn tải được thay bằng thư mục fixture. Các test:
- checksum sai thì không để lại file;
- launcher bị sửa thì giữ nguyên và báo xung đột;
- manifest hỏng thì không xóa gì;
- doctor báo `chưa rõ` sau khi cài thì hoàn tác, manifest không đổi;
- gỡ một trong hai toolset dùng chung tool thì tool vẫn còn;
- tool có sẵn ngoài Foundation thì không bị đụng tới.

**`adapter.sh check`:** fixture có skill trùng tên giữa hai scope, và fixture agent không có ngân sách công bố.

## 10. Giả định cho P2 (hoãn, theo research)

- **T2** chỉ thử trên fixture tổng hợp cho tới khi xác nhận được schema log theo phiên bản agent. Đơn vị đếm là một skill mỗi turn; không lưu dữ liệu sau lượt; không đọc log thật khi người dùng chưa cho phép (D7).
- **Nén context** (RTK, Headroom) giữ ở toolset Experimental. Đo theo loại tác vụ, luôn đối chiếu với chứng cứ gốc, không bật toàn máy.
- **Probe routing** lấy ba mẫu trên mỗi agent được hỗ trợ: scope project, scope personal, và cả hai.

## 11. Việc cần trước P1

Đây là việc research, do người duy trì làm hoặc giao cho một agent:

- Bằng chứng D21 theo chuẩn ở mục 1 cho 8 tool trong catalog (gồm ShellCheck), trên ba nền tảng. Đối chiếu SHA-256 cho Linux arm64 và macOS arm64, không suy từ Linux x86-64.
- Gói Python: cách ghim hash cả dependency bắc cầu (lockfile có hash). Nếu không ghim được, ghi rõ giới hạn trước khi cho phép cài.
- Chữ ký hoặc attestation mà upstream phát hành, để quyết có kiểm thêm ngoài SHA-256 không.

## 12. Còn mở

- Doctor chỉ có thể gợi ý agent đã có năng lực (ví dụ browser MCP), vì không đọc được cấu hình của mọi agent. Sẽ ghi rõ là gợi ý.
- rpm và các package manager khác ngoài danh sách ở mục 4: báo `chưa rõ`.
