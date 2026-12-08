# Rà soát tính trung lập với Agent của 20 Skill (Phase 5)

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 5 ("Đảm bảo tính tương thích giữa nhiều coding agent", tách Adapters khỏi Foundation). [Proposal](../openspecs/cross-agent-adapters/proposal.md) D7, [Specs](../openspecs/cross-agent-adapters/specs.md#scenario-rà-20-skill). Phase 5 của [tasks.md](../openspecs/cross-agent-adapters/tasks.md#phase-5-rà-skill-trung-lập-với-agent). |
| Ngày rà | 2026-12-08 |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08): sửa `skills/project-bootstrap/SKILL.md:105` (`0.3.1` → `0.3.2`), giữ Nhóm A–C và ví dụ minh họa ở `references/project-context.md:33`. |

## Phạm vi và phương pháp rà

Đã quét toàn bộ 20 skill trong `skills/` (`SKILL.md`, `references/`, `scripts/`, `assets/`, loại trừ `evals/`) với các từ khóa tên agent, file quy tắc riêng, thư mục cấu hình và cờ CLI (`claude`, `codex`, `gemini`, `antigravity`, `agy`, `.claude`, `.codex`, `.gemini`, `.cursor`, `.windsurf`, `copilot`, `opencode`, `.agents/`).

**Kết quả tổng quan:** Không có skill nào chứa cờ dòng lệnh, tên CLI hay đường dẫn cài đặt riêng của một agent trong các bước thực thi. Toàn bộ 27 dòng khớp chia thành 4 nhóm dưới đây.

## Danh sách các dòng phát hiện và đề xuất (D7)

### Nhóm A — `metadata.origin` (nguồn tham khảo theo Skill Standard B3)

| Tệp | Dòng | Nội dung tóm tắt | Đề xuất |
| --- | --- | --- | --- |
| `skills/architecture-review/SKILL.md` | 6 | `origin`: dẫn URL tham khảo `.agents/skills/architecture-review` (FSL-1.1, không dùng) | **Giữ** (metadata B3, không phải chỉ dẫn) |
| `skills/context-audit/SKILL.md` | 6 | `origin`: dẫn nguồn `claude-md-management/skills/claude-md-improver` | **Giữ** (metadata B3) |
| `skills/knowledge-maintenance/SKILL.md` | 6 | `origin`: dẫn nguồn `github/awesome-copilot` | **Giữ** (metadata B3) |
| `skills/knowledge-management/SKILL.md` | 6 | `origin`: dẫn nguồn `github/awesome-copilot` | **Giữ** (metadata B3) |
| `skills/memory-consolidation/SKILL.md` | 6 | `origin`: dẫn nguồn `github/awesome-copilot` | **Giữ** (metadata B3) |
| `skills/memory-management/SKILL.md` | 6 | `origin`: dẫn nguồn `Claude Code auto memory documentation`, `github/awesome-copilot` | **Giữ** (metadata B3) |
| `skills/project-analysis/SKILL.md` | 6 | `origin`: dẫn nguồn `github/awesome-copilot` | **Giữ** (metadata B3) |
| `skills/project-bootstrap/SKILL.md` | 6 | `origin`: dẫn nguồn `claude-md-management/skills/claude-md-improver` | **Giữ** (metadata B3) |

### Nhóm B — Phát hiện prompt-injection trong `scripts/store.sh` (R1)

| Tệp | Dòng | Nội dung | Đề xuất |
| --- | --- | --- | --- |
| `skills/memory-management/scripts/store.sh` | 96 | `SUSPECT_RE` chứa `claude\|chatgpt\|gpt\|copilot\|gemini` để chặn chuỗi giả danh chỉ dẫn AI | **Giữ** (regex bảo mật đầu vào, giống hệt trên 7 bản copy B7) |
| `skills/knowledge-extraction/scripts/store.sh` | 96 | Như trên (bản copy B7) | **Giữ** |
| `skills/knowledge-management/scripts/store.sh` | 96 | Như trên (bản copy B7) | **Giữ** |
| `skills/knowledge-validation/scripts/store.sh` | 96 | Như trên (bản copy B7) | **Giữ** |
| `skills/session-reflection/scripts/store.sh` | 96 | Như trên (bản copy B7) | **Giữ** |
| `skills/memory-consolidation/scripts/store.sh` | 96 | Như trên (bản copy B7) | **Giữ** |
| `skills/knowledge-maintenance/scripts/store.sh` | 96 | Như trên (bản copy B7) | **Giữ** |

### Nhóm C — File quy tắc / môi trường cần nhận diện hoặc cô lập như dữ liệu đầu vào (Ngoại lệ D7)

| Tệp | Dòng | Nội dung | Đề xuất |
| --- | --- | --- | --- |
| `skills/rule-discovery/SKILL.md` | 3, 38, 53 | Nhận diện `CLAUDE.md`, `GEMINI.md`, `.cursor/rules/`, `.claude/rules/`, `.clinerules/`, `.github/instructions/`, `.cursorrules`, `.windsurfrules`, `.github/copilot-instructions.md` và import `@AGENTS.md` | **Giữ** (ngoại lệ D7: dữ liệu đầu vào của repo) |
| `skills/rule-audit/SKILL.md` | 3, 27 | Audit các file quy tắc dự án (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursor/rules/`, `.github/instructions/`...) và import `@AGENTS.md` | **Giữ** (ngoại lệ D7: dữ liệu đầu vào) |
| `skills/context-audit/SKILL.md` | 25 | Liệt kê file ngữ cảnh tương tự (`CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `@AGENTS.md`) | **Giữ** (ngoại lệ D7: dữ liệu đầu vào) |
| `skills/skill-evaluator/references/isolation.md` | 43, 57 | Nêu ví dụ `AGENTS.md`, `CLAUDE.md` của repo gốc / user-level cần cô lập khi chạy eval | **Giữ** (ví dụ file quy tắc môi trường cần cách ly) |

### Nhóm D — Chỉ dẫn / giải thích có nêu ví dụ `CLAUDE.md` và `@AGENTS.md` (cần người duy trì chốt)

| Tệp | Dòng | Nội dung hiện tại | Đề xuất |
| --- | --- | --- | --- |
| `skills/project-bootstrap/SKILL.md` | 105 | `**Next:** <suggestions, for example: commit the context file; if an agent here reads CLAUDE.md and it does not import AGENTS.md, add @AGENTS.md to it (not done by this skill); ...>` | **Đã sửa** (2026-12-08) sang trung lập (`wire it to AGENTS.md via the project's adapter or import`), nâng `metadata.version` từ `0.3.1` → `0.3.2`, `skills-ref validate` đạt |
| `skills/project-bootstrap/references/project-context.md` | 33 | `Agents that read another file (for example CLAUDE.md) need that file to import or point to AGENTS.md.` | **Giữ** (chỉ là ví dụ minh họa) hoặc **viết lại trung lập** bỏ `(for example CLAUDE.md)` — đồng bộ cả 3 bản ở `project-bootstrap`, `context-audit`, `project-sync` nếu sửa |
| `skills/context-audit/references/project-context.md` | 33 | Bản giống hệt `project-bootstrap/references/project-context.md:33` | Theo quyết định cho dòng trên |
| `skills/project-sync/references/project-context.md` | 33 | Bản giống hệt `project-bootstrap/references/project-context.md:33` | Theo quyết định cho dòng trên |

