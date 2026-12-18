# Tool Manager: bằng chứng nào đủ để xét cài tool trước P1?

**Chờ duyệt · 2026-12-18 · Deep dive · 121 trang và tệp, 15 nguồn gốc độc lập · Độ tin cậy: trung bình.** Đã kiểm byte của cả ba nền tảng, nhưng chỉ quan sát hành vi trên Linux x86-64. [VISION](../VISION.md) mục 2 và 5: dùng chung công cụ, giữ quyền kiểm soát của người dùng. [Tiêu chuẩn D21/D28](../openspecs/prompt-base-lessons/design.md#1-kết-quả-buổi-grill-người-duy-trì-chọn-2026-12-15) · [Dữ liệu đối chiếu](tool-manager-d28.json).

## Kết luận để quyết định

**Chưa đủ bằng chứng để mở cài đặt trên cả ba nền tảng.** Trên Linux x86-64, có thể xét tiếp sáu CLI dùng cục bộ: `rg`, `fd`, `jq`, `ast-grep`, `gitleaks`, `shellcheck`. Với `uv`, cần phân biệt thao tác cục bộ và yêu cầu tới kho gói mà người dùng đồng ý. Giữ `agent-browser` ngoài diện cài theo D26: ngay cả khi tắt kiểm tra phiên bản của CLI, Chrome vẫn phát truy vấn DNS không cần cho trang thử. Không đổi `verified`, không coi hash khớp là kiểm chứng hành vi hay danh tính người phát hành.

**Cần người duy trì quyết định:** có yêu cầu xác thực đầy đủ attestation khi upstream cung cấp không? Đề xuất có. Nếu chưa có bằng chứng hoặc không kiểm được, hiện rõ lý do, không tự hạ xuống chỉ kiểm SHA-256. Đây là đề xuất chính sách, không phải thay đổi D28.

## 1. Bốn kênh gửi dữ liệu

[Thiết kế](../openspecs/prompt-base-lessons/design.md) yêu cầu rà source đúng tag **và** chạy cô lập có mạng. Phạm vi là mọi yêu cầu tự phát không cần cho lệnh, không chỉ telemetry. User-Agent khi tải gói đã được đồng ý phải báo trước. Probe mạng không mang dữ liệu ghi riêng.

Bảng áp dụng cho **Linux x86-64**, đúng artifact trong [dữ liệu](tool-manager-d28.json) ở `tools` và `linux_x86_64.cli`. **Không thấy** nghĩa là không tìm thấy đường gửi tự phát khi rà source và không thấy trong lần chạy tương ứng. Không phải bảo đảm mọi tính năng đều ngoại tuyến. Không gây crash thật trong đợt này; cột báo lỗi đánh giá đường gửi trong source và lỗi CLI bình thường, không chứng nhận xử lý crash.

| Tool và điểm kiểm source | Thống kê sử dụng | Báo lỗi | Kiểm cập nhật | Kết nối nền và giới hạn |
|---|---|---|---|---|
| [`rg` 16.0.0](https://github.com/BurntSushi/ripgrep/blob/669cb4c755db20b26c3af3d923c042ae224c7496/crates/core/search.rs#L305) | Không thấy | Không thấy | Không thấy | Không thấy khi tìm chuỗi. Preprocessor, giải nén và cấu hình có thể gọi lệnh khác. |
| [`fd` 10.5.2](https://github.com/sharkdp/fd/blob/b2a287b3993768e0ec52f0852916917f23fb2a38/src/exec/mod.rs#L165) | Không thấy | Không thấy | Không thấy | Không thấy khi tìm tên tệp. Không áp kết quả cho lệnh con qua `--exec`. |
| [`jq` 1.8.2](https://github.com/jqlang/jq/blob/34f7186b86743a083a589741b6cea95293524108/src/linker.c#L355-L357) | Không thấy | Không thấy | Không thấy | Không thấy khi đọc JSON. Đọc module bằng `jv_load_file` không phải kiểm cập nhật. |
| [`ast-grep` 0.51.3](https://github.com/ast-grep/ast-grep/blob/22d84c44939dd93a128d2b29fd860563d86d4d92/crates/cli/src/lib.rs#L138-L151) | Không thấy | Không thấy | Không thấy | Không thấy khi tìm mẫu Python với grammar đi kèm. Không xét thư viện tùy chỉnh hay editor ngoài. |
| [`gitleaks` 8.30.1](https://github.com/gitleaks/gitleaks/blob/83d9cd684c87d95d656c1458ef04895a7f1cbd8e/cmd/diagnostics.go#L142) | Không thấy | Không thấy; các mẫu Sentry dùng để phát hiện secret | So phiên bản config cục bộ | Không thấy khi quét thư mục giả. `--diagnostics http` mở `localhost:6060` theo yêu cầu; không bật. Không chạy Git. |
| [`shellcheck` 0.12.0](https://github.com/koalaman/shellcheck/blob/5e068a5700cfc7e21db525029ec393626d36fbd4/src/ShellCheck/Analyzer.hs#L44) | Không thấy; `Analytics.checker` phân tích shell | Không thấy | Không thấy | Không thấy khi kiểm script giả; không nạp tùy chọn cá nhân. |
| [`uv` 0.13.13](https://github.com/astral-sh/uv/blob/f213d1e48907decaf429002021f5f8a0c282c074/crates/uv-client/src/base_client.rs#L573-L579) | Có metadata trong User-Agent của yêu cầu được chỉ định | Không thấy | Có [lệnh tự cập nhật riêng](https://github.com/astral-sh/uv/blob/f213d1e48907decaf429002021f5f8a0c282c074/crates/uv/src/commands/self_update.rs#L60-L99) | Không thấy khi liệt kê package. [Tải Python tự động](https://github.com/astral-sh/uv/blob/f213d1e48907decaf429002021f5f8a0c282c074/crates/uv-cli/src/lib.rs#L168-L173) là khả năng khác. Không suy cho mọi lệnh online. |
| [`agent-browser` 0.45.0](https://github.com/vercel-labs/agent-browser/blob/f0a98351ec920bd826b22c98dacf8414f04b9832/cli/src/native/actions.rs#L3745) + Chrome for Testing 159.0.8154.59 | Chưa rõ; DNS không cho biết nội dung gửi | Chưa kết luận về upload; thấy tiến trình Crashpad | CLI hỏi feed khi không đặt biến tắt | Vẫn thấy DNS và đích ngoài của Chrome khi tắt feed, xem mục 3. |

Rà entry point, cấu hình, lời gọi HTTP/socket, crash reporter, tự cập nhật, process con, dependency khai báo và workflow phát hành. `tools.<tên>.source` lưu vị trí trên commit lấy từ archive của tag. Không kiểm toàn bộ mã dependency, không rebuild binary từ source. Các giới hạn về tính năng **chưa chạy** ở bảng trên chỉ dựa vào source upstream, *unverified*.

## 2. Phép đo và đối chứng

- **Môi trường:** Docker 29.10.2, Debian 12, kernel 6.8.0-138-generic x86-64. Mỗi nhóm chạy trong container mới, UID 1000, bỏ capability, chặn tăng quyền, hệ thống tệp gốc chỉ đọc, vùng tạm riêng, mạng bridge. Không mount repo, home hay socket Docker. Chỉ dùng artifact đã khớp hash; không dùng trang, config hoặc credential của người dùng. Image ID, hash executable, dữ liệu giả, đối số và kết quả nằm trong [phụ lục](tool-manager-d28.json).
- **Đo:** [strace](https://man7.org/linux/man-pages/man1/strace.1.html) 6.8 theo cả process con từ `execve` đến khi kết thúc, nhóm syscall mạng và các lời gọi `io_uring`. Đối chứng âm `true` không có socket; đối chứng dương lấy header từ `example.com` trả `200`, thấy DNS và kết nối cổng 443 (`controls.network`), *unverified*. Không dùng mạng bị chặn làm bằng chứng âm. Không đo toàn bộ lưu lượng host, không giám sát dịch vụ chạy lâu.
- **Kết quả:** 8 lần xem phiên bản đúng, 8 lần cố ý truyền tùy chọn sai bị từ chối và 7 tác vụ cục bộ thành công; tất cả 23 lượt không có `connect` IP. `uv` có `socketpair(AF_UNIX, …)` nội bộ. Mỗi tổ hợp chạy một lần. Không suy từ đây rằng lệnh xem phiên bản không ghi file: bộ lọc không đo ghi file. Tác vụ trình duyệt được tính riêng (`cli`, `browser.sessions`), *unverified*.
- **`uv` có đối chứng dương tại chỗ:** yêu cầu giải dependency giả qua index trống ở loopback trả lỗi không giải được như dự kiến. Server ghi được `uv/0.13.13`, subcommand, CPython, distro, libc, kernel và CPU (`controls.uv_index`), khớp [LineHaul](https://github.com/astral-sh/uv/blob/f213d1e48907decaf429002021f5f8a0c282c074/crates/uv-client/src/linehaul.rs#L48-L80): “enrich PyPI statistics”. Không có bằng chứng về luồng báo cáo riêng từ phép đo này.

## 3. Phản chứng: tắt feed không tắt mọi kết nối của Chrome

Dùng đúng archive Chrome trong [nghiên cứu D26](agent-browser-telemetry.md) và cờ giảm kết nối của [launcher thử nghiệm](../../scripts/skill-evaluation/image-tools.py). Mở trang chỉ có nút `D28`, kiểm snapshot, chờ 5 giây, đóng. Mỗi phiên có profile mới. Cả bốn phiên đều thấy nút và đóng thành công. `execve` xác nhận Chrome nhận nhóm cờ giảm kết nối. CLI tự thêm `--no-sandbox` trong container; không đề xuất dùng cấu hình đó cho web thật.

| Phiên trong `browser.sessions` | Đích feed `chromereleases.googleblog.com` trong trace | Quan sát khác |
|---|---|---|
| `default-feed`, trang `data:` | Có, CLI cảnh báo phiên bản | Có DNS ngoài feed |
| `no-feed`, cùng trang, `AGENT_BROWSER_NO_VERSION_CHECK=1` | Không thấy | Vẫn thấy DNS ngoài feed |
| `netlog-data`, tắt feed, ghi NetLog | Không thấy | 28 event `DNS_TRANSACTION_QUERY`, 5 hostname ngoài trong `URL_REQUEST_START_JOB` |
| `netlog-loopback`, tắt feed, HTTP loopback, ghi NetLog | Không thấy | 28 event cùng loại, cùng 5 hostname ngoài và thêm `127.0.0.1` |

[Phiên đo](tool-manager-d28.json), *unverified*: hai lượt NetLog đều có `dns.google`, `ogads-pa.clients6.google.com`, `play.google.com`, `www.google.com`, `www.gstatic.com`. Có `sendto` truy vấn DNS trả số byte dương, không chỉ probe IPv6 lỗi. [NetLog](https://www.chromium.org/developers/design-documents/network-stack/netlog/) ghi event của network stack: **28 event không phải 28 HTTP request thành công**. Không đọc nội dung TLS, không quy các đích đó thành upload crash hay telemetry. Feed riêng của CLI khớp [URL trong source](https://github.com/vercel-labs/agent-browser/blob/f0a98351ec920bd826b22c98dacf8414f04b9832/cli/src/browser_security.rs#L8).

[D26 ngày 2026-12-15](agent-browser-telemetry.md) từng ghi “0 event DNS” với cấu hình giảm kết nối. Khác image, fixture và trình tự điều hướng; không đủ để quy nguyên nhân cho một thay đổi cụ thể. Kết quả mới bác bỏ việc dùng kết quả âm trước đó làm bảo đảm chung. Giữ quyết định chỉ nhận diện bản người dùng tự cài.

## 4. Artifact, chữ ký và ARM64

**Tính toàn vẹn:** 24/24 tệp tải khớp digest của đúng asset trên GitHub Releases hoặc PyPI, gồm 22 pin hiện có và 2 wheel đề xuất. Kiểm cả header ELF/Mach-O đúng CPU. Cả 16 artifact ARM64 chỉ được kiểm tĩnh. Phiên bản, tên, thời điểm công bố, URL, SHA-256 và kết quả từng truy vấn nằm ở `tools.<tên>.artifacts.<nền tảng>` trong [dữ liệu](tool-manager-d28.json). Với ShellCheck, lần này đọc được digest ngay trên danh sách asset, bổ sung phần còn thiếu trong [catalog](../../scripts/tools/catalog.json).

**Danh tính:** checksum, workflow và metadata cùng bên phát hành không phải các nguồn độc lập. Kiểm chữ ký DSSE bằng khóa nằm trong chứng thư đi kèm chỉ kiểm tính nhất quán. Chưa xác thực chuỗi Fulcio, thời điểm ký và bằng chứng transparency log bằng trust root độc lập. Không có sẵn `gh` hay `cosign`; không cài thêm. [GitHub REST](https://docs.github.com/en/rest/repos/attestations?apiVersion=2026-03-10) yêu cầu “signature and timestamps must be cryptographically verified”; [kiểm ngoại tuyến](https://docs.github.com/en/actions/how-tos/secure-your-work/use-artifact-attestations/verify-attestations-offline) cần cả trusted roots.

| Upstream | Bằng chứng thu được ngày 2026-12-18 | Giới hạn |
|---|---|---|
| `rg`, `fd`, `jq`, `uv` | 12/12 artifact có statement SLSA khớp tên, SHA-256 và `resolvedDependencies.gitCommit`. Chữ ký khớp khóa đi kèm. `jq` còn có `jq-attestation.json` khớp cả ba đích. | SAN của `uv` là `release.yml@refs/heads/main`, không phải ref tag; commit trùng tag. Không dùng statement release của GitHub thay cho provenance build. Chưa xác minh danh tính độc lập. |
| `gitleaks`, `agent-browser`, `shellcheck` | Các trang [Gitleaks](https://github.com/gitleaks/gitleaks/attestations), [agent-browser](https://github.com/vercel-labs/agent-browser/attestations), [ShellCheck](https://github.com/koalaman/shellcheck/attestations) ghi “No attestations”. Tra theo digest: 7 HTTP 404, 2 HTTP 403 cho ShellCheck ARM64. | `x-ratelimit-remaining: 0` là [hết hạn mức](https://docs.github.com/en/rest/using-the-rest-api/troubleshooting-the-rest-api), không phải xác nhận không tồn tại. Chưa tìm thấy chữ ký riêng trong các asset đã xem. |
| `ast-grep-cli` trên PyPI | Ba truy vấn [Integrity API](https://docs.pypi.org/api/integrity/) trả 404: “file has no provenance”. [Tài liệu upstream](https://ast-grep.github.io/guide/quick-start.html) gọi đúng gói `ast-grep-cli`. | Liên kết ngược xác nhận tên gói, không thay cho [attestation](https://docs.pypi.org/attestations/). |

Nguồn từng statement và kết quả đối chiếu: `github` hoặc `pypi_provenance` trong [phụ lục](tool-manager-d28.json). Việc upstream phát hành chứng thực chỉ có một nguồn gốc mỗi dự án, *unverified*. Các tệp checksum riêng của `rg`, `jq`, `uv`, `gitleaks` cũng khớp cả ba đích. Không dùng chúng thay chữ ký.

## 5. Khóa dependency Python

`ast-grep-cli` 0.51.3 là gói PyPI duy nhất trong phạm vi. Ba wheel ngày 2026-11-16 không khai báo `Requires-Dist` trong `METADATA`, khớp [PyPI](https://pypi.org/pypi/ast-grep-cli/0.51.3/json). Không có dependency Python bắc cầu phải giải cho bản này; không có nghĩa binary không chứa thư viện. Hai ứng viên còn thiếu trong catalog là `manylinux_2_28_aarch64` và wheel macOS universal2 có slice arm64. Không tự thêm pin, không dùng hash của wheel x64 cho ARM.

**Đề xuất cho P1:** tạo lock riêng theo Python, ABI, OS, CPU, libc, marker và extras. Khóa toàn bộ đồ thị bằng phiên bản chính xác và SHA-256 của wheel được phép. Cấm sdist, editable, VCS và URL trực tiếp; dùng thư mục chỉ gồm wheel đã kiểm, môi trường mới, không index, không cache, không tự tải Python, không bỏ giải dependency. Thiếu wheel tương thích, thiếu hash hoặc hash sai thì dừng. [pip](https://pip.pypa.io/en/stable/topics/secure-installs/) yêu cầu “Hashes are required for *all* dependencies”; [wheelhouse](https://pip.pypa.io/en/stable/topics/repeatable-installs/) phụ thuộc nền tảng, [uv](https://docs.astral.sh/uv/pip/compatibility/) nêu ngoại lệ editable của `--only-binary`.

**Đã thử trong container** với `uv` 0.13.13, CPython 3.11.2 và môi trường tạm riêng, không cài trên host. Wheel thật đúng hash cài được, hash sai báo `Hash mismatch`. Cặp wheel giả chỉ có metadata: thiếu dòng dependency con báo `no trusted hash`, có dòng nhưng thiếu hash cũng bị từ chối, đủ hai hash thì cài đủ hai gói. Ba ca từ chối không để lại gói trong môi trường. Không thấy IP ở cả năm ca (`wheel_locks.cases`), *unverified*. Đã loại lượt thiết lập lỗi quyền chạy Python trong tmpfs; lượt tính kết quả dùng symlink tới Python của image. Không suy kết quả này cho pip hoặc ARM64.

## 6. Phạm vi còn thiếu và bước quyết định

| Chủ đề | Mức bằng chứng | Điều còn thiếu |
|---|---|---|
| Nguồn, hash, kiến trúc | Đã đối chiếu 24 artifact | Không phải reproducible build hay chứng nhận tương thích OS |
| Bốn kênh D21 trên Linux x86-64 | Đã quan sát trong phạm vi nêu trên | Chưa kiểm crash thật, sử dụng dài ngày, cấu hình bên ngoài hay tất cả lệnh online |
| Linux ARM64 và macOS ARM64 | Chưa đủ bằng chứng hành vi | Cần runner bản địa mỗi đích, đối chứng mạng, cùng fixture và hash; ghi riêng kết quả, kể cả thất bại |
| Chữ ký | Chưa đủ bằng chứng tin cậy | Tra lại hai digest ShellCheck khi có hạn mức; kiểm trust root, log, signer, workflow và commit; quyết định khi upstream không có attestation |
| Khóa dependency Python | Đã thử trên Linux x86-64 | Khóa và thử lại trên từng đích trước khi cài |
| Thay đổi catalog, installer, hook/MCP, eval | Ngoài phạm vi | Chỉ làm sau quyết định riêng |

Dừng ở giới hạn runner và công cụ xác thực có sẵn. Không dùng giả lập làm bằng chứng native, không dùng credential để vượt hạn mức. Không lưu archive, nội dung TLS, profile, NetLog hay trace thô. Phụ lục giữ lệnh đo, đầu ra rút gọn, bộ đếm, mẫu DNS và các đích quan sát được để chạy lại; không thay thế log gốc khi cần điều tra sâu.

**Cách đếm nguồn.** [Phụ lục](tool-manager-d28.json) mục `references`, `tools`, `linux_x86_64` và `source_count`: 106 tài liệu, tệp source và phản hồi có nội dung, 15 bản ghi đo (8 CLI, 4 phiên browser, 2 đối chứng và 1 bộ thử lock). Một tệp nhiều vị trí chỉ tính một lần; không tính snippet tìm kiếm, lỗi HTTP, bản tải binary hay lần mở lại. Gộp theo 8 dự án upstream, Foundation, GitHub, PyPI, pip, strace, Chromium và đợt đo này. Các lượt đo cùng môi trường là một nguồn, không phải 15 lần kiểm độc lập. Dấu *unverified* chỉ kết quả chưa có nguồn độc lập thứ hai, không phải giá trị `verified` trong catalog.
