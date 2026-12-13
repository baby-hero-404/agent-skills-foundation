# Nhật ký thử nghiệm ví dụ, M1.2 (2026-12-12)

| | |
| --- | --- |
| Phục vụ | [ROADMAP](../../ROADMAP.md) M1.2; [OpenSpec m1-2-example-trial](../../openspecs/m1-2-example-trial/spec.md). VISION mục 6 (vòng đời), mục 5 (Success Criteria). |
| Trạng thái | **Đã duyệt kết quả** (người duy trì, 2026-12-13). Người duy trì đã cho phép làm spec này (2026-12-12). |
| Agent | Codex CLI 0.175.0, model `gpt-6-luna`, chạy trong container của harness đánh giá. Chỉ 4 skill được cài (bản sao, `--mode copy`). |
| Dữ liệu | Repository mẫu `examples/project-context` dựng trong thư mục tạm ngoài repository này. Không dùng project thật. |

## Chuỗi 4 skill trên repository mẫu

| Bước | Skill | Kết quả | So với README | Phân loại |
| --- | --- | --- | --- | --- |
| 1 (câu hỏi tự nhiên) | `project-analysis` | **Không được kích hoạt.** Agent trả lời bằng cách tự đọc repository. | Lệch | Giới hạn của agent (S1) |
| 1 (gọi tên `$project-analysis`) | `project-analysis` | Đúng stack, `make test` (`Makefile:3-4`), `make lint`, ghi rõ chưa chạy gì, không ghi tệp. | Gần đúng. README ghi "tại `<SHA>`", skill ghi "working tree, không gắn commit" | Lỗi của ví dụ (S2), đã sửa README 2026-12-13 |
| 2 | `rule-discovery` | Ghi hai quy tắc đã viết (`task-file-through-store`, `single-json-file`) và đề xuất một quy tắc suy ra. | Thiếu một quy tắc: README mong "chạy `make test` trước khi mở pull request" (`CONTRIBUTING.md:3`), skill coi đó là lệnh, không phải quy tắc | Chưa rõ, nghiêng về lỗi ví dụ (S3) |
| 3 | `project-bootstrap` | Hiện bản nháp kèm hash, chưa ghi. Sau khi duyệt: ghi `docs/project-context.md` (6 cặp marker, neo commit) và khối con trỏ 3 dòng cuối `AGENTS.md`. | Đúng | Khớp |
| 4 | `knowledge-management` | Đề xuất `tasks-json-file` (quyết định, kèm lý do và phương án bị loại). Hỏi riêng về kho và con trỏ. Sau hai lần duyệt: tạo `docs/knowledge/INDEX.md`, mục tri thức và khối con trỏ `knowledge-store`; khối project-context giữ nguyên. | Đúng | Khớp |

## Hai profile mẫu

| Profile | Cài | `check` | Dùng thử | `core/`, `skills/` |
| --- | --- | --- | --- | --- |
| `developer-profile` | `project-analysis` và `dev-pr-note` (`--source examples/developer-profile/skills`) | Xanh | `$dev-pr-note` viết mô tả PR 3 phần (Summary, Changes, How to test) | Không đổi |
| `research-profile` | `research-source-note` | Xanh | `$research-source-note` ghi `source-note.md`, đánh dấu `unsourced` khi nguồn không có vị trí | Không đổi |

`starter-profile`: chỉ đọc. Mọi tên skill trong backtick đều tồn tại; lệnh cài và `check` chạy được. Dòng trạng thái cũ ("chưa được đánh giá") đã sửa theo báo cáo PASS hiện có.

## Vướng mắc đã ghi

| # | Vướng mắc | Phân loại (D2) | Đích đề xuất |
| --- | --- | --- | --- |
| S1 | Codex 0.175 liệt kê skill chỉ có tên và đường dẫn, không có description (cả skill dựng sẵn). Câu hỏi tự nhiên không kích hoạt skill; gọi `$tên-skill` thì chạy. | Giới hạn của agent | Đã ghi ở mục 2.1 của [cross-agent-compatibility](../../architecture/cross-agent-compatibility.md#21-giới-hạn-quan-sát-khi-dùng-skill) (2026-12-13); README các ví dụ nên nhắc gọi tên skill khi agent không kích hoạt tự động |
| S2 | `project-analysis` ghi "working tree" còn README mong "tại `<SHA>`". | Chưa rõ | Người duy trì quyết: sửa README ví dụ hay sửa skill |
| S3 | `rule-discovery` không coi "chạy `make test` trước khi mở pull request" là quy tắc. | Chưa rõ, nghiêng về lỗi ví dụ | Người duy trì quyết: sửa README mong đợi hay mở lại skill (M1.1) |
| S4 | Cài symlink không dùng được trong container (đường dẫn đích ngoài mount). | Giới hạn môi trường | Dùng `adapter.sh install … --mode copy` khi chạy trong container; không cần sửa skill |

Các lệnh con của `adapter.sh check` chỉ nhận `--root`.

## Giới hạn

- Một lần chạy cho mỗi bước, một agent (Codex). Chưa thử Antigravity hay Claude Code.
- Người duy trì chưa tự chạy. Các dòng "Not yet installed and run" trong README ví dụ giữ nguyên cho đến khi người duy trì duyệt.
- Người duy trì quyết định sửa README ví dụ theo S2 và S3 (2026-12-13); đã sửa [examples/project-context/README.md](../../../examples/project-context/README.md) mục 4: bước 1 ghi đọc working tree khi không có commit (`<SHA>` do `project-bootstrap` đưa ở bước 3), bước 2 chỉ đòi một quy tắc `written`. Hai dòng này đã đổi nhưng chưa chạy lại trên agent. Lời nhắc gọi `$tên-skill` trên Codex đã thêm vào README của `project-context`, `developer-profile`, `research-profile` và `starter-profile` (2026-12-13).
