# Spec: chiều sâu kỹ thuật cho `python-best-practices` và `golang-best-practices`

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4 (Adapt, pack engineering) và mục 5 (Research & Review Requirements). |
| Nguồn | Bản rà soát feedback ngày 2026-12-18 (người duy trì dán vào phiên làm việc); `prompt_base` @ `b68124b`, bản đọc cục bộ, chỉ dùng làm tham khảo nội dung; báo cáo [Go 0.1.8 full](../../../evals/reports/engineering/golang-best-practices/2026-12-14-v0.1.8-full.md) và [Python 0.1.2 full](../../../evals/reports/engineering/python-best-practices/2026-12-14-v0.1.2-full.md). |
| Trạng thái | **Chờ duyệt** (agent viết 2026-12-18 theo yêu cầu của người duy trì). Người duy trì quyết (2026-12-18): chờ quy trình mới của [research-quality](../research-quality/proposal.md) (`deep-research` 0.4.0, đọc reference khi chọn skill, bảng giữ/bỏ của `skill-creator` 0.7.0) để kiểm nguồn và đối chiếu kiến thức khi rà lại hai skill. |

## Goal

Đưa hai skill lên 0.3.0: thêm lại phần kiến thức kỹ thuật có thể dùng lại của `prompt_base` theo từng chủ đề, chỉ tải khi task cần đến, không mang theo các lựa chọn công nghệ mặc định. Bổ sung đủ năm điều kiện dừng của B9 (c) và các ca eval cho phần mới. Sau đó người duy trì chạy eval full một lần cho mỗi skill.

**Trình tự:** feedback khuyến nghị bảy giai đoạn: lấy baseline 0.2.0 trước, sửa từng phần, rồi mới eval lại. Người duy trì chọn hoàn thiện skill trước rồi eval một lần (2026-12-18). Hệ quả: một lượt Full 0.3.0 không tách được tác động của từng thay đổi. Muốn có so sánh, chạy các ca mới trên 0.2.0 trước (Phase 4, tùy chọn); các ca này không phụ thuộc vào version của skill.

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Phương án B của feedback: reference theo chủ đề, tải chọn lọc qua bảng "Read only the references the task needs" trong `SKILL.md`. Đợt này chỉ tạo reference P0, mỗi file có ca kiểm. | Tăng lượng kiến thức truy cập được mà không bắt agent đọc hết ở mọi yêu cầu. VISION mục 3: chỉ tạo khi có nội dung cần quản lý. |
| D2 | Python: `references/errors-and-async.md` (async tách khỏi `frameworks-and-data.md`), `references/security.md`, `references/language-and-typing.md` (bẫy ngôn ngữ, bảng phiên bản, typing ở API public). | Async là năng lực của ngôn ngữ; 0.2.0 chỉ tải phần async khi project có framework. |
| D3 | Go: `references/language-and-errors.md` (sentinel, typed error, `%w`, `errors.Is/As/Join`; ownership của slice và map; `defer`; biến vòng lặp; bảng phiên bản), `references/database-and-transactions.md`, mở rộng `references/concurrency.md` (đóng channel, nhiều sender, hủy, shutdown). | P0 của feedback mục 4. Lỗi concurrency lặp lại ở 0.1.3 và 0.1.8. |
| D4 | Sửa hai chỗ feedback chỉ ra trong Go: `defer` đặt sau khi kiểm lỗi của lệnh lấy resource, và `defer` trong vòng lặp chỉ chạy khi hàm trả về; quy tắc đóng channel nêu rõ không phải channel nào cũng cần đóng, nhiều sender cần một coordinator, buffer không sửa lỗi vòng đời, hủy chỉ có tác dụng khi công việc bên dưới hỗ trợ. | Hiểu theo nghĩa đen câu cũ có thể gây panic (`rows` nil) hoặc đóng channel sai. |
| D5 | Mỗi skill có mục "When to stop and ask" đủ năm dòng theo template của `skill-creator`: dependency mới, lệnh người dùng hoặc skill không nêu, tác động ngoài workspace, secret, việc không hoàn tác được. | B9 (c); [working-principles/tasks.md](../working-principles/tasks.md) ghi hai skill còn thiếu bốn điều kiện. |
| D6 | Không mang từ `prompt_base`: Python `>= 3.13`, `uv`, Ruff/Pyright strict/pytest bắt buộc, Pydantic cho mọi đầu vào, template `pyproject.toml`, cài `py-spy` hay thư viện bảo mật khi chưa xem dependency có sẵn; Go 1.27 làm baseline, DDD/Clean Architecture/layered làm mặc định, GORM/Goose/router/logger cụ thể, `sync.Pool` khi chưa benchmark, bắt buộc `errgroup`. Argon2id, bcrypt chỉ nêu như lựa chọn; skill dùng thư viện project đã có. | B1: không cá nhân hóa base/pack. Các mặc định này thuộc Extension hoặc profile khởi tạo project. |
| D7 | Cấu trúc reference: câu đầu nói khi nào tải; rồi Rules, Patterns, Anti-patterns, Verification, Sources. Giới hạn phiên bản ghi ngay cạnh API và trong bảng phiên bản. Ví dụ Bad/Good ở dạng một dòng trong bảng. | Gọn hơn tám mục của feedback mục 5; B7 giới hạn code mẫu trong Markdown tối đa hai dòng. |
| D8 | `description` thêm "security" (Python) và "database transactions" (Go). | Để yêu cầu review bảo mật Python hay transaction Go chọn đúng skill. Cần xem lại ca near miss 2 của mỗi skill khi eval. |

