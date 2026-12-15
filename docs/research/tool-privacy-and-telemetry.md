# R4 · Khi nào có thể xác nhận một tool không gửi telemetry?

**Đã duyệt** (người duy trì, 2026-12-15) · Câu hỏi đã trả lời trong buổi grill Phase 4 (người duy trì, 2026-12-15; D28): câu 1 xét tool cục bộ trước; câu 2 tool chỉ tắt qua launcher được quản lý khi binary thật ở ngoài PATH; câu 3 User-Agent của kênh tải không tính, báo trước; câu 4 tắt telemetry của kênh cài cho đúng lệnh Foundation chạy, xem [design.md](../openspecs/prompt-base-lessons/design.md). · Nguồn khảo sát ngày 2026-12-15 · [Phase 2](../openspecs/prompt-base-lessons/tasks.md#phase-2-research) · [VISION](../VISION.md) mục 2 và 5: chỉ bổ sung công cụ khi cần và giữ quyền kiểm soát ở người dùng.

**Chưa có bản cài nào đủ bằng chứng cho [D21](../openspecs/prompt-base-lessons/proposal.md#decisions).** 32 checksum khớp metadata release trong [catalog khảo sát](developer-tools.md) chỉ trả lời câu hỏi về nguồn tệp. Để quyết định cho phép cài còn cần biết điều gì xảy ra lần đầu chạy, khi lỗi, lúc kiểm phiên bản và khi gọi qua tích hợp khác.

## Mạng và nơi ghi của 13 tool

Phiên bản, hệ điều hành, kênh phân phối, giấy phép và nguồn hash nằm ở [bảng R4](developer-tools.md#nguồn-phiên-bản-giấy-phép-và-checksum). Các cờ dưới đây là đầu mối để xác minh, **không phải** cấu hình đã kiểm thành công.

**Cách đọc:** `chưa rõ` không phải “tắt”. Rà tĩnh chỉ dấu telemetry, analytics, báo lỗi và kiểm tra bản mới trong mã nguồn theo tag, tài liệu và cấu hình launcher. Không tìm thấy chỉ dấu không chứng minh không có đường gửi. Chưa chạy tool hay quan sát traffic. Với mọi dòng, nếu chưa chứng minh được cả ba nhóm **thống kê sử dụng, báo lỗi, kiểm tra cập nhật** cho bản phân phối và cách gọi thực tế thì chỉ nhận diện bản người dùng; không cho Foundation quản lý. Mạng phục vụ tác vụ cũng cần quyền riêng, kể cả khi telemetry đã tắt.

| Tool | Mạng và nơi ghi khi dùng | Gửi gì, tắt và kiểm thế nào |
| --- | --- | --- |
| `rg`, `fd`, `jq` | Tìm/lọc cục bộ ra stdout. Không dùng chế độ chạy lệnh phụ của `fd` hay bộ xử lý ngoài của `rg` để dò phiên bản. | Chưa thấy cơ chế gửi mặc định trong phần nguồn đã rà; chưa có cờ tắt để xác minh. Kiểm hash bản build, cấu hình và thử trong môi trường chặn mạng trước khi kết luận. |
| `uv` | Registry, wheel, tải Python; cache, môi trường, lockfile tùy lệnh. | [UV_OFFLINE](https://github.com/astral-sh/uv/blob/0.13.13/crates/uv-static/src/env_vars.rs) giới hạn mạng lúc dùng, không phải chứng nhận telemetry. Cờ tắt version check của pip [không có tác dụng với uv](https://github.com/astral-sh/uv/blob/0.13.13/crates/uv-cli/src/compat.rs#L168-L172). Tách cài đã cho phép khỏi đọc metadata. |
| `ast-grep` | Tìm AST cục bộ ra stdout; rewrite ghi source. | Không thấy kênh báo dùng ở CLI đã rà. Kiểm đúng gói CLI, không suy từ kiểm phiên bản binding Node; không rewrite khi audit. |
| Gitleaks | Scan cục bộ, có thể gọi Git, ghi report khi yêu cầu. | Không thấy kênh gửi mặc định trong CLI đã rà; chuỗi Sentry trong rule nhận diện không phải báo lỗi của tool. Không dùng report chứa secret để làm log doctor. |
| Graphify | Graph/cache, log truy vấn có thể chứa câu hỏi và đường dẫn. Semantic extraction có thể chọn provider theo API key. | [Mô tả gói](https://pypi.org/project/graphifyy/0.9.127/) nói không telemetry nhưng mô tả ghi query mặc định; [mã theo tag](https://github.com/Graphify-Labs/graphify/blob/v0.9.127/graphify/querylog.py#L15-L28) lại opt-in. Kiểm wheel thực, đặt `GRAPHIFY_QUERY_LOG_DISABLE=1` và `GRAPHIFY_BACKEND=none` cho đồ thị code local; không suy ra chặn mọi cập nhật. |
| Agent Browser | Truy cập origin, có thể tải browser; profile, socket, screenshot. | [CLI kiểm bản Chrome](https://github.com/vercel-labs/agent-browser/blob/v0.45.0/cli/src/native/actions.rs#L3742-L3774) qua [feed Google](https://github.com/vercel-labs/agent-browser/blob/v0.45.0/cli/src/browser_security.rs#L8-L36). Kiểm `AGENT_BROWSER_NO_VERSION_CHECK=1` ở **daemon**; launcher mẫu thiếu cờ này. Không đánh đồng với telemetry của browser, provider hay trang. Khi tắt cảnh báo, phải kiểm độ mới của browser riêng. |
| Trivy | DB, checks, VEX, registry, Maven; cache và báo cáo. | [ID cài, OS, version, tùy chọn scan](https://github.com/aquasecurity/trivy/blob/v0.77.0/docs/guide/advanced/telemetry.md). Kiểm đồng thời `--disable-telemetry` và `--skip-version-check` theo [air-gap](https://github.com/aquasecurity/trivy/blob/v0.77.0/docs/guide/advanced/air-gap.md#check-updates-service). `--offline-scan` không thay hai cờ, không tự ngăn tải DB. |
| Semgrep | Registry, metrics, kiểm phiên bản; cache, settings, output. | [Metrics](https://github.com/semgrep/semgrep/blob/v1.188.0/cli/src/semgrep/metrics.py#L322-L365) có hash project và dữ liệu rule. Kiểm [cấu hình scan](https://github.com/semgrep/semgrep/blob/v1.188.0/cli/src/semgrep/commands/scan.py#L1000-L1002): `--metrics=off`, `--disable-version-check`, không export trace, rule local. `auto` không chạy khi tắt metrics. Không suy từ CLI sang MCP. |
| pre-commit | Có thể tải repo hook và dependency; [cache](https://github.com/pre-commit/pre-commit/blob/v4.6.2/pre_commit/store.py#L25-L40), hook Git và file project. | Chưa xác nhận mọi kênh gửi của CLI; mỗi hook là chương trình riêng, không kế thừa bảo đảm. Kiểm nguồn và pin từng hook, không gọi hook từ doctor. |
| RTK | SQLite local lưu thống kê lệnh; có thể gửi định kỳ khi opt-in. | [Bản 1.3.0](https://github.com/rtk-ai/rtk/blob/v1.3.0/docs/TELEMETRY.md) mô tả ID, môi trường, lượng dùng và chất lượng bộ lọc. [Kiểm](https://github.com/rtk-ai/rtk/blob/v1.3.0/src/core/telemetry_cmd.rs#L92-L100) `RTK_TELEMETRY_DISABLED=1`, không bật hook. Tắt gửi không xóa [tracking DB](https://github.com/rtk-ai/rtk/blob/v1.3.0/src/core/tracking.rs#L83-L85). |
| Headroom | Cache model, giá và bản mới; proxy/MCP có đường dữ liệu riêng. | [Beacon tóm tắt phiên mặc định bật](https://github.com/headroomlabs-ai/headroom/blob/v0.45.0/headroom/telemetry/beacon.py#L1-L23), khác thống kê local. Kiểm `HEADROOM_BEACON=off`, `HEADROOM_TELEMETRY=off`, [HEADROOM_UPDATE_CHECK=off](https://github.com/headroomlabs-ai/headroom/blob/v0.45.0/headroom/update_check.py#L1-L17), [HEADROOM_OFFLINE=1](https://github.com/headroomlabs-ai/headroom/blob/v0.45.0/headroom/offline.py#L1-L18) và không export OTLP. Không dùng proxy thật để thử nén. |

Tám [ứng viên bổ sung](developer-tools.md#công-cụ-ngoài-danh-sách-gốc) cũng chưa xác minh đủ cả ba nhóm gửi. Giữ ngoài danh sách được phép cài. Không đánh đồng không có tài khoản với không có dữ liệu định danh.

## Điều gì đủ để thay đổi kết luận?

**Nên xác minh hai lần, ở hai nơi khác nhau.** Trước khi một phiên bản đủ điều kiện: rà đúng artifact và dependency, kiểm cả lần chạy đầu, đường lỗi, gọi trực tiếp và qua launcher trong môi trường cô lập, quan sát cả lần **thử** kết nối, không chỉ kết nối thành công. Khi doctor chạy: chỉ đối chiếu file, hash, cấu hình có hiệu lực và bằng chứng đã có cho đúng bản/nền tảng. Không tự gọi `--version`, khởi tạo cache, chạy model hay thử mạng. Launcher đặt biến nhưng executable vẫn có thể chạy ngoài launcher thì không đủ căn cứ cho toàn bản cài. Thiếu bằng chứng trước cài thì không cài; sau cài phát hiện bật hoặc chưa rõ thì hoàn tác, không ghi thành công vào manifest.

| Bằng chứng | Kết luận hẹp nhất có thể rút ra |
| --- | --- |
| Không tìm thấy từ khóa telemetry trong source chính | Còn phải kiểm dependency, cách đóng gói và đường báo lỗi. |
| Tool không gửi được vì mạng bị chặn | Chỉ biết môi trường chặn được kết nối; nếu tool vẫn thử gửi, chưa chứng minh tắt. |
| Launcher tắt kiểm phiên bản, đường gọi trực tiếp bỏ qua launcher | Chỉ launcher có cấu hình được khảo sát. Không cấp kết luận cho mọi đường gọi. |
| Đã tắt thống kê, vẫn tải DB hoặc model | Phải mô tả mục đích, đích, lúc tải và dữ liệu gửi riêng; tắt telemetry không phải cấp quyền mạng. |
| Đổi phiên bản, nền tảng hoặc thêm MCP | Kết luận trước không tự áp dụng cho tổ hợp mới. Không dùng bản cài CLI làm chứng cứ cho proxy. |

Một hồ sơ đủ để người duy trì xem xét nên nối được **artifact và hash → cách gọi → cấu hình thực sự có hiệu lực → bằng chứng riêng cho từng kênh → nơi ghi cục bộ**. Dữ liệu quan sát dùng đầu vào giả, không đem transcript thật qua proxy. Không bật tích hợp để thử nếu chỉ có quyền kiểm CLI. Với CLI đã có sẵn, báo giới hạn thay vì tự sửa cấu hình của người dùng.

## Câu hỏi cho người duy trì

1. Có ưu tiên xác minh các tool chỉ xử lý dữ liệu cục bộ trước những tool cần tải DB, browser hoặc model?
2. Với một bản chỉ tắt được qua launcher, có yêu cầu ngăn đường gọi bỏ qua launcher trước khi xét cho phép cài?

## Bổ sung sau review (2026-12-15)

**Kênh cài cũng gửi dữ liệu, chưa có trong bảng.** D21 xét bản cài do Foundation tạo, nhưng lần cài qua package manager cũng do Foundation khởi động. Kết quả tra tài liệu và mã nguồn ngày 2026-12-15 (đọc tài liệu, chưa quan sát traffic):

| Kênh | Gửi gì | Tắt được không, bằng gì | Nguồn |
| --- | --- | --- | --- |
| Homebrew, analytics | Tên gói và tap công khai, tùy chọn cài, cài trực tiếp hay do dependency, kiến trúc CPU, tên và phiên bản chính của hệ điều hành, phiên bản Homebrew, tên lệnh (bỏ giá trị tham số). Không có user ID hay trường IP trong payload. Gửi qua HTTPS trong tiến trình nền, giữ 365 ngày. Opt-out: có thông báo trước lần gửi đầu, rồi gửi nếu không tắt. | Có: `HOMEBREW_NO_ANALYTICS=1` hoặc `brew analytics off`; kiểm bằng `brew analytics state` (là chạy lệnh, doctor không dùng được). `HOMEBREW_ANALYTICS_DEBUG=1` **không** tắt gửi. | [Analytics](https://docs.brew.sh/Analytics) |
| Homebrew, tự cập nhật | `brew install`, `upgrade`, `tap` tự chạy `brew update` nếu lần cập nhật trước đã quá `HOMEBREW_AUTO_UPDATE_SECS` (mặc định 24 giờ). | Có: `HOMEBREW_NO_AUTO_UPDATE=1`. Homebrew cảnh báo tắt có thể làm hỏng cấu hình khi tap mới. | [Manpage, mục Environment](https://docs.brew.sh/Manpage) |
| npm | `update-notifier` mặc định `true` (kiểm npm có bản mới). `audit` mặc định `true`: gửi báo cáo audit (cây dependency) tới registry cùng lệnh cài. User-Agent mặc định gồm phiên bản npm và Node, platform, arch, cờ workspaces, tên CI. | `update-notifier=false`, `audit=false`; User-Agent thay được bằng cấu hình `user-agent`. | [npm config](https://docs.npmjs.com/cli/v11/using-npm/config) |
| uv 0.13.13 (linehaul) | Gắn vào User-Agent khi gọi chỉ mục gói: installer, Python, implementation, distro (Linux đọc `/etc/os-release`, kèm libc), system, CPU, cờ CI. Mục đích: thống kê của PyPI. | **Không có cách tắt** trong `linehaul.rs`; issue xin opt-out (#8474) đóng mà không thêm tính năng. Thành viên nhóm uv cho biết pip cũng không có opt-out. | [linehaul.rs @ 0.13.13](https://github.com/astral-sh/uv/blob/0.13.13/crates/uv-client/src/linehaul.rs), [PR #2493](https://github.com/astral-sh/uv/pull/2493), [issue #8474](https://github.com/astral-sh/uv/issues/8474) |
| Browser do Agent Browser tải | Chưa tra. Telemetry và báo lỗi của chính browser, tách khỏi phần kiểm phiên bản của CLI đã nêu ở trên. | Chưa rõ | — |

**Hệ quả.** Ba kênh Homebrew, npm và release GitHub có checksum đều tắt được phần gửi đi. uv và pip thì không: mỗi lần tải từ PyPI đều gửi thông tin môi trường trong User-Agent. Với năm gói Python ở [R4](developer-tools.md) (`ast-grep-cli`, `graphifyy`, `headroom-ai`, `semgrep`, `pre-commit`), nếu D21 tính linehaul là "báo cáo sử dụng" thì không có đường cài qua PyPI nào đạt. Còn lại hai cách: tải wheel bằng một công cụ không gắn linehaul rồi kiểm SHA-256 (cần thiết kế riêng), hoặc dùng kênh khác của cùng tool (ví dụ `ast-grep` có Homebrew, Cargo, npm `@ast-grep/cli`). Đây là đầu vào cho câu hỏi 3.

**Hệ quả cho doctor.** Bảng trên giả định có đường để kiểm cấu hình có hiệu lực, nhưng doctor không được chạy tool. Cần ghi với từng tool: cấu hình tắt nằm ở biến môi trường, file cấu hình hay cờ dòng lệnh. Chỉ biến môi trường của launcher và file cấu hình là doctor đọc được; cờ dòng lệnh chỉ có hiệu lực khi gọi qua launcher (câu hỏi 2).

### Câu hỏi bổ sung

3. Thông tin môi trường gửi trong User-Agent khi tải gói có tính là "báo cáo sử dụng" theo D21 không? Nếu có mà không tắt được, có cấm kênh đó (ví dụ chỉ dùng release có checksum)?
4. Telemetry của kênh cài (Homebrew, npm) có phải tắt theo cùng điều kiện D21, dù chỉ áp trong lần cài do Foundation chạy?
