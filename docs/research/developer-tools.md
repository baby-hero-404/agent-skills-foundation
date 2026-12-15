# R4 · Máy mới cần tool nào và Tool Manager nên quản lý gì?

**Đã duyệt** (người duy trì, 2026-12-15) · Câu hỏi đã trả lời trong buổi grill Phase 4 (người duy trì, 2026-12-15; D29): câu 1 sáu tool và `agent-browser` cho doctor, cài managed trên Linux x86-64, Linux arm64 và macOS arm64; câu 2 dùng ánh xạ làm gợi ý, đồng ý một lần cho cả toolset; câu 3 đọc metadata của package manager; câu 4 rà pin mỗi release và khi có advisory, xem [design.md](../openspecs/prompt-base-lessons/design.md). · Nguồn khảo sát ngày 2026-12-15 · [Phase 2](../openspecs/prompt-base-lessons/tasks.md#phase-2-research) · [VISION](../VISION.md) mục 2 và 5: chỉ bổ sung công cụ khi cần và giữ quyền kiểm soát ở người dùng.

**Đề xuất: làm doctor trước, nhận diện sáu CLI đầu tiên là `rg`, `fd`, `jq`, `uv`, `ast-grep` và `gitleaks`.** Đây không phải danh sách bắt buộc cài khi dùng Foundation. Chỉ xem xét bộ cài managed khi đủ bằng chứng [quyền riêng tư theo D21](tool-privacy-and-telemetry.md). Không đổi PATH hoặc tự bật hook.

## Chọn theo công việc, không theo số skill

**Cách chọn:** ưu tiên năng lực agent/project đã có, rồi tool sẵn trên máy, cuối cùng mới xét cài riêng. “Ưu tiên” dưới đây là thứ tự đưa vào danh sách nhận diện, không phải mặc định cài. Chưa có phép đo năng suất để xếp hạng theo số phút tiết kiệm.

| Toolset | Nên nhận diện trước | Khi nào mới cần mở rộng | Có thể thay bằng |
| --- | --- | --- | --- |
| Essential | `rg`, `fd`, `jq`, `uv` | `uv` khi thực sự quản lý môi trường Python | Tìm kiếm native, `find`, JSON của Python, `venv` |
| Engineering | `ast-grep`, `gitleaks` | Khi truy vấn cú pháp hoặc rà secret được yêu cầu; che giá trị | Linter của project, scanner đã cấu hình |
| Code Intelligence | LSP của agent/project | Graphify khi phải tra quan hệ lặp lại trên codebase lớn | Tra định nghĩa/tham chiếu và xác nhận ở source; không cài một “LSP” chung cho mọi ngôn ngữ |
| Security | Gitleaks dùng chung, không cài lần hai | Semgrep với rule local; Trivy khi có DB và nhu cầu dependency/image | Gate bảo mật của project; không coi thiếu scanner là đã kiểm |
| Web | Browser tích hợp đủ quyền và đủ chức năng | Agent Browser nếu thiếu; browser engine là dependency riêng | Playwright có sẵn; thiếu cả hai thì báo chưa quan sát |
| Quality | ShellCheck, actionlint theo loại file | pre-commit chỉ nếu project dùng, cài CLI không cài hook | Check hiện có trong CI |
| Documentation | Preview Markdown/Mermaid có sẵn | Mermaid CLI nếu phải render; Vale, Pandoc, Typst theo đầu ra | Bảng hoặc sơ đồ chữ. S2 không yêu cầu xuất PDF |
| Experimental | Không chọn mặc định | RTK, Headroom sau R5 | Đầu ra nguyên bản, lọc trường khi cần |

**Ánh xạ D23 dựa trên các ví dụ hiện có**, không thêm cơ chế profile. Một Skill Profile có thể không cần tool ngoài điều kiện [README](../../README.md).

| Skill Profile | Bộ cài theo ví dụ | Toolset đề nghị, đều tùy chọn |
| --- | --- | --- |
| [Developer](../../examples/developer-profile/README.md) | Base + `dev-pr-note` | Essential, Engineering. Thêm Quality khi project có gate tương ứng. Không cần `gh` để viết bản nháp PR. |
| [Research](../../examples/research-profile/README.md) | Base + `research-source-note` | Essential để lọc nguồn; Documentation khi cần render. Không mặc định gửi tài liệu sang dịch vụ phân tích. |
| [Starter](../../examples/starter-profile/README.md) | Base + general, thêm engineering theo nhu cầu | Essential; Documentation cho báo cáo, Engineering cho code. Không kéo Web, Security hay Experimental chỉ vì có hai pack. |

S2, S4, S5 và S6 không cần CLI mới để thực hiện phần đọc/viết cốt lõi. S6 chỉ kết luận về lượt chạy nếu dùng được runner của project. S7 **bắt buộc năng lực browser**, không bắt buộc `agent-browser`; không có bằng chứng console/network thì ghi thiếu đúng phần đó.

## Nguồn, phiên bản, giấy phép và checksum

Đối chiếu [catalog `prompt_base`](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/scripts/dev_tools.json) với GitHub Releases theo tag, tên asset và `digest`, không dùng tên “latest” làm pin. Tám release, mỗi release bốn asset cho Linux và macOS, x86-64 và ARM64: **32 khớp, 0 lệch**. Xem `releases.<tool>.assets` tại link trên để lấy đúng **tên tệp và SHA-256 đủ 64 chữ số** theo từng nền tảng. Đây là đối chiếu metadata, không tải và băm lại 32 binary, không xác thực chữ ký. Các bảng sau là bằng chứng nghiên cứu, không phải catalog cài đặt.

| Tool và tag nguồn | Giấy phép | Kênh có thể đã có | SHA-256 Linux x86-64, tiền tố để tra |
| --- | --- | --- | --- |
| [ripgrep 16.0.0](https://github.com/BurntSushi/ripgrep/releases/tag/16.0.0) | MIT hoặc Unlicense | apt/brew `ripgrep` | `54268ab4643c` |
| [fd 10.5.2](https://github.com/sharkdp/fd/releases/tag/v10.5.2) | MIT hoặc Apache-2.0 | apt `fd-find` (`fdfind`), brew `fd` | `7e2d07fa2b88` |
| [jq 1.8.2](https://github.com/jqlang/jq/releases/tag/jq-1.8.2) | MIT cho jq; rà thêm thành phần đi kèm khi phân phối | apt/brew | `b1c22172dd30` |
| [uv 0.13.13](https://github.com/astral-sh/uv/releases/tag/0.13.13) | MIT hoặc Apache-2.0 | brew, release | `926d1122d403` |
| [Gitleaks 8.30.1](https://github.com/gitleaks/gitleaks/releases/tag/v8.30.1) | MIT | brew, release | `551f6fc83ea4` |
| [Agent Browser 0.45.0](https://github.com/vercel-labs/agent-browser/releases/tag/v0.45.0) | Apache-2.0 | npm, release | `5eff2baaabb3` |
| [Trivy 0.77.0](https://github.com/aquasecurity/trivy/releases/tag/v0.77.0) | Apache-2.0 | brew, release | `c9504e6ff818` |
| [RTK 1.3.0](https://github.com/rtk-ai/rtk/releases/tag/v1.3.0) | Apache-2.0 | release | `cdef84131115` |

Với năm gói Python, catalog cũ chỉ ghim gói trực tiếp. Các link dưới là metadata PyPI đúng phiên bản (`urls[].filename`, `digests.sha256`); mẫu chọn Linux x86-64 hoặc wheel `any`. Có thể dùng `uv tool` hoặc pip trong venv riêng. `any` không bảo đảm dependency bắc cầu chạy trên mọi máy. Không dùng hash này cho wheel khác.

| Gói và nguồn | Giấy phép gói | Wheel mẫu và yêu cầu | SHA-256 do PyPI công bố |
| --- | --- | --- | --- |
| [ast-grep-cli 0.51.3](https://pypi.org/pypi/ast-grep-cli/0.51.3/json) | MIT | `ast_grep_cli-0.51.3-py3-none-manylinux_2_28_x86_64.whl` | `c66a670ec71850bbdd01d5c519f4dad4a1c42194226225a2ee600a9ea6a6bdc7` |
| [graphifyy 0.9.127](https://pypi.org/pypi/graphifyy/0.9.127/json) | Apache-2.0 | `graphifyy-0.9.127-py3-none-any.whl`, Python ≥3.11.5 và <3.15 | `47db9ff91dabcca9b119019629b6e8644b425a405af3e2a6b73a8d00fba30ef1` |
| [headroom-ai 0.45.0](https://pypi.org/pypi/headroom-ai/0.45.0/json) | Apache-2.0 | `headroom_ai-0.45.0-cp310-abi3-manylinux_2_28_x86_64.whl`, Python ≥3.11, thêm extra `mcp` nếu cần | `75c386fb9d9124ea9259a61567ffa46128759f2695691459c6e7d751f9d4c2ca` |
| [semgrep 1.188.0](https://pypi.org/pypi/semgrep/1.188.0/json) | LGPL-2.1-or-later, không bao gồm quyền dùng rule Pro | `semgrep-1.188.0-cp310.cp311.cp312.cp313.cp314.py310.py311.py312.py313.py314-none-manylinux_2_34_x86_64.whl` | `3f735055464fd2d3737b479d4e965d47e93803c59c872678efce552e84c69d9f` |
| [pre-commit 4.6.2](https://pypi.org/pypi/pre-commit/4.6.2/json) | MIT | `pre_commit-4.6.2-py2.py3-none-any.whl`, Python ≥3.10 | `e2dde9a75d3bce11bd3831c26d134df00a2803c1d818be6a0383c3dcda25dc4e` |

## Công cụ ngoài danh sách gốc

Các ứng viên từ [ghi chú §5](notes/prompt-base-lessons.md#5-công-cụ-đề-xuất-theo-nhu-cầu-không-chọn-sẵn-cả-13). Chỉ đưa ShellCheck và actionlint vào đợt **nhận diện** kế tiếp nếu project có shell hoặc GitHub Actions. Còn lại giữ theo nhu cầu. Tất cả **chưa rõ** về đủ ba kênh D21; chưa xác nhận bộ cờ tắt nên không cấp quyền cài. Mẫu release GitHub cho Linux x86-64, không suy sang nền tảng khác.

| Nguồn, phiên bản, giấy phép | Kênh, mạng và nơi ghi | SHA-256 của mẫu tham chiếu |
| --- | --- | --- |
| [ShellCheck 0.12.0](https://github.com/koalaman/shellcheck/releases/tag/v0.12.0), GPL-3 | apt/brew, phân tích local ra stdout, chọn `.tar.xz` | `28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754` |
| [actionlint 1.7.12](https://github.com/rhysd/actionlint/releases/tag/v1.7.12), MIT | brew/release, local ra stdout; rà cả linter phụ | `8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8` |
| [Mermaid CLI 12.2.0](https://registry.npmjs.org/@mermaid-js%2fmermaid-cli/12.2.0), MIT | npm, Node ≥22.13, tarball JS; Chromium tách riêng, ghi hình và cache | `5aea6d89f3c54cfdff969430e1bcdc0212459806d74fd450d4a36d3144869a3b` |
| [Vale 3.31.0](https://github.com/errata-ai/vale/releases/tag/v3.31.0), MIT | brew/release, style local; sync có tải và ghi style | `78a1eb4c3ba135e90867cad31d4c3833aa14fb996a1ac1c8c15b1bdadf95c407` |
| [Pandoc 3.14](https://github.com/jgm/pandoc/releases/tag/3.14), GPL-2.0-or-later | apt/brew, ghi tài liệu, tài nguyên URL và filter tùy input | `c5f4720cdefb3f7bdc5d07202ef579feef0d1370773c873804dd8fdaa8c4f1b8` |
| [Typst 0.15.1](https://github.com/typst/typst/releases/tag/v0.15.1), Apache-2.0 | brew/release, có thể tải package; cache và tài liệu xuất | `a6d077d0a95eed5a2eba715b2dae06be954f624ccbf85758a03f389ded33118c` |
| [yq 4.55.1](https://github.com/mikefarah/yq/releases/tag/v4.55.1), MIT | brew/release, bản Go, JSON/YAML local, ghi khi sửa tại chỗ | `6e92be74575f4a03255b0aff9f7fcba37071a26c955387d4f62ca21ed4e190e9` |
| [delta 0.23.0](https://github.com/dandavison/delta/releases/tag/0.23.0), MIT | brew/release, diff local ra pager; chọn bản musl | `1472cad04c27ef25e986a04bdec77f8eb0c2ba3b1a8c9c0a5ac5440e2a10c17a` |

Mermaid CLI: băm tarball, đối chiếu SHA-512 với npm, chưa kiểm dependency. `yq`: dùng mục SHA-256 thứ 18 trong danh sách thuật toán của release cho `yq_linux_amd64`; tải binary chưa trọn, không dùng hash của tệp dở. Các dòng khác dùng digest release. `skills-ref` giữ theo [quy trình của maintainer](../../core/standards/skill-standard.md#using-skills-ref), không biến thành yêu cầu máy mới.

## Đối chiếu D20: lấy cơ chế, không lấy quyền mặc định

| Bằng chứng ở `e5c90d4` | Nên giữ | Không mang sang |
| --- | --- | --- |
| [Catalog](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/scripts/dev_tools.json#L2-L17), [installer:52–86](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/scripts/install_dev_tools.py#L52-L86) | Tách dữ liệu khỏi cài đặt, cho xem phần thiếu | TTY chọn hết từ đầu; chỉ đề xuất phần thiếu của Toolset đã chọn và xin phép từng tool. |
| [installer:111–161](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/scripts/install_dev_tools.py#L111-L161) | Kiểm hash trước giải nén; tìm bản sẵn; `uv tool` không đọc config, không build, hoặc venv chỉ nhận wheel | Không suy rằng tìm thấy là tương thích. Không coi ghim gói đầu là khóa cây dependency. Tách cache, kiểm wheel và hash bắc cầu theo platform. |
| [installer:171–206](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/scripts/install_dev_tools.py#L171-L206) | Nhận biết launcher, từ chối đụng file khác chủ | Không tự tạo symlink, không thay PATH. Marker không thay manifest và hash trước khi gỡ. Update lỗi phải còn bản cũ; hai Toolset cùng dùng một bản không xóa nhầm. |
| [integrations:141–175](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/scripts/dev_tool_integrations.py#L141-L175) | Tách cấu hình theo agent | Không tự đăng ký MCP Headroom, hook RTK hoặc chép `local-code-tools` vào ba thư mục skill khi chọn CLI. Xin phép từng agent và scope, hoàn tác không đè sửa đổi. D22: không giao quyền này cho adapter. |

## Trường hợp dễ chọn sai trên máy mới

| Tình huống | Khuyến nghị | Không suy ra |
| --- | --- | --- |
| Đã có tool từ hệ điều hành nhưng không xác định được phiên bản an toàn | Báo tìm thấy, chưa xác minh tương thích. Không gọi binary lạ để hỏi phiên bản. | Không ghi đè hoặc tự thay bằng bản managed. |
| Hai Toolset cùng cần Gitleaks | Báo một bản cài và hai nơi sử dụng. Khi bỏ một Toolset, phân biệt bỏ tham chiếu với gỡ file. | Không sở hữu bản cài chỉ vì phát hiện trong PATH. |
| Project web đã có Playwright nhưng không đọc được network | Báo năng lực còn thiếu của lượt audit, xem [S7](webapp-audit-comparison.md). | Thêm CLI không mặc nhiên cấp quyền đọc network hay truy cập production. |
| Đã khớp hash nhưng chưa chứng minh tắt kiểm phiên bản | Dừng ở mức thông tin; chỉ rõ kênh chưa xác minh. | Metadata release không thay kiểm tra bytes khi tải và kiểm tra hành vi của đúng artifact. |

Phạm vi là khảo sát đầu vào cho [D6, D20–D23](../openspecs/prompt-base-lessons/proposal.md#decisions). Chưa thiết kế manifest, chạy installer hay đo lợi ích của từng tool. Hai nhóm liên quan cần quyết riêng: [nén context](context-compression.md) và [phạm vi adapter so với doctor](skill-context-and-routing.md).

## Câu hỏi cho người duy trì

1. Có ưu tiên sáu tool đã nêu cho doctor, giữ Security/Web/Documentation theo nhu cầu và chưa cho phép bản cài managed nào trước khi có bằng chứng D21? Nền tảng nào cần xác minh trước ngoài Linux x86-64?
2. Có dùng ba ánh xạ Skill Profile → Toolset bên trên làm đầu vào thiết kế, không tự cài theo profile?

## Bổ sung sau review (2026-12-15)

**Danh tính gói.** Bảng trên khớp checksum với metadata, nhưng checksum không cho biết gói trên registry có thuộc đúng dự án đã khảo sát không. `project_urls` trong metadata PyPI do người phát hành tự khai, nên cần thêm một trong hai bằng chứng: provenance của Trusted Publishing (PyPI ký và trỏ tới repo phát hành), hoặc liên kết ngược (tài liệu chính thức của dự án nêu đúng tên gói). Kết quả tra ngày 2026-12-15 cho ba tên dễ nhầm:

| Gói | Provenance (Trusted Publishing) | Liên kết ngược | Kết luận |
| --- | --- | --- | --- |
| [`graphifyy` 0.9.127](https://pypi.org/project/graphifyy/0.9.127/) | Có cho cả hai file; repo phát hành `Graphify-Labs/graphify`, workflow `.github/workflows/publish.yml` | [README](https://github.com/Graphify-Labs/graphify) ghi gói PyPI là `graphifyy` (hai chữ y), và các gói `graphify*` khác **không liên quan** | Đúng gói. Tên hai chữ y là cố ý. Chỉ một maintainer trên PyPI (`captainturbo`), khác tài khoản nhận tài trợ ở README (`safishamsi`); hai bằng chứng trên đủ, không cần suy quan hệ giữa hai tài khoản. Metadata có cả `LICENSE-MIT` dù khai Apache-2.0: cần đọc khi chốt giấy phép. |
| [`headroom-ai` 0.45.0](https://pypi.org/project/headroom-ai/0.45.0/) | Có cho cả 6 file; repo `headroomlabs-ai/headroom`, commit `ce0460c`, workflow `.github/workflows/release.yml` | Chưa tra tài liệu của dự án (provenance đã đủ) | Đúng gói. |
| [`ast-grep-cli` 0.51.3](https://pypi.org/pypi/ast-grep-cli/0.51.3/json) | **Không có** cho wheel Linux x86-64 (API integrity của PyPI trả 404) | [Quick start chính thức](https://ast-grep.github.io/guide/quick-start.html) ghi `pip install ast-grep-cli`; npm là `@ast-grep/cli` | Đúng gói theo liên kết ngược, nhưng không có chữ ký. Giấy phép chỉ có trong classifier (MIT), trường license để trống. |

Chưa tra `semgrep` và `pre-commit` (tên phổ biến, ít rủi ro nhầm) và gói npm của Agent Browser, Mermaid CLI. Quy tắc đề xuất cho catalog: chỉ nhận gói có provenance hoặc liên kết ngược từ tài liệu chính thức, ghi bằng chứng nào vào cột nguồn.

**Kênh PyPI và D21.** uv và pip gửi thông tin môi trường trong User-Agent mỗi lần tải, và không tắt được ([chi tiết](tool-privacy-and-telemetry.md#bổ-sung-sau-review-2026-12-15)). Điều này chạm cả năm gói Python ở bảng trên: nếu người duy trì coi đó là "báo cáo sử dụng" theo D21, phải chọn kênh khác cho từng tool.

**Doctor cần nguồn phiên bản không phải chạy binary.** Kết luận "không gọi `--version`" đúng với yêu cầu chỉ đọc, nhưng chưa nêu thay bằng gì, nên mọi bản cài của người dùng sẽ là "chưa rõ". Cần thêm một bảng cho từng tool:
- Phiên bản đọc được từ file nào: cơ sở dữ liệu của dpkg hoặc rpm, thư mục Cellar của Homebrew, `dist-info/METADATA` trong venv hoặc môi trường của `uv tool`, `package.json` của gói npm, manifest của Foundation.
- Tool nào có `--version` đã được kiểm trong môi trường cô lập là không dùng mạng, không ghi file. Chỉ những tool này mới được khai báo cách kiểm phiên bản bằng lệnh (`design.md`, Phase 4).

**Độ mới của pin.** Các phiên bản lấy từ catalog `prompt_base`, chưa so với release mới nhất ở mốc khảo sát và chưa rà advisory bảo mật. Cần nêu: phiên bản mới nhất khi tra, có advisory nào cho bản ghim không, và đề xuất ai cập nhật pin, khi nào (theo lịch hay khi có advisory).

**Chữ ký và attestation.** Ghi tool nào phát hành chữ ký (ví dụ cosign) hoặc GitHub attestation, để `design.md` quyết có kiểm thêm ngoài SHA-256 không.

**Giấy phép khi không phân phối lại.** Tool manager tải từ upstream về máy người dùng, Foundation không đóng gói lại binary. GPL (ShellCheck, Pandoc) và LGPL (Semgrep) chỉ thành vấn đề nếu Foundation phân phối lại. Ghi rõ để không loại nhầm các tool này.

### Câu hỏi bổ sung

3. Có cho doctor đọc metadata của package manager (đọc file, không chạy lệnh) để lấy phiên bản bản cài của người dùng?
4. Ai cập nhật pin, theo lịch hay khi có advisory? Doctor có báo bản ghim đã có advisory không?
