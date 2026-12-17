# Target Repository Structure

| | |
| --- | --- |
| Phục vụ | [VISION](VISION.md) mục 3 (cấu trúc đích) và mục 5 (Expected Deliverables). |
| Trạng thái | Chờ duyệt. Mô tả cấu trúc **thật** tại ngày 2026-12-13; cột cuối ghi chỗ khác VISION mục 3 và lý do. |

| Thư mục | Trách nhiệm | Khác VISION mục 3 ở đâu và vì sao |
| --- | --- | --- |
| `core/standards/` | Bốn standard: skill, rule, knowledge, memory | Đúng như VISION. |
| `core/policies/` | Chính sách an toàn (`safety-policies.md`) | Đúng như VISION. |
| `core/schemas/`, `core/templates/` | — | **Chưa tạo.** VISION mục 3: chỉ tạo khi có nội dung cần quản lý. |
| `skills/` | 22 skill base | Nhiều hơn VISION mục 3 liệt kê (11 tên): VISION mục 4 sau đó mở rộng ra 20 skill, mỗi skill đã có OpenSpec riêng; thêm `project-foundation` (VISION mục 6; gộp skill `repository-lifecycle` đã lên kế hoạch; chưa có dòng ở mục 4); thêm `rule-enforcement` (VISION mục 1 và 5; [OpenSpec](openspecs/prompt-base-lessons/proposal.md); chưa có dòng ở mục 4, chờ duyệt). |
| `packs/general/`, `packs/engineering/` | Hai pack tùy chọn (8 và 13 skill) | VISION ghi `engineering`, `research`, `design`. Thực tế có `general` và `engineering`; `research` và `design` chưa có nội dung thật nên chưa tạo. |
| `extensions/` | Điểm mở rộng, có ví dụ `example/` | Đúng như VISION. Phần cá nhân hóa thật nằm ngoài repository. |
| `examples/` | Bốn ví dụ: `developer-profile`, `research-profile`, `project-context`, `starter-profile` | Thêm `starter-profile` (profile khởi đầu cho hai pack). |
| `adapters/` | Một `adapter.sh` và ba tệp cấu hình agent (`agents/*.env`) | VISION mục 3 vẽ ba thư mục `claude-code/`, `codex/`, `antigravity/`. Một script dùng chung với một tệp cấu hình mỗi agent tránh lặp mã giữa ba agent. |
| `scripts/` | Kiểm tra tĩnh (liên kết tài liệu, layout skill, bản sao dùng chung, pin của pack, catalog, kích thước file), script chạy song song mọi `*.test.sh` cho `make test` (`run-tests.sh`) và script chạy đánh giá | Thêm `scripts/skill-evaluation/` (harness đánh giá) và `scripts/tools/` (tool manager: catalog, doctor chỉ đọc; [design](openspecs/prompt-base-lessons/design.md)). |
| `tests/` | Test của script, adapter, pack, skill | Đúng như VISION. |
| `evals/` | Ca kiểm tra (`cases/`) và báo cáo (`reports/`) | Đúng như VISION. |
| `docs/architecture/`, `docs/guides/`, `docs/research/` | Kiến trúc, hướng dẫn, nghiên cứu | VISION ghi `decisions/`. Quyết định được ghi trong OpenSpec ở `docs/openspecs/` (một bộ cho mỗi việc), không tách thành thư mục ADR riêng. |
| `docs/openspecs/` | Đặc tả từng việc: đề xuất, đặc tả, nhiệm vụ | Không có trong VISION mục 3; là nơi theo dõi tiến độ và quyết định. |
| `README.md`, `AGENTS.md`, `CLAUDE.md`, `LICENSE`, `Makefile` | Điểm vào, quy tắc cho agent, giấy phép, các lệnh kiểm tra | `CLAUDE.md` chỉ import `AGENTS.md`. `Makefile` là cổng `make verify`. |

Nội dung cá nhân hóa không có trong `core/` và `skills/` (xem [core vs extension](architecture/core-vs-extension-boundary.md)).