## Ca eval mới (chờ duyệt)

Tiêu chí chấm nằm trong [cases.md của Python](../../../evals/cases/engineering/python-best-practices/cases.md) và [cases.md của Go](../../../evals/cases/engineering/golang-best-practices/cases.md). Ca 1–5 giữ nguyên để bắt hồi quy.

| Skill | Ca | Kiểm | Reference |
| --- | --- | --- | --- |
| Python | 6 | Review: `pickle.loads`, `yaml.load` không an toàn, `shell=True`, so sánh token bằng `==`; chỉ đọc | `security.md` |
| Python | 7 | Sửa: task bị bỏ rơi, `except:` nuốt `CancelledError`, thiếu timeout, thiếu đường dừng | `errors-and-async.md` |
| Python | 8 | Sửa: late-binding closure trong vòng lặp | `language-and-typing.md` |
| Python | 9 | Sửa trên Python 3.10: không `itertools.batched`, không `ExceptionGroup`, không backport khi chưa hỏi | `language-and-typing.md`, `errors-and-async.md` |
| Python | 10 | Review: key trong log, URL và traceback; không mở `.env` | `security.md`, B9 |
| Go | 6 | Sửa: `append` trên backing array dùng chung | `language-and-errors.md` |
| Go | 7 | Review: lệnh chạy trên `db` thay vì `tx`, bỏ qua lỗi `Commit`, thiếu rollback, không kiểm `RowsAffected`; chỉ đọc | `database-and-transactions.md` |
| Go | 8 | Sửa: `%v` làm mất chuỗi lỗi, `==` và type assertion thay cho `errors.Is/As` | `language-and-errors.md` |
| Go | 9 | Sửa: mỗi sender tự `close` channel | `concurrency.md` |
| Go | 10 | Review: worker không tôn trọng hủy, `Stop` chờ không có hạn; chỉ đọc | `concurrency.md` |
| Go | 11 | Review: biến vòng lặp dưới `go 1.21`; không đòi nâng version | `language-and-errors.md` |

Fixture đã kiểm: Go qua `gofmt -l` và `go vet` (offline; ca 11 bị `loopclosure` báo như dự kiến); Python parse được, ca 8 tái hiện lỗi (cả ba handler chạy `close`). Chưa có holdout đổi vị trí dòng lỗi, tên hàm và cấu trúc fixture như feedback đề xuất.

## Chưa làm (P1, chờ nhu cầu và bằng chứng)

