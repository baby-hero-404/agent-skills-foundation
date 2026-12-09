# Đánh giá project theo vòng đời phát triển repository

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 6 (Vòng đời phát triển repository) và mục 5 (Core Objective: chuẩn hóa quá trình phát triển và bảo trì). Nguồn tham khảo: [repository-development-lifecycle.md](notes/repository-development-lifecycle.md). |
| Ngày đánh giá | 2026-12-08, trên commit `55e59b0` cộng các thay đổi chưa commit trong phiên này |
| Trạng thái | **Chờ duyệt** |
| Cách đánh giá | Thủ công, bằng cách liệt kê tệp và đọc `git log` (ngày commit đầu tiên của từng phần). Chưa có skill nào làm việc này; đây là ca thử đầu tiên cho skill [`repository-lifecycle`](../openspecs/repository-lifecycle/proposal.md) khi nó được duyệt. |

## Kết luận

Project **chưa đi đúng trình tự** của VISION mục 6. Giai đoạn 1 gần đủ. Giai đoạn 2 và 5 được bổ sung muộn. Giai đoạn 4 và 6 làm xong trước. Giai đoạn 3 (Repository Foundation) gần như chưa làm.

**Thứ tự thực tế (theo ngày commit đầu tiên):**

| Ngày | Việc | Giai đoạn |
| --- | --- | --- |
| 2026-12-03 | `docs/VISION.md`, `AGENTS.md`, audit `prompt_base`, `skill-standard.md`, `skill-creator` | 1, 4 |
| 2026-12-03 đến 2026-12-04 | OpenSpec và skill Skill Engineering, Project Intelligence, Memory & Knowledge | 2 (một phần), 4, 6 |
| 2026-12-08 | `adapters/`, `docs/ROADMAP.md`, `skill-library-review` | 4, 5 (muộn), 7 |
| Chưa có | `README.md`, `LICENSE`, `Makefile`, CI, pre-commit, `.editorconfig`, `CONTRIBUTING.md`, `SECURITY.md`, `CHANGELOG.md` | 3 |

## Theo giai đoạn

| Giai đoạn | Có | Thiếu | Đánh giá |
| --- | --- | --- | --- |
| 1. Discovery & Definition | Vision, scope và non-goals, success criteria (VISION mục 1 và 5); research ở `docs/research/` | Problem Statement và Requirements không có tài liệu riêng; chúng nằm rải trong VISION và các `proposal.md` | Gần đủ |
| 2. Architecture & Design | `design.md` và `proposal.md` trong OpenSpec; [cross-agent-compatibility.md](../architecture/cross-agent-compatibility.md); 4 standard trong `core/standards/` | `docs/adr/`: quyết định ghi dạng bảng D1…Dn trong `proposal.md`, khó tra theo chủ đề. Core vs Extension Boundary và Extension Architecture (G2 trong [ROADMAP](../ROADMAP.md)). `core/policies/`, `core/schemas/`, `core/templates/` | Một phần |
| 3. Repository Foundation | Cấu trúc thư mục theo VISION mục 3 (chỉ phần có nội dung). Test cho script trong từng skill. `skills-ref` ghim phiên bản ở `.tools/` (B6) | `README.md`, `LICENSE`, `Makefile` (target `verify`), CI, pre-commit, `.editorconfig`, `CONTRIBUTING.md`, `SECURITY.md`, `CHANGELOG.md`, Versioning & Release ở cấp repository | **Thiếu nhiều nhất** |
| 4. AI Agent Foundation | `AGENTS.md`, `CLAUDE.md`, 20 skill, 4 standard, adapters, evals | Cơ chế profile; `extensions/` | Có |
| 5. Planning | VISION mục 4 (capability map) từ đầu; [ROADMAP.md](../ROADMAP.md) với G0–G6 | ROADMAP ra đời sau 5 ngày làm việc; chưa có backlog và Definition of Done ở cấp project | Muộn |
| 6. Implementation & Delivery | Chu trình spec → plan → implement → eval chạy thật, theo OpenSpec và `tasks.md` | Chưa skill nào có báo cáo PASS cho phiên bản hiện tại; không có merge và release ở cấp repository | Một phần |
| 7. Continuous Improvement | `skill-audit`, [skill-library-review-2026-12-08.md](skill-library-review-2026-12-08.md) | G6 (bảo trì định kỳ) chưa bắt đầu; chưa có Documentation Audit hay Security Audit định kỳ | Mới bắt đầu |

## Mô hình trưởng thành

Project đang ở **cấp 3 (Functional)** nhưng thiếu nền của **cấp 2 (Foundation)**: không có Makefile, CI hay cổng kiểm định tự động. Đây đúng là bẫy VISION mục 6 nêu: nhảy lên cấp 3 khi cấp 2 chưa xong.

## Cổng kiểm định

| Cổng | Kết quả | Lý do |
| --- | --- | --- |
| Definition | Đạt | Vision, scope, success criteria rõ ràng |
| Design | **Chưa đạt** | Không có ADR; boundary mới chỉ có quy tắc 5 của `AGENTS.md` và bảng trong audit |
| Engineering | **Không đạt** | Không có Makefile, CI hay secret scanning. Môi trường tái lập chỉ nhờ `.tools/` và tài liệu. Hệ quả cụ thể: quy tắc R11 trong CLAUDE.md toàn cục ("chạy `make verify`") không chạy được ở project này |
| AI Agent | Đạt | `AGENTS.md`, 4 standard, evals, adapters |
| Delivery | **Không đạt** | Chưa có báo cáo PASS cho phiên bản hiện tại; chưa có quy trình release |

## Anti-patterns đã thấy

Chỉ ghi những dấu hiệu kiểm được:

- **Missing Quality Gates:** không có cổng tự động nào chạy khi commit hay merge (không CI, không pre-commit).
- **Documentation Duplication:** các bản sao `git-read.sh`, `store.sh`, `context.sh` giữa các skill được kiểm bằng `sha256sum` thủ công (B7); đây là chủ ý của B7 nhưng chưa có kiểm tra tự động.
- **Missing Feedback Loop:** vòng đánh giá chờ người duy trì chạy từng báo cáo (G1 chưa đóng).

## Đề xuất (chờ duyệt)

Chỉ đề xuất, không làm. Thứ tự theo mức ảnh hưởng tới các cổng:

1. **Engineering Gate:** `Makefile` với target `verify` chạy `skills-ref validate` cho mọi skill, các `*.test.sh`, và kiểm bản sao bằng `sha256sum`. Sau đó mới tới CI.
2. **Design Gate:** quyết định có tách ADR khỏi `proposal.md` không, và làm Core vs Extension Boundary (đã nằm trong G2).
3. **Delivery Gate:** đóng G1 (báo cáo PASS).
4. `README.md` và `LICENSE` (người duy trì chọn giấy phép). `README.md` đã có trong G3; `LICENSE` thì chưa.

Việc 1 (Makefile và CI), `LICENSE` và các tệp còn lại của giai đoạn 3 (`CONTRIBUTING.md`, `SECURITY.md`, `CHANGELOG.md`, `.editorconfig`, pre-commit) chưa có trong [ROADMAP](../ROADMAP.md). Việc thêm vào ROADMAP hay bảng Lộ trình của `AGENTS.md` do người duy trì quyết định.
