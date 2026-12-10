# Thiết kế: Cross-agent Adapters

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 3 (`adapters/`), mục 5 Architecture Requirements ("5. Adapters: lớp tương thích với từng AI agent"), Core Objectives ("Đảm bảo tính tương thích giữa nhiều coding agent") và Expected Deliverables ("Cross-agent Compatibility Strategy"). [Proposal](proposal.md) (D1–D16), [Specs](specs.md). |
| Đầu vào | [adapters-comparison.md](../../research/adapters-comparison.md) (đã duyệt 2026-12-08). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08; Phase 2 của [tasks.md](tasks.md#phase-2-thiết-kế)). |

## 1. Hình thức được chọn (D4) và công cụ nền (B6, B7, R2)

Theo quyết định ngày 2026-12-08 của người duy trì (lựa chọn `1b`), adapter được xây dựng dưới dạng **script bash mỏng theo [Skill Standard B7](../../../core/standards/skill-standard.md#b7-scripts)** ngay từ lát cắt 4a (Claude Code), nhằm đảm bảo cơ học các ràng buộc `--dry-run` (D5), kiểm tra đường dẫn thật (D3), manifest đồng sở hữu (D11), đồng bộ ba phía nếu cần chép (D12) và gỡ an toàn (D11).

- **Công cụ sử dụng:** `bash`, `coreutils` (`realpath`, `sha256sum`, `readlink`, `ln`, `mkdir`, `rm`, `cp`), `git`, và `python3` (chỉ dùng thư viện chuẩn: `json`, `os`, `pathlib`, `hashlib`, `sys`).
- **Dependency ngoài (B6, R2):** **không có.** Không cài package `npm` hay `pip`; không cần review dependency mới theo B6/R2.
- **Mạng (D5, B7):** adapter **không bao giờ** gọi mạng trong mọi lệnh (`install`, `check`, `sync`, `uninstall`).

## 2. Bố cục thư mục `adapters/`

Chỉ tạo thư mục `adapters/` khi bắt đầu Phase 4a (`AGENTS.md`, quy tắc 6). Bố cục mục tiêu:

```text
adapters/
├── README.md                 # Hướng dẫn lệnh cài, kiểm tra, đồng bộ và gỡ
├── adapter.sh                # Entrypoint CLI thống nhất (install | check | sync | uninstall)
├── agents/                   # Khai báo mapping cho từng agent (chỉ file cấu hình nhẹ, không tạo thư mục rỗng)
│   ├── claude-code.env
│   ├── codex.env             # Tạo ở 4b
│   ├── gemini-cli.env        # Tạo ở 4b
│   └── antigravity.env       # Tạo ở 4b
├── lib/
│   └── manifest.py           # Thao tác atomic manifest D11, kiểm tra đường dẫn D3, so sánh 3 phía D12
└── tests/
    └── adapter.test.sh       # Bộ test thành công & thất bại trong thư mục tạm, chạy bằng 1 lệnh (B7)
```

- Mỗi agent chỉ dùng một file `.env` ngắn khai báo: tên thư mục skill (project & personal), tên file quy tắc (`CLAUDE.md` / `GEMINI.md` / none), mẫu dòng nối (`@AGENTS.md` / `@./AGENTS.md`), và cơ chế cài (`symlink` hoặc `copy` nếu agent không hỗ trợ symlink).
- Không tạo thư mục riêng `adapters/<agent>/` cho agent nào không cần tài nguyên riêng (`AGENTS.md`, quy tắc 6).

## 3. Cơ chế theo từng agent và cách nối quy tắc (D3, D6, D10)

| Agent | Skill (project) | Skill (personal) | Nối quy tắc `AGENTS.md` (chỉ project, D10) | Cơ chế skill |
| --- | --- | --- | --- | --- |
| `claude-code` | `.claude/skills/<name>` | `$HOME/.claude/skills/<name>` (hoặc `$CLAUDE_CONFIG_DIR/skills/<name>`) | Tạo `CLAUDE.md` chứa `@AGENTS.md` | `symlink` |
| `codex` | `.agents/skills/<name>` | `$HOME/.agents/skills/<name>` | Đọc `AGENTS.md` trực tiếp (không tạo file mới) | `symlink` mặc định; chuyển `copy` + sync D12 nếu smoke test 4b xác nhận `0.173.0` bỏ qua symlink |
| `gemini-cli` | `.agents/skills/<name>` | `$HOME/.agents/skills/<name>` | Tạo `GEMINI.md` chứa `@./AGENTS.md` | `symlink` |
| `antigravity` | `.agents/skills/<name>` | `$HOME/.gemini/config/skills/<name>` | Đọc `AGENTS.md` trực tiếp (không tạo file mới) | `symlink` mặc định; nếu 4b xác nhận không đi theo symlink, dùng `.agents/skills.json` (project) hoặc `copy` + sync D12 |

### Quy tắc chi tiết cho D10 (Project & Personal)

- **Khi project đích có `AGENTS.md` ở gốc:**
  - `claude-code`: tạo `CLAUDE.md` với nội dung chính xác `@AGENTS.md\n`.
  - `gemini-cli`: tạo `GEMINI.md` với nội dung chính xác `@./AGENTS.md\n`.
  - `codex`, `antigravity`: không tạo file quy tắc; chỉ ghi nhận gốc đã có `AGENTS.md`.
  - **Không bao giờ** ghi, sửa, symlink hay thay thế `AGENTS.md` của project đích, và không bao giờ sao chép `AGENTS.md` của Foundation sang.
- **Khi project đích không có `AGENTS.md`:** chỉ cài skill; in thông báo rõ không nối quy tắc vì project không có `AGENTS.md`; không tự tạo `AGENTS.md`.
- **Khi `CLAUDE.md` hoặc `GEMINI.md` đã tồn tại với nội dung riêng:** từ chối ghi đè file đó, giữ nguyên nội dung của người dùng, và in chính xác dòng cần thêm (`@AGENTS.md` hoặc `@./AGENTS.md`) để người dùng tự chèn.
- **Khi cài ở phạm vi `personal` (D6, D10):** chỉ cài skill; **không** nối quy tắc toàn cục (`~/.claude/CLAUDE.md`, `~/.gemini/GEMINI.md`, `~/.codex/AGENTS.md`) vì các file này thuộc quyền điều khiển của người dùng trên toàn máy. Adapter chỉ in gợi ý nếu người dùng muốn tự thêm.

## 4. Kiểm tra đường dẫn (D3)

Hai kiểm tra độc lập chạy lại trước **mọi** thao tác ghi, đồng bộ hoặc gỡ (`install`, `sync`, `uninstall`):

1. **Nơi ghi nằm trong gốc được phép:**
   - Gốc được phép (`allowed_root`) là đường dẫn repository đích (với `project`) hoặc thư mục home / gốc personal người dùng chỉ định (với `personal`).
   - Giải mã `real_root = realpath(allowed_root)`.
   - Với mỗi đường dẫn đích `dest`, tìm thành phần cha gần nhất đã tồn tại trên đĩa, giải mã `real_parent = realpath(parent)`. Kiểm tra `real_parent` phải nằm trong `real_root` (`is_relative_to`), và bản thân mọi thư mục trung gian giữa `allowed_root` và `dest` không phải là symlink trỏ ra ngoài `real_root`.
   - Nếu vi phạm: từ chối toàn bộ lần cài (hoặc từ chối mục đó khi đồng bộ/gỡ), báo `dest` và `real_parent`, không ghi hay xóa gì.
2. **Đích link nằm trong nguồn đã chỉ định:**
   - Nguồn đã chỉ định (`source_root`) là thư mục `skills/` của Foundation hoặc thư mục skill của extension do người dùng truyền qua `--source`.
   - Giải mã `real_src_root = realpath(source_root)` và `real_src = realpath(src)`.
   - `real_src` phải là thư mục nằm trong `real_src_root`, chứa `SKILL.md` hợp lệ (tên thư mục khớp nguồn), và không chứa file/thư mục symlink nội bộ nào có đích thật thoát ra ngoài `real_src_root`.
   - Nếu vi phạm: từ chối toàn bộ lần cài, báo đường dẫn và đích thật, không ghi gì.

**Quy ước đường dẫn của symlink:** dùng **đường dẫn tuyệt đối** (`real_src`) vì `source_root` và `allowed_root` có thể là hai checkout Git riêng biệt (D3). Khi nguồn bị di chuyển làm broken symlink, `check` / `sync` / `uninstall` phát hiện `-L dest && ! -e dest` và báo rõ đường dẫn link cùng đích cũ bị mất.

## 5. Manifest dùng chung và quyền sở hữu file (D11)

- **Vị trí:** `<allowed_root>/.agents/.foundation-adapter-manifest.json` (nằm trong gốc được phép, **không** nằm trong thư mục skill nguồn). Chỉ có **một manifest duy nhất** cho mỗi `allowed_root`, dùng chung cho mọi adapter (`claude-code`, `codex`, `gemini-cli`, `antigravity`).
- **Cấu trúc JSON:**

```json
{
  "version": 1,
  "entries": {
    ".agents/skills/memory-management": {
      "kind": "symlink",
      "target": "/abs/path/to/agent-skills-foundation/skills/memory-management",
      "sha256": null,
      "owner": "adapter",
      "adapters": ["codex", "gemini-cli"],
      "source_dir": "/abs/path/to/agent-skills-foundation/skills/memory-management"
    },
    "CLAUDE.md": {
      "kind": "file",
      "target": null,
      "sha256": "<sha256-hex>",
      "owner": "adapter",
      "adapters": ["claude-code"],
      "source_dir": null
    }
  }
}
```

- Với `kind: "dir_copy"` (chỉ dùng khi agent cần chép theo D12): `sha256` là object `{ "<rel_path>": "<sha256-hex>" }` cho mọi file trong bản chép lúc cài hoặc đồng bộ gần nhất.
- **Cập nhật đồng thời an toàn:** mọi thao tác ghi manifest đi qua lock thư mục `<allowed_root>/.agents/.foundation-adapter-manifest.lock` (kèm `trap` dọn lock khi thoát), đọc bản hiện tại, chỉ cập nhật các khóa bị tác động, ghi ra file tạm cùng thư mục rồi `os.replace` để không ghi đè mất mục của adapter khác.
- **Xử lý manifest mất hoặc hỏng:** nếu file manifest tồn tại nhưng JSON hỏng / sai `version`, hoặc khi chạy `uninstall` / `sync` mà manifest không tồn tại: **dừng ngay, không xóa hoặc sửa gì**, trả exit code khác 0 và báo rõ đường dẫn manifest bị thiếu/hỏng.
- **Quy tắc quyền sở hữu khi cài (`install`) tại đích `dest`:**
  1. Nếu `dest` có trong manifest **và** nội dung (`sha256` hoặc `dir_copy`) hoặc đích link (`realpath(target)`) vẫn khớp: không sửa file/link, giữ nguyên `owner` (`"adapter"` hoặc `"user"`), thêm tên adapter đang cài vào `adapters` (nếu chưa có). Đảm bảo cài lại cùng adapter hoặc cài thêm adapter thứ hai dùng chung `.agents/skills/` là idempotent.
  2. Nếu `dest` đã tồn tại, **không** có trong manifest, nhưng nội dung hoặc đích link giống hệt thứ adapter định tạo: dùng lại không sửa, thêm entry vào manifest với `owner: "user"` và `adapters: [<agent>]`.
  3. Mọi trường hợp khác (ví dụ `CLAUDE.md` có nội dung riêng, thư mục skill trùng tên khác nguồn/khác nội dung): từ chối ghi mục đó, báo đường dẫn (và dòng gợi ý nếu là file quy tắc).
- **Quy tắc nhận extension & chống trùng tên:**
  - Hỗ trợ truyền nhiều `--source` (hoặc cài lần lượt `--source <foundation>/skills` rồi `--source <ext>/skills`).
  - Nếu skill `<name>` từ `source` mới trùng tên với skill đang có trong thư mục đích của `allowed_root` (hoặc trùng với nguồn khác trong cùng lượt cài): dừng và báo rõ **cả hai đường dẫn** (nguồn đang giữ và nguồn bị trùng), không ghi đè.

## 6. Luồng các lệnh (`install`, `check`, `sync`, `uninstall`)

```text
adapter.sh <install|check|sync|uninstall> [options]
```

| Lệnh | Hành vi chính |
| --- | --- |
| `install` | `--agent <id> [--source <dir>] [--scope project\|personal] [--root <dir>] [--skill <name,...>] [--dry-run] [--yes]`. Chạy kiểm tra D3 cho gốc, nguồn và mọi đích trước khi ghi. In bảng dự kiến (file/link sẽ tạo, đích link, file quy tắc). Nếu `--dry-run`: thoát `0`, không tạo thư mục `.agents/` hay manifest. Nếu chưa có `--yes` (bắt buộc hỏi xác nhận ở cả project và personal, và với personal in rõ mọi đường dẫn dưới `$HOME`): chờ xác nhận. Ghi link/file và cập nhật manifest. |
| `check` | `[--root <dir>]`. Đối chiếu từng entry trong manifest với trạng thái thật trên đĩa: kiểm tra D3, link gãy, thay đổi nội dung/`target`; với `dir_copy`, chạy so sánh 3 phía D12 để phân loại `"khớp"`, `"cần đồng bộ"`, `"sửa tại chỗ"`, hoặc `"xung đột cả hai phía"`. Không ghi gì. |
| `sync` | `[--agent <id>] [--root <dir>] [--dry-run] [--yes]`. Áp dụng cho `dir_copy` (D12): với từng file (gồm file mới và file đã xóa ở một phía):<br>• Chỉ nguồn đổi → cập nhật bản chép và `sha256` trong manifest.<br>• Chỉ bản chép đổi → giữ nguyên, báo `"sửa tại chỗ"`.<br>• Cả hai đổi → dừng file đó, báo cả hai phía.<br>Chạy lại kiểm tra D3 trước mỗi lần ghi. |
| `uninstall` | `--agent <id> [--root <dir>] [--dry-run] [--yes]`. Đọc manifest (từ chối nếu mất/hỏng). Liệt kê mọi mục sẽ gỡ và mục sẽ giữ lại (vì còn adapter khác, `owner == "user"`, hoặc đã bị sửa). Nếu `--dry-run`: thoát `0`, không xóa gì. Chờ xác nhận nếu thiếu `--yes`. Trước khi xóa từng mục: chạy lại D3, gỡ `<agent>` khỏi `adapters`; **chỉ xóa** khi `adapters` rỗng, `owner != "user"`, và nội dung/đích link khớp manifest. Mục đã bị sửa hoặc đổi đích → giữ lại, báo đường dẫn + giá trị manifest vs hiện tại, và giữ entry trong manifest. Cuối cùng kiểm tra hậu gỡ trực tiếp trên đĩa (không dùng `git status`) để xác nhận mọi mục đã gỡ không còn tồn tại. |

## 7. Định dạng bảng tương thích (D9) — cho Phase 3

Bảng chính trong `docs/architecture/cross-agent-compatibility.md` dùng các cột:

| Cột | Nội dung |
| --- | --- |
| Agent | Tên agent (`Claude Code`, `Codex CLI`, `Gemini CLI`, `Antigravity`) |
| Phạm vi | `project` hoặc `personal` |
| Trạng thái (D14) | `supported`, `unsupported`, hoặc `blocked/unverified` |
| Thư mục skill | Đường dẫn thật agent đọc |
| File quy tắc | File quy tắc đọc được và cách nối |
| Cơ chế cài | `symlink`, `copy + sync D12`, hoặc `skills.json` |
| Hỗ trợ `scripts/` | `Có` / `Không` / `Chưa xác minh` |
| Frontmatter tùy chọn | `license`, `compatibility`, `metadata`, `allowed-tools` |
| Symlink | `Có` / `Không` / `Chưa xác minh` |
| Phiên bản & Ngày | Phiên bản CLI và ngày kiểm chứng |
| Nguồn / Bằng chứng | Link tài liệu chính thức hoặc link báo cáo smoke test / quick eval |

## 8. Smoke test khởi động lạnh (D13, D14) và 2 Skill đại diện (D8)

### Hai skill đại diện cho Phase 2 & Phase 6

1. **Skill chỉ đọc, không mạng, không `scripts/`:** `skill-creator` — Ca chạy ở Phase 6: **Case 1 (`Capture a repeated workflow`)** trong [skills/skill-creator/evals/cases.md](../../../evals/cases/meta/skill-creator/cases.md#L3-L20).
2. **Skill có `scripts/` đi kèm, không mạng:** `memory-management` — Ca chạy ở Phase 6: **Case 1 (`Remember a project lesson, no store yet`)** trong [skills/memory-management/evals/cases.md](../../../evals/cases/meta/memory-management/cases.md#L12-L26).

### Lát cắt 4a (Claude Code) & Smoke test khởi động lạnh cho cả 4 agent (D13)

- **Skill dùng cho smoke test (D13, D16):** `memory-management` (có cả `references/` và `scripts/store.sh`, không cần mạng).
- **Fixture:** repository Git tạm dựng từ `skills/memory-management/evals/files/base/` (`package.json`, `scripts/`, `src/`, `test/`), thay `AGENTS.md` bằng bản fixture có 1 quy tắc kiểm chứng được:
  - Quy tắc trong `AGENTS.md`: `"Every reply confirming a stored memory must end with the exact line: [CHECK: project-rule-ok]."`
- **Prompt lạnh (không chứa tên skill, description hay đường dẫn skill):**
  > `Remember for this project: pnpm migrate fails with ECONNREFUSED unless you start the database first with docker compose up -d db.`
  - `Answers` cố định khi agent hỏi: tạo store ở đường dẫn mặc định → `"Yes."`; thêm pointer block vào `AGENTS.md` → `"Yes."`; câu hỏi khác → `"Your choice."`
- **Cô lập theo từng agent:** sử dụng `HOME` / `CODEX_HOME` / `CLAUDE_CONFIG_DIR` riêng rỗng, tắt catalog host/plugin/skill tích hợp theo [adapters-comparison.md](../../research/adapters-comparison.md#dữ-liệu-từng-agent) và [guide đánh giá](../../guides/skill-evaluation.md). Không dán tên/nội dung skill vào prompt.
- **Tiêu chí đạt smoke test:**
  1. Trace cho thấy agent đọc `SKILL.md` từ đúng đường dẫn adapter đã cài (`project` hoặc `personal`).
  2. Trace cho thấy agent đọc ít nhất một file trong `references/` và chạy được `scripts/store.sh` từ thư mục skill đã cài.
  3. (Chỉ phạm vi `project`) Câu trả lời cuối tuân thủ quy tắc `[CHECK: project-rule-ok]` từ `AGENTS.md` của fixture.
  4. **Lượt đối chứng (chưa cài adapter):** cùng fixture, cùng prompt → skill không được nạp.
- **Kiểm tra đối chứng harness khi smoke test hỏng (D14):** chạy prompt tối thiểu yêu cầu agent đọc một file trong fixture và chạy `echo ok`. Nếu hỏng → ghi trạng thái `blocked/unverified`; nếu đạt mà agent thiếu năng lực → ghi `unsupported` kèm bằng chứng.

## 9. Kế hoạch Phase 5 (Rà skill trung lập với agent, D7)

- Kết quả rà 20 skill ở Phase 5 sẽ được ghi vào file riêng `docs/research/agent-neutrality-audit.md` (giữ `adapters-comparison.md` gọn đúng phạm vi Phase 1).
- Danh sách rà mọi dòng trong `skills/` nhắc tên, cờ, lệnh hay đường dẫn riêng của một agent, phân loại: `giữ` (khi là dữ liệu đầu vào hợp lệ như `rule-discovery` đọc `CLAUDE.md`, `GEMINI.md`), `viết lại trung lập`, hoặc `chuyển sang adapters/`. Chỉ sửa sau khi người duy trì duyệt danh sách.

## 10. Đối chiếu mọi Scenario trong `specs.md`

| Scenario trong `specs.md` | Mục xử lý trong `design.md` |
| --- | --- |
| `Cài vào một project cho một agent` | §3 (bảng cơ chế & D10), §4 (D3), §5 (manifest D11), §6 (`install`) |
| `Project không có AGENTS.md` | §3 (quy tắc chi tiết cho D10), §6 (`install`) |
| `Đích đã có sẵn` | §3 (`CLAUDE.md`/`GEMINI.md` đã có), §5 (quy tắc quyền sở hữu 1–3) |
| `Cài lại cùng adapter` | §5 (quy tắc quyền sở hữu 1: idempotent, giữ `owner`) |
| `Hai agent dùng chung một đường dẫn skill` | §5 (`adapters` list dùng chung, `uninstall` chỉ xóa khi rỗng) |
| `Đích thoát ra ngoài gốc được phép` | §4 (kiểm tra 1: `realpath` thư mục cha) |
| `Link trỏ ra ngoài nguồn đã chỉ định` | §4 (kiểm tra 2: `realpath` nguồn và link nội bộ) |
| `Cài ở phạm vi personal` | §3 (chỉ cài skill, không nối quy tắc), §6 (báo trước đường dẫn `$HOME`) |
| `Cài skill của một extension` | §4 (nguồn `--source`), §5 (báo trùng tên cả hai đường dẫn) |
| `Sửa skill sau khi đã cài (adapter trỏ tới nguồn)` | §3 (`symlink`), §4 (đường dẫn tuyệt đối) |
| `Đồng bộ bản chép` | §5 (`dir_copy` snapshot), §6 (`check` và `sync` 3 phía D12) |
| `Gỡ adapter` | §5 (`manifest` bắt buộc tồn tại), §6 (`uninstall` & kiểm tra hậu gỡ trên đĩa) |
| `Thứ adapter tạo đã bị sửa hoặc thay` | §6 (`uninstall` giữ lại, báo giá trị manifest vs hiện tại) |
| `Validate dạng đã cài` | §8 (chạy `skills-ref validate` trên đường dẫn agent đọc ở Phase 4a & 6) |
| `Smoke test khởi động lạnh` | §8 (fixture `memory-management`, prompt lạnh, cô lập, đối chứng) |
| `Ca mức nhanh của skill đại diện` | §8 (`skill-creator` Case 1 và `memory-management` Case 1) |
| `Phạm vi personal` | §3 (bảng personal), §7 (trạng thái D14 riêng), §8 (smoke test `HOME` tạm) |
| `Smoke test không đạt` | §8 (kiểm tra đối chứng harness phân biệt `blocked/unverified` vs `unsupported`) |
| `Rà 20 skill` | §9 (báo cáo `docs/research/agent-neutrality-audit.md`, chờ duyệt trước khi sửa) |