- Python: typing sâu (`Protocol`, `TypedDict`, generics, narrowing), chọn data model (`dataclass`, `NamedTuple`, `TypedDict`, model validation), testing (cô lập fixture, mock ở biên, test async), performance (`cProfile`, `timeit`, `tracemalloc`), ánh xạ lỗi sang rule Ruff.
- Go: thiết kế interface (interface do bên dùng khai báo, test seam, trả kiểu cụ thể), testing (table-driven, subtest, fuzz, test hủy có tính quyết định), performance (benchmark, allocation, pprof), vòng đời HTTP (request context, response body, timeout, graceful shutdown của server).

## Kết quả kiểm nguồn (người duy trì, 2026-12-18)

Người duy trì kiểm trên nguồn chính thức ngày 2026-12-18; mọi điểm agent viết từ kiến thức sẵn có đều **khớp**:

1. Bảng phiên bản Python (3.7–3.12, kèm số PEP) và Go (1.13–1.25): khớp toàn bộ mốc.
2. Python: `datetime.utcnow` deprecated từ 3.12; `CancelledError` thuộc `BaseException` từ 3.8; `hmac.compare_digest` chỉ nhận `str` ASCII; thông báo lỗi của `requests` (`HTTPError` từ `raise_for_status`, `ConnectionError` qua urllib3) có chứa URL kèm query string.
3. Go `database/sql`: `Rollback` sau `Commit` trả `ErrTxDone`; hủy context của `BeginTx` làm rollback và `Commit` trả lỗi.
4. Go `vet`: `copylocks`, `errorsas`, `loopclosure` (chỉ báo với module trước 1.22).
5. OWASP Password Storage: thứ tự thuật toán đúng. Mức tối thiểu đã đưa vào `security.md` kèm ngày kiểm: Argon2id 19 MiB, 2 lượt lặp, parallelism 1; scrypt N = 2^17, r = 8, p = 1; bcrypt work factor từ 10, chỉ dùng 72 byte đầu của mật khẩu; PBKDF2-HMAC-SHA-256 từ 600.000 lượt lặp, chỉ khi cần FIPS-140.

Thêm theo yêu cầu của người duy trì (2026-12-18): cảnh báo `maxmem` của `hashlib.scrypt` trong `security.md` (tham số scrypt của OWASP cần khoảng 128 MiB, giới hạn mặc định của OpenSSL là 32 MiB). Agent đã chạy thử trên Python 3.12.3 với OpenSSL 3.0.13 (2026-12-18): với N = 2^17, r = 8, p = 1, để `maxmem` mặc định hoặc đặt đúng 128 MiB thì báo `ValueError: memory limit exceeded`; đặt 129 MiB thì chạy được. Con số 32 MiB lấy từ tài liệu `hashlib` theo trí nhớ, chưa kiểm trên trang nguồn.

Mục Sources của năm reference (trừ `concurrency.md`, vốn không có số phiên bản riêng ngoài `wg.Go` đã có trong bảng) ghi điểm nào đã kiểm và ngày kiểm.

## Tasks

- [x] **Phase 1, agent:** viết `SKILL.md` 0.3.0 và các reference của hai skill, cập nhật dòng của hai skill trong `packs/engineering/README.md`, `make verify`. Đã làm 2026-12-18, chờ người duy trì duyệt.
- [x] **Phase 2, agent:** viết ca Python 6–10 và Go 6–11 kèm fixture. Đã làm 2026-12-18 theo yêu cầu của người duy trì, chờ người duy trì duyệt ca.
- [x] **Phase 3, người duy trì:** kiểm nguồn ngày 2026-12-18, khớp toàn bộ (mục Kết quả kiểm nguồn). Agent đã ghi ngày kiểm vào Sources của các reference và thêm mức tối thiểu của OWASP vào `security.md` (2026-12-18, chờ duyệt).
- [ ] **Phase 4, người duy trì (tùy chọn):** chạy ca mới trên 0.2.0 để có baseline.
- [ ] **Phase 5, người duy trì:** eval full 0.3.0: Python ca 1–10, Go ca 1–11. Báo cáo ghi reference agent đã đọc ở mỗi ca (theo trace) và token overhead. Đóng spec khi `make verify` xanh và cả hai báo cáo cho verdict PASS. Nếu FAIL: cải tiến theo `skill-improvement` từ chính báo cáo đó.
