# AI coding agent nên cài gì? Ưu tiên tìm đúng dữ liệu và kiểm được kết quả

**Báo cáo nghiên cứu · 2026-12-16 · Chờ duyệt; mục 6 đã duyệt (người duy trì, 2026-12-16).** Bổ sung cùng ngày: mục 6 (đánh giá lại theo chức năng) và mục 7 (đối chiếu một báo cáo do người duy trì cung cấp). Phục vụ [VISION §2, §5 và §6](../VISION.md): chọn năng lực dùng chung theo nhu cầu, giảm context, đo trước khi tối ưu và cấp quyền tối thiểu.

**Khuyến nghị cho người duy trì:** trên máy phát triển đã có Git và shell, nếu agent thiếu khả năng tìm nội dung và lọc JSON thì ưu tiên `rg` và `jq`. Thêm `fd` khi thường xuyên tìm file theo tên, loại hoặc đường dẫn. Sau đó ưu tiên **chạy được test, build và linter của chính project** hơn là cài thêm công cụ tìm kiếm. Nếu agent đã làm được các việc này bằng công cụ tích hợp, có thể không cần cài thêm gì.

**Riêng repo này:** chưa có lý do để mở rộng image eval mặc định. Image `browser` đã có bảy CLI và Chrome. Hai ứng viên đáng **đo thêm** cho công việc bảo trì repo là ShellCheck và actionlint vì có nhiều script Bash và [workflow GitHub Actions](../../.github/workflows/verify.yml). Giữ chúng ngoài image mặc định nếu ca thử không dùng. Chưa nên bật nén context hoặc đăng ký MCP, hook trên toàn máy.

**Ngoài danh sách ban đầu**, ba lựa chọn nên thử trước tùy đầu việc: **DuckDB** khi phải nối nhiều bảng kết quả eval, **Trafilatura** khi trích bài viết từ HTML, **zizmor** khi review quyền và cấu hình GitHub Actions. Nếu chỉ cần đọc một file, một trang hoặc một workflow đơn giản, chưa cần cài cả ba. Xem mục 2 để chọn công cụ thay thế hoặc bổ trợ ở từng nhóm.

**Cài gì theo chức năng:** mặc định chỉ `rg`, `fd`, `jq`, `uv`; các tool khác cài theo pack, profile hoặc project. ShellCheck là ứng viên cho toolset `engineering` còn actionlint chỉ khi project có workflow (đã đo ở [mục 8](#8-đo-shellcheck-và-actionlint-trên-repo-này-2026-12-16)). Hai điều mới cần xử lý: uv không đọc `pip.conf`, và gitleaks chỉ còn vá bảo mật (Betterleaks là bản kế nhiệm, chưa kiểm). Xem [mục 6](#6-đánh-giá-lại-tool-nào-cần-cài-theo-chức-năng-bổ-sung-2026-12-16).

**Độ tin cậy:** cao về chức năng được tài liệu upstream mô tả, trung bình về thứ tự ưu tiên, chưa đủ để xếp hạng tốc độ hay mức tiết kiệm cho agent của repo. Không coi “nên dùng” là “Foundation được phép tự cài”.

## 1. Chọn theo phần việc còn thiếu

Bảng này là **khuyến nghị**, không phải danh sách bắt buộc hay thay đổi [toolset hiện hành](../../scripts/tools/catalog.json). Đọc từng hàng từ trái sang phải; dừng khi đã có đủ năng lực.

| Công việc | Dùng trước | Chỉ bổ sung khi | Dấu hiệu làm đúng |
| --- | --- | --- | --- |
| 1. Tìm kiếm và lọc | Search/glob của agent, `git grep`, `find` | `rg` cho nội dung; `fd` cho tên file; `jq` cho JSON/JSONL; `yq` bản Go khi xử lý nhiều YAML | Tìm đúng cả file cần xét ngoài Git; kết quả còn đường dẫn, dòng hoặc ID để mở lại |
| 2. Phát triển và môi trường | Toolchain, lockfile, test runner của project | `uv` cho Python nếu tương thích; `ast-grep` cho mẫu cú pháp lặp hoặc nhiều dòng | Không tự đổi lockfile; xem được tập vị trí trước khi sửa; test liên quan đạt |
| 3. Hiểu codebase lớn | Search cho chuỗi; LSP đúng ngôn ngữ cho symbol | Graphify (`graphifyy`) khi phải truy quan hệ qua nhiều module lặp lại và có thể cập nhật graph | Kiểm được một đường gọi ở source hiện hành, không chỉ trên sơ đồ |
| 4. Giao diện và web | Browser tích hợp hoặc Playwright có sẵn | `agent-browser` nếu thiếu khả năng thao tác hoặc ca yêu cầu đúng CLI; phải có browser engine | Mở trang, thao tác, đọc trạng thái mới; có console/network nếu kết luận dựa vào chúng |
| 5. Bảo mật | Gate đã cấu hình trong project/CI | Gitleaks cho secret; Semgrep cho rule mã nguồn; Trivy cho dependency/image khi có DB phù hợp | Ghi phạm vi đã quét, phiên bản rule/DB và phần bỏ sót; không lộ secret |
| 6. Chất lượng trước commit | Test, lint của repo và `git diff --check` | ShellCheck cho shell; actionlint cho GitHub Actions; pre-commit nếu repo dùng | Phân biệt lỗi mới, lỗi cũ và kiểm tra chưa chạy; không tự cài hook |
| 7. Tài liệu và báo cáo | Preview Markdown/Mermaid, trình đọc PDF sẵn có | `pdftotext` để đọc PDF có lớp chữ; Vale cho style; Pandoc để chuyển định dạng; Typst để dàn trang PDF; Mermaid CLI để xuất hình | Kiểm đúng trang, bảng, font và liên kết của đầu ra thật |
| 8. Giảm context | Giới hạn phạm vi truy vấn, lọc trường, tóm tắt có đường dẫn về bản gốc | RTK hoặc Headroom chỉ trong thử nghiệm riêng khi đã đo phần chi phí còn lớn | Giảm chi phí mỗi việc làm đúng, không mất cảnh báo, thứ tự hay bằng chứng |

### Ba tình huống dễ quyết định sai

- **Agent có `grep` và `glob` tốt nhưng không chạy được test:** sửa môi trường chạy test trước. Thêm `fd` không giúp xác nhận bản sửa. Với pytest, có thể bắt đầu từ [traceback ngắn](https://docs.pytest.org/en/stable/how-to/output.html), rồi đọc đủ lỗi đầu tiên liên quan thay vì nén mọi log.
- **Agent làm research:** `jq` và `pdftotext` giúp đọc dữ liệu đã có. Chúng không thay quyền tìm web, mở bài gốc hoặc kiểm câu trích. [deep-research](../../packs/general/deep-research/SKILL.md) cần khả năng tìm và đọc trang cho câu hỏi mở; nếu chỉ dùng file được giao thì không cần bật mạng.
- **Máy mới có `webapp-audit` nhưng không có `agent-browser`:** [catalog](../../scripts/tools/catalog.json) yêu cầu năng lực `browser` cho `webapp-audit`, còn skill `agent-browser` yêu cầu chính CLI. Trường hợp đầu có thể dùng Playwright; trường hợp sau không được báo đã kiểm CLI bằng một công cụ khác.

## 2. Ngoài danh sách ban đầu: công cụ nào giải quyết được việc còn thiếu?

Các lựa chọn dưới đây nằm ngoài bảng tám nhóm ban đầu của người dùng, không nhất thiết là CLI độc lập. **Thay thế** nghĩa là chọn một trong hai cho cùng đầu việc. **Bổ trợ** nghĩa là tạo bằng chứng mà công cụ cũ không tạo ra. **Thử riêng** nghĩa là cần đo lợi ích hoặc xem xét quyền truy cập trước. Đây là phân loại theo tài liệu tác giả, chưa phải kết quả benchmark hay xác minh D21.

### 1 · Truy vấn dữ liệu: khi một bộ lọc `jq` không còn đủ

| Công cụ | Vai trò | Ví dụ quyết định |
| --- | --- | --- |
| [Miller (`mlr`)](https://miller.readthedocs.io/en/latest/) | Thay chuỗi lệnh xử lý CSV/TSV/JSONL | Chuyển bảng CSV có ô chứa dấu phẩy thành JSONL hoặc chọn cột theo tên. Nếu đã có JSON và chỉ cần một trường, giữ `jq`. |
| [DuckDB](https://duckdb.org/docs/stable/data/overview) | Bổ trợ khi cần SQL trên nhiều file CSV, JSON hoặc Parquet | Nối kế hoạch eval với kết quả bằng khóa `(skill, ca, nhánh, lần lặp)` để tìm lượt thiếu. Không thực thi SQL lấy thẳng từ tài liệu; [DuckDB có khả năng truy cập tài nguyên ngoài](https://duckdb.org/docs/stable/operations_manual/securing_duckdb/overview). |

### 2 · Runtime, lint và kiểm kiểu: ba lớp riêng

| Công cụ | Vai trò | Khi nên chọn |
| --- | --- | --- |
| [mise](https://mise.jdx.dev/) | Bổ trợ `uv` cho repo đa ngôn ngữ | Khi cần đúng tổ hợp Node, Python và công cụ build giữa máy dev với CI. Không thêm nếu repo đã quản lý phiên bản ổn định. [Một số lệnh tự tin cậy cấu hình](https://mise.jdx.dev/cli/trust.html); đọc cấu hình trước khi chạy trong repo lạ. |
| [Ruff](https://docs.astral.sh/ruff/linter/) | Bổ trợ Python, có thể thay nhiều linter nếu project chọn | Phản hồi nhanh về import, lỗi tĩnh và format. Bắt đầu ở chế độ báo lỗi, không tự sửa hàng loạt hay đổi quy ước lint. |
| [Pyright](https://github.com/microsoft/pyright) hoặc [ty](https://github.com/astral-sh/ty) | Hai lựa chọn thay thế nhau cho kiểm kiểu Python | Ưu tiên checker trùng CI. Không chạy cả hai mặc định; chẩn đoán kiểu không thay unit test. |

### 3 · Điều hướng code không nhất thiết cần graph toàn repo

| Công cụ | Vai trò | Giới hạn quyết định |
| --- | --- | --- |
| [Universal Ctags](https://docs.ctags.io/en/latest/man/ctags.1.html) | Thay tra cứu thủ công khi thiếu language server | Lập chỉ mục tên và vị trí định nghĩa cho nhiều ngôn ngữ. Phải làm mới sau khi code đổi; không dùng danh sách tag để chứng minh đã tìm đủ tham chiếu. |
| [Serena](https://github.com/oraios/serena) | Thử riêng nếu agent thiếu công cụ làm việc theo symbol | Cung cấp truy xuất và chỉnh sửa qua MCP. Không trả thêm chi phí tích hợp và quyền sửa khi agent đã có LSP phù hợp. |
| [dependency-cruiser](https://github.com/sverweij/dependency-cruiser) | Bổ trợ kiểm cấu trúc JS/TS | Khi cần áp quy tắc như “module A không được import B” hoặc phát hiện chu trình lặp lại trong CI. Khác với graph chỉ dùng để giải thích kiến trúc. |

### 4 · Web: tách thao tác, accessibility và hiệu năng

| Công cụ | Vai trò | Giới hạn quyết định |
| --- | --- | --- |
| [axe-core qua Playwright](https://playwright.dev/docs/accessibility-testing) | Bổ trợ test giao diện đã có | Chạy trên từng trạng thái sau thao tác, tìm lỗi accessibility tự động phát hiện được. Vẫn cần thử bàn phím, focus và đọc nội dung; không kết luận đạt toàn bộ WCAG. |
| [Lighthouse](https://developer.chrome.com/docs/lighthouse/overview) | Bổ trợ đo hiệu năng và audit trang | Dùng khi cần so cùng route, thiết bị và điều kiện chạy. Điểm một lần tải không chứng minh luồng đặt hàng hoạt động. |
| [Chrome DevTools MCP](https://github.com/ChromeDevTools/chrome-devtools-mcp/blob/main/docs/configuration.md) | Thử riêng khi cần phân tích sâu performance trace | Mặc định có thể gửi URL từ trace tới CrUX; thống kê sử dụng là kênh khác. Kiểm riêng `performance-crux`, `usage-statistics` và profile cô lập. Không nối vào phiên người dùng để kiểm trang thử. |

### 5 · Bảo mật: chọn theo hiện vật cần kiểm

| Công cụ | Vai trò | Giới hạn quyết định |
| --- | --- | --- |
| [OSV-Scanner](https://github.com/google/osv-scanner) | Thay phần kiểm dependency của Trivy khi trọng tâm là lockfile được hỗ trợ | [Chế độ offline](https://google.github.io/osv-scanner/usage/offline-mode/) cần DB local. Không tự gửi danh sách package riêng lên dịch vụ ngoài. Không thay quét secret. |
| [Syft](https://github.com/anchore/syft) + [Grype](https://github.com/anchore/grype) | Thay luồng quét trực tiếp khi cần lưu danh mục thành phần (SBOM) | Syft tạo SBOM; Grype kiểm SBOM với dữ liệu lỗ hổng. Có thể kiểm lại cùng image khi DB đổi mà không lập lại danh mục. Kiểm xem các binary chép tay có thực sự xuất hiện trong SBOM; không giả định scanner thấy đủ bảy CLI. |
| [zizmor](https://docs.zizmor.sh/) | Bổ trợ actionlint khi cần kiểm bảo mật CI | Dùng cho GitHub Actions, chẳng hạn rà quyền và nguồn Action. [Offline](https://docs.zizmor.sh/usage/) bỏ qua kiểm tra cần API; ghi rõ phần thiếu, không tự cấp token. |

### 6 · Chất lượng: phân biệt ngôn ngữ file với hệ thống sử dụng nó

| Công cụ | Vai trò | Giới hạn quyết định |
| --- | --- | --- |
| [Hadolint](https://github.com/hadolint/hadolint) | Bổ trợ ShellCheck cho Dockerfile | Có ích nếu thường xuyên đổi layer, lệnh cài hoặc user trong container. [Script build của repo](../../scripts/skill-evaluation/build-image.sh) truyền Dockerfile qua stdin; chỉ tìm file tên `Dockerfile` sẽ bỏ sót nó. |
| [yamllint](https://yamllint.readthedocs.io/en/stable/) | Bổ trợ `yq` | Tìm lỗi cú pháp, key trùng và vấn đề thụt dòng. Không thay kiểm schema hay ngữ nghĩa workflow của actionlint. |
| [markdownlint-cli](https://github.com/igorshubovych/markdownlint-cli) và [lychee](https://github.com/lycheeverse/lychee) | Bổ trợ cho tài liệu | Một công cụ kiểm cấu trúc Markdown, một công cụ kiểm liên kết. Repo đã có [kiểm link tương đối](../../scripts/check-doc-links.sh); chỉ thêm lychee nếu thực sự cần kiểm URL ngoài và đã cho phép truy cập các đích đó. |

### 7 · Research: lấy nội dung từ đúng loại nguồn

| Đầu vào | Công cụ bổ trợ | Điều phải giữ lại |
| --- | --- | --- |
| HTML đã được phép đọc | [Trafilatura](https://trafilatura.readthedocs.io/en/latest/corefunctions.html) | Tách phần bài viết khỏi menu; có lựa chọn ưu tiên độ chính xác hoặc độ bao phủ. Giữ URL, ngày và HTML gốc để kiểm bảng, chú thích, câu phủ định. Không thay browser nếu nội dung chỉ xuất hiện sau tương tác. |
| DOCX, PPTX, XLSX và PDF hỗn hợp | [MarkItDown](https://github.com/microsoft/markitdown/blob/main/packages/markitdown/README.md) | Ưu tiên API chỉ nhận file local khi đó là phạm vi được giao. Markdown giúp tìm đoạn, không thay trang, slide hoặc ô gốc. [Plugin OCR](https://github.com/microsoft/markitdown/blob/main/packages/markitdown-ocr/README.md) dùng model thị giác; phải kiểm nơi ảnh được gửi. |
| PDF scan | [OCRmyPDF với Tesseract](https://ocrmypdf.readthedocs.io/en/latest/introduction.html) | Tạo lớp chữ trên bản sao khi `pdftotext` không lấy được nội dung. Kiểm thủ công dấu tiếng Việt, số thập phân, đơn vị và ký hiệu toán trước khi trích. Không chạy OCR lại chỉ vì tài liệu dài. |

### 8 · Context: chọn nội dung trước, đo sau, rồi mới nghĩ tới nén

| Công cụ | Vai trò | Giới hạn quyết định |
| --- | --- | --- |
| [Repo map của Aider](https://aider.chat/docs/repomap.html) | Tận dụng nếu đã dùng Aider | Chọn các định nghĩa và quan hệ quan trọng theo ngân sách token. Đây là tính năng của agent, không phải lý do đổi agent chỉ để có bản đồ. |
| [Repomix](https://repomix.com/guide/faq) | Thay chép thủ công khi phải bàn giao code cho model không đọc được repo | Chọn danh sách file cho phép trước. `--compress` giữ cấu trúc và bỏ chi tiết triển khai; không dùng bản rút gọn để kết luận logic đúng. Kiểm secret trước khi chuyển dữ liệu. |
| [tiktoken](https://github.com/openai/tiktoken) | Bổ trợ đo độ dài đầu vào, không nén | Dùng đúng encoding của model nếu có. Đếm text đã chọn không đo toàn bộ chi phí phiên, tool schema, cache hoặc lần đọc lại. Ưu tiên usage thật của runner khi có. |

### Ba nhu cầu dễ bỏ sót khi trang bị cho agent

- **Làm việc trên nhiều thay đổi:** [Git worktree](https://git-scm.com/docs/git-worktree) đã có trong Git. Dùng để tách cây làm việc khi được cho phép, không phải sandbox: các cây vẫn thuộc cùng repository. Không dùng thay môi trường eval cô lập.
- **Đọc trạng thái PR/CI:** [GitHub CLI (`gh`)](https://cli.github.com/manual/gh_pr_view) trả được đúng các trường JSON cần đọc. Chỉ cần khi nhiệm vụ phụ thuộc dữ liệu trên GitHub, không cần để review diff local hay viết nháp PR. Quyền đọc không bao gồm quyền đăng bình luận hoặc merge.
- **So tốc độ một lệnh:** [hyperfine](https://github.com/sharkdp/hyperfine) hỗ trợ chạy lặp và warmup. Dùng cùng tập file, xác nhận cùng kết quả trước khi đo. Không chạy lặp lệnh có tác dụng phụ; thời gian CLI không phải thời gian hoàn thành của agent.

## 3. Bằng chứng về hiệu quả đối với agent

**Tốc độ của binary, số token trả về và tỷ lệ giải đúng là ba phép đo khác nhau.** Các nghiên cứu dưới đây có đối chứng trong phạm vi của chúng. Mỗi dòng là kết quả từ một nhóm tác giả, chưa lặp lại trên runner của Foundation.

| Nguồn và phạm vi | Kết quả tác giả báo cáo | Có thể suy ra gì khi chọn công cụ? |
| --- | --- | --- |
| [SWE-agent, bảng 3](https://arxiv.org/pdf/2405.15793), 2024, GPT-4 Turbo, 300 bài SWE-bench Lite | Tỷ lệ giải đúng: trả kết quả tìm kiếm dạng tổng hợp **18,0%**; duyệt từng kết quả **12,0%**; không có giao diện tìm kiếm chuyên biệt **15,7%** | Cách trả kết quả có thể quan trọng hơn việc có thêm lệnh. Đây không phải benchmark `rg` với `grep`. |
| [Xu, nghiên cứu sơ bộ về LSP](https://arxiv.org/abs/2608.13568), 2026, Python và TypeScript, ba model Claude | Khi đề đã nêu tên symbol, dùng LSP tốn thêm **6–118%** token trong thử nghiệm định vị. Với tìm tham chiếu, độ chính xác được cải thiện nhưng không bảo đảm tìm đủ. | Dùng LSP cho câu hỏi về danh tính symbol, không quảng bá nó như cách luôn giảm token. |
| [Code graphs và embeddings, bản sửa 11/12/2026](https://arxiv.org/abs/2610.33958), chín model nhỏ, 500 bài SWE-bench | Bảy model tăng **6–10 điểm phần trăm** độ chính xác ở mức hàm khi có bộ công cụ. Tác giả quy phần lớn lợi ích cho tìm bằng embedding, graph đóng góp ít. | Không gán lợi ích của cả bộ cho Graphify. Đây là định vị hàm, không phải kiểm bản vá và cũng không phải thử Graphify. |
| [The Complexity Trap](https://arxiv.org/abs/2508.21433), 2025, SWE-agent trên SWE-bench Verified | Ẩn kết quả công cụ cũ giảm khoảng một nửa chi phí so với giữ toàn bộ lịch sử, với tỷ lệ giải tương đương hoặc đôi khi nhỉnh hơn tóm tắt bằng LLM. | Nên thử giới hạn lịch sử trước khi thêm proxy. Ẩn quan sát cũ khác với sửa nội dung log vừa nhận. |

### RTK và Headroom: đã có phép đo bên ngoài, chưa có kết luận cho repo

[Báo cáo R5](context-compression.md) nêu đúng khoảng trống **ở Foundation**. Không nên mở rộng thành “chưa ai đo”. Hai nguồn công khai cho thấy lý do chưa bật mặc định:

- [Dasein, 04/07/2026](https://github.com/daseinlabs/code-compression-bench), Claude Code với Sonnet 4.6, 100 bài SWE-bench Verified: không nén giải **57** bài với **147,30 USD**; RTK **54** bài với **165,77 USD**; Headroom **58** bài với **212,14 USD**. Thêm một bài đúng không đồng nghĩa chi phí trên mỗi bài đúng giảm. Đây là giá tính theo bảng giá của nhóm, không phải hóa đơn của repo.
- [Kontext, tháng 11/2026](https://kontext.security/blog/token-saving-tools-benchmark), 22 bài lập trình, năm lần mỗi cấu hình. Với Codex GPT-6.1 Sol chạy liên tục, thay đổi chi phí của RTK là **−2,4%** (khoảng 95%: −11,1% đến +6,2%), Headroom **−6,1%** (−17,5% đến +4,4%). Cả hai khoảng đều chứa 0. Với Claude Code trong cùng chế độ, Headroom tăng **7,7%** chi phí; tác giả ghi nhận tăng ghi cache. Nhóm dùng RTK 0.51 và Headroom 0.40.0, khác các bản R5 khảo sát.

Không gộp hai bộ số: khác model, tập việc và cách tính chi phí. Kết quả chưa đủ để nói công cụ nén luôn có hại, cũng không chứng minh chúng có lợi cho chấm eval. Khi phải giữ trích dẫn nguyên văn hoặc xác định thứ tự thao tác, luôn giữ log gốc.

## 4. Chi tiết kỹ thuật quyết định có nên cài

### 1 · Tìm đúng tập file trước khi so tốc độ

[Git grep](https://git-scm.com/docs/git-grep) mặc định tìm trong file được theo dõi. [ripgrep](https://github.com/BurntSushi/ripgrep) và [fd](https://github.com/sharkdp/fd) thường bỏ qua file ẩn và file bị ignore; `rg` còn lọc file nhị phân. Hai lệnh quét khác số file không phải phép so tốc độ công bằng. Nếu cần kiểm file cấu hình ẩn, chỉ mở rộng đúng thư mục được phép. `fd --exec` có thể chạy lệnh khác nên không còn là thao tác chỉ đọc.

[jq](https://jqlang.org/manual/) hữu ích với trace: giữ ID, thời điểm, trạng thái và lỗi thay vì lấy riêng dòng cuối. Với `-e`, mã thoát phụ thuộc **giá trị cuối**; không dùng thành công của event cuối để kết luận mọi event đều đạt. Với [yq của Mike Farah](https://mikefarah.gitbook.io/yq), chế độ [in-place](https://mikefarah.gitbook.io/yq/commands/evaluate) ghi file và không bảo đảm giữ mọi comment hay khoảng trắng. Khi chỉ đọc, tránh `-i`; có thể giới hạn [đọc biến môi trường](https://mikefarah.gitbook.io/yq/operators/env-variable-operators) và [nạp file khác](https://mikefarah.gitbook.io/yq/operators/load). Không suy từ “lọc local” sang “mọi cách gọi đều không ghi hoặc không có tác dụng phụ”.

### 2 · Cô lập dependency không phải sandbox

[uv tool](https://docs.astral.sh/uv/concepts/tools/) dùng môi trường riêng, nhưng chương trình chạy vẫn có quyền của tiến trình. [uv không tương thích tuyệt đối với pip](https://docs.astral.sh/uv/pip/compatibility/). `uv run` có thể tự cập nhật môi trường và lockfile; [`--locked` và `--frozen`](https://docs.astral.sh/uv/concepts/projects/sync/) khác nhau ở kiểm tra độ mới. Giữ workflow của repo. Khi tải từ PyPI, [linehaul của uv 0.13.13](https://github.com/astral-sh/uv/blob/0.13.13/crates/uv-client/src/linehaul.rs) có thể gửi thông tin Python, hệ điều hành, CPU và CI trong User-Agent. D28 yêu cầu báo trước, không coi đó là thống kê sử dụng độc lập.

[ast-grep](https://ast-grep.github.io/guide/pattern-syntax.html) tìm theo cấu trúc, kể cả biểu thức lồng nhau. Dùng nó để liệt kê ứng viên, không mặc nhiên đổi mọi hàm trùng tên ở các module khác nhau. Khi cần biết hai lời gọi có cùng đích không, đối chiếu bằng LSP và test.

### 3 · LSP và Graphify trả lời hai câu hỏi khác nhau

[LSP Find References](https://github.com/microsoft/language-server-protocol/blob/gh-pages/_specifications/lsp/3.17/language/references.md) nhận vị trí symbol trong tài liệu. Cần language server đúng ngôn ngữ, workspace và dependency. Với graph, hỏi về chuỗi phụ thuộc hoặc cụm module; kiểm lại index sau đổi nhánh. Không dùng graph cũ làm bằng chứng rằng không có caller.

[Graphify trên PyPI](https://pypi.org/project/graphifyy/0.9.127/) có tên gói `graphifyy`. Tách phân tích code local khỏi xử lý ngữ nghĩa tài liệu qua provider. [Mã query log v0.9.127](https://github.com/Graphify-Labs/graphify/blob/v0.9.127/graphify/querylog.py) ghi opt-in; [R4](tool-privacy-and-telemetry.md) phát hiện mô tả phân phối không nhất quán. Nếu thử, giới hạn ở code, tắt backend ngoài và query log, kiểm hành vi của đúng wheel. Lợi ích phải bù chi phí dựng và làm mới index.

### 4 · Kiểm browser có thực sự chạy và quan sát được không

[Playwright](https://playwright.dev/docs/browsers) cần browser binary tương thích với từng phiên bản. [Trace Viewer](https://playwright.dev/docs/trace-viewer) cho phép đối chiếu thao tác với DOM, console và request; [trạng thái đăng nhập](https://playwright.dev/docs/auth) có thể chứa cookie và header nhạy cảm. Dùng profile thử riêng, không công bố trace thô. Nếu chỉ thiếu giao diện CLI cho agent, [Playwright CLI](https://github.com/microsoft/playwright-cli) là ứng viên khác; tuyên bố tiết kiệm token của nhà phát triển chưa phải so sánh độc lập với `agent-browser`.

Với `agent-browser`, ghim cả CLI và Chrome. [Source v0.45.0](https://github.com/vercel-labs/agent-browser/blob/v0.45.0/cli/src/native/actions.rs#L3742-L3774) và [phép đo D26](agent-browser-telemetry.md) cho thấy cần `AGENT_BROWSER_NO_VERSION_CHECK=1` **từ lúc daemon khởi động**. Tắt kiểm phiên bản không tắt mọi kết nối nền. Với trang đổi DOM, lấy snapshot mới trước khi dùng ref tiếp theo.

### 5 · Tách ba loại kiểm tra bảo mật

| Câu hỏi | Công cụ và giới hạn cần ghi vào kết quả |
| --- | --- |
| Có secret trong phần nào? | [Gitleaks](https://github.com/gitleaks/gitleaks): `git` đọc patch lịch sử, `dir` xét file, `stdin` xét dữ liệu truyền vào. Một chế độ không thay cả ba. Che giá trị trong stdout/log và kiểm riêng file báo cáo trước khi chia sẻ. |
| Mã có vi phạm rule đã chọn? | [Semgrep](https://semgrep.dev/docs/metrics): dùng rule local đã rà, `--metrics=off` và [tắt kiểm phiên bản](https://semgrep.dev/docs/cli-reference) bằng `--disable-version-check`. Không lấy kết quả của một bộ rule hẹp làm chứng nhận an toàn chung. |
| Dependency hoặc image có CVE đã biết? | [Trivy 0.77.0](https://github.com/aquasecurity/trivy/blob/v0.77.0/docs/guide/advanced/air-gap.md): `--disable-telemetry` và `--skip-version-check` khác `--offline-scan`. Chuẩn bị [DB và checks](https://github.com/aquasecurity/trivy/blob/v0.77.0/docs/guide/configuration/db.md) trước; ghi ngày dữ liệu, nguồn image và phần không kiểm được. Thiếu DB không phải “0 CVE”. |

**Vì sao cần kiểm nguồn phát hành:** [advisory của Aqua](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23) ghi nhận Trivy v0.69.4 và nhiều tag Action bị xâm phạm ngày 19/03/2026. Đây không phải kết luận về v0.77.0. Chỉ so checksum lấy cùng lúc từ một kênh không xác minh được ai phát hành. Ưu tiên digest đã rà, provenance khi có và [commit SHA đầy đủ cho GitHub Actions](https://docs.github.com/en/actions/reference/security/secure-use).

### 6 · Kiểm chất lượng trước khi tự động hóa hook

[Git diff --check](https://git-scm.com/docs/git-diff) phát hiện một số lỗi khoảng trắng và dấu xung đột, không thay kiểm cú pháp. [ShellCheck](https://github.com/koalaman/shellcheck) phân tích shell; [actionlint](https://github.com/rhysd/actionlint/blob/main/docs/usage.md) có thể gọi ShellCheck và Pyflakes bên ngoài. Cùng workflow nhưng khác công cụ có sẵn có thể cho kết quả khác. Ghi cả linter phụ khi so local với CI.

[pre-commit](https://pre-commit.com/) có thể tải, dựng môi trường và chạy hook ngay lần đầu. Cài CLI, cho phép chạy code của hook và sửa cấu hình Git là ba quyết định riêng. Không tự đăng ký hook vì phát hiện file cấu hình.

### 7 · Phân biệt đọc nguồn, kiểm văn bản và xuất bản

- **Đọc:** [Poppler `pdftotext`](https://manpages.debian.org/bookworm/poppler-utils/pdftotext.1.en.html) chọn được khoảng trang và giữ bố cục ở mức gần đúng. Đối chiếu bảng với trang gốc; PDF scan không có lớp chữ cần OCR hoặc công cụ đọc ảnh.
- **Kiểm văn phong:** [Vale](https://vale.sh/docs/cli) chỉ hữu ích khi có style phù hợp ngôn ngữ. `sync` có thể tải tài nguyên. Không mặc định áp rule tiếng Anh cho báo cáo tiếng Việt.
- **Xuất bản:** [Pandoc](https://pandoc.org/MANUAL.html) chuyển định dạng; `--sandbox` không giới hạn I/O của filter hoặc bước tạo PDF. [Typst](https://typst.app/open-source/) phù hợp khi cần kiểm soát bố cục; [package `preview`](https://github.com/typst/packages) có thể tải và tạo cache lần đầu. Chưa có phép đo ở đây để nói Typst luôn nhanh hơn LaTeX.
- **Sơ đồ:** [Mermaid CLI](https://github.com/mermaid-js/mermaid-cli) xuất SVG/PNG/PDF. Kiểm dependency [Puppeteer và browser tải kèm](https://pptr.dev/guides/installation) trước khi thêm chỉ để xem Markdown.

### 8 · Đo cả chi phí đọc lại và rủi ro lưu dữ liệu

[RTK 1.3.0](https://github.com/rtk-ai/rtk/blob/v1.3.0/docs/TELEMETRY.md) mô tả telemetry opt-in nhưng có tracking DB cục bộ. [Headroom 0.45.0](https://github.com/headroomlabs-ai/headroom/blob/v0.45.0/headroom/telemetry/beacon.py) phân biệt thống kê nội bộ với beacon gửi ra ngoài mặc định bật. Không gửi transcript thật qua proxy để thử. Nếu đánh giá, dùng dữ liệu giả hoặc đã khử nhạy cảm, tách riêng từng công cụ và áp dụng [phép đo R5](context-compression.md).

## 5. Áp dụng vào Foundation và quyết định tiếp theo

**Hiện trạng:** [catalog](../../scripts/tools/catalog.json) có `essential` (`rg`, `fd`, `jq`, `uv`), `engineering` (`ast-grep`, `gitleaks`) và `web` (`agent-browser`). Cả bảy vẫn có trạng thái riêng tư `unknown`, không phải danh sách cài managed. Theo [D21, D26, D28](../openspecs/prompt-base-lessons/proposal.md#decisions), cần bằng chứng cho đúng phiên bản, nền tảng và cách gọi. Không thay đổi PATH, profile, hook hay MCP chỉ vì đề xuất này.

**Bằng chứng local, không phải benchmark:** trong lần dựng [image eval riêng](../guides/skill-evaluation.md#a2-chạy-bằng-docker-và-aicli) trên Linux amd64, bảy CLI khớp phiên bản catalog. Chrome for Testing 159.0.8154.59 đã mở trang loopback, click và đọc được trạng thái mới khi container không có mạng ngoài. Image `no-browser` không có CLI này. Kiểm tra đó chứng minh công cụ chạy được trong môi trường thử, không chứng minh không có lần thử gửi dữ liệu, giảm token hay tăng tỷ lệ làm đúng.

**Đề xuất đo trước khi thêm tool:**

1. Chọn công việc có đáp án kiểm được: tìm đủ caller kể cả tên trùng; phát hiện lỗi shell trong workflow; xác nhận lỗi giao diện sau khi DOM đổi; tìm đúng lỗi đầu tiên giữa log lặp. Khóa file, đáp án và phạm vi cho phép trước khi chạy.
2. So nhánh công cụ hiện có với nhánh chỉ thêm **một năng lực**. Cùng model, quyền, fixture, ngân sách và cache ban đầu; tách lần đầu với lần đã có cache. Ghi agent có thực sự dùng tool hay không. Lặp tối thiểu ba lần cho ca rủi ro cao để thăm dò, chưa coi là đủ cho kết luận thống kê.
3. Báo số việc đúng/tổng, lỗi nghiêm trọng bị bỏ sót, thời gian, số lần gọi, token kể cả đọc lại, chi phí có tính cache và công dựng môi trường. Chỉ tính chi phí mỗi việc đúng khi có ít nhất một việc đúng. Thiếu điều kiện chạy ghi `BLOCKED`, không tính thành công.
4. Chỉ đề xuất mở rộng mặc định nếu cải thiện chất lượng hoặc giữ chất lượng và giảm chi phí thực, không làm mất bằng chứng bắt buộc và đáp ứng điều kiện riêng tư. Nếu lợi ích chỉ xuất hiện khi làm một loại việc, giữ tool theo project hoặc profile đó.

**Phạm vi nguồn và khoảng trống:** đã đọc các mục được dẫn trực tiếp trong tài liệu upstream, mã nguồn theo tag, báo cáo thực nghiệm và tài liệu nội bộ. Không dùng kết quả tìm kiếm đơn thuần làm bằng chứng. Bản `prompt_base` tại `e5c90d4` không truy cập lại được trong lượt này; đối chiếu danh sách cũ qua [khảo sát R4](developer-tools.md), không khẳng định đó là trạng thái mới nhất. Tài liệu không có tag có thể đổi. Chưa rà toàn bộ advisory, chưa đo lại telemetry trên nhiều nền tảng, chưa chạy đối chứng agent mới. Các kết quả từ một benchmark chỉ có giá trị trong cấu hình được nêu.

## 6. Đánh giá lại: tool nào cần cài theo chức năng (bổ sung 2026-12-16)

Đánh giá này dựa trên mục 1–5 và phần đối chiếu ở mục 7. **Mặc định** nghĩa là toolset nên có trên mọi máy cài Foundation; **khi cần** nghĩa là chỉ cài theo pack, profile hoặc project dùng nó; **thử riêng** nghĩa là chưa cài cho tới khi đo lợi ích và kiểm quyền riêng tư theo D21, D26, D28. Đây là đề xuất, không tự đổi [catalog](../../scripts/tools/catalog.json). "Dòng N" là cột # của bảng ở mục 7.

| Chức năng | Mặc định | Khi cần | Thử riêng hoặc không cài | Lý do chính |
| --- | --- | --- | --- | --- |
| Tìm nội dung, tìm file | `rg`, `fd` (giữ như toolset `essential`) | — | XERJ; index kiểu Cursor Instant Grep | `rg` nhanh hơn GNU grep rõ rệt trên cây lớn, khoảng cách hẹp lại khi kết quả nhiều (mục 7, dòng 1–4). Index chỉ đáng khi repo rất lớn; XERJ còn mới, cài bằng `curl \| sh` và có máy chủ riêng (dòng 21). |
| Lọc dữ liệu có cấu trúc | `jq` | `yq` (bản Go) khi project có nhiều YAML; Miller, DuckDB khi phải nối nhiều bảng | — | Lấy đúng trường thay vì đọc cả file. `yq -i` ghi file (mục 4.1). |
| Môi trường Python | `uv` | — | — | Thay `venv` và `pip` cho skill cần Python. **Cần cấu hình riêng:** uv không đọc `pip.conf` hay `PIP_INDEX_URL` (dòng 8). Máy dùng mirror nội bộ qua `pip.conf` phải đặt `UV_INDEX_URL` hoặc `uv.toml`, nếu không uv sẽ lấy gói từ PyPI công khai. Linehaul gửi thông tin máy trong User-Agent (mục 4.2). |
| Sửa code theo cú pháp | — | `ast-grep` (toolset `engineering`) | — | Benchmark của Codemod cho thấy nhanh và ít bộ nhớ, nhưng Codemod tài trợ ast-grep và corpus là file sinh tự động (dòng 9). Đủ để giữ trong `engineering`, chưa đủ để đưa vào mặc định. |
| Hiểu codebase lớn | — | LSP của ngôn ngữ (đi kèm toolchain hoặc IDE) | Graphify, Serena, XERJ | LSP trả lời câu hỏi về symbol trên code hiện hành; graph và index phải làm mới và có rủi ro dữ liệu (mục 4.3). |
| Quét secret | — | `gitleaks` (toolset `engineering`) | Betterleaks; TruffleHog | Gitleaks quét local, nhưng dự án đã **feature-complete, chỉ còn vá bảo mật** (dòng 10). Betterleaks là bản kế nhiệm tương thích cấu hình, nhưng cần kiểm validation có gọi mạng không trước khi thay (dòng 11). TruffleHog xác minh secret bằng API ngoài nếu không có `--no-verification` (dòng 12). |
| SAST, CVE | — | Semgrep (`--metrics=off`, `--disable-version-check`), Trivy (`--disable-telemetry`, `--skip-version-check`, DB chuẩn bị trước) khi project hoặc CI đã dùng | — | Nặng hơn và cần rule hoặc DB riêng; Trivy từng có bản phát hành bị xâm phạm (mục 4.5). |
| Lint shell và CI | — | **ShellCheck**: ứng viên để thêm vào `engineering`; actionlint khi project có workflow (đo ở mục 8) | pre-commit (chỉ khi repo đã dùng) | Hợp với repo có nhiều Bash và workflow như repo này; chưa đo trên repo. `actionlint -shellcheck= -pyflakes=` tắt linter phụ và chạy nhanh hơn (dòng 14). pre-commit tải và chạy hook từ ngoài ngay lần đầu (mục 4.6). |
| Web | — | `agent-browser` (toolset `web`) cho skill cần đúng CLI; Playwright khi project đã có | Chrome DevTools MCP | Đặt `AGENT_BROWSER_NO_VERSION_CHECK=1` từ lúc daemon chạy (D26). Báo cáo bổ sung mô tả sai kiến trúc và tính năng (dòng 15). |
| Đọc và xuất tài liệu | — | `pdftotext` khi đọc PDF; Pandoc, Typst, Vale khi profile viết báo cáo | Mermaid CLI | Mermaid CLI kéo theo Puppeteer và browser (mục 4.7). Vale cần style hợp ngôn ngữ. |
| Quản lý context | — | Clearing, compaction, memory của Claude API **khi tự viết agent** trên API (không phải tool để cài) | RTK, Headroom | Cookbook cho thấy ba cơ chế giảm đỉnh context khoảng một nửa trong một bản demo (dòng 16–19). Nén đầu ra chưa có lợi ích ròng (mục 3); Headroom gửi beacon mặc định (dòng 20). |
| Tìm và cài skill | — | — | `npx skills add`, `find-skills` | Chọn skill theo lượt cài và sao, cài toàn cục (dòng 22): trái P2 (kiểm tên, nguồn, giấy phép, ghim bản, cài cô lập). Foundation đã có `skill-discovery`. |

**Đề xuất thay đổi catalog, chờ người duy trì quyết định:**

1. Giữ nguyên `essential` (`rg`, `fd`, `jq`, `uv`). Thêm vào ghi chú của `uv`: phải đặt `UV_INDEX_URL` hoặc `uv.toml` trên máy dùng mirror qua `pip.conf`.
2. Đã đo ShellCheck và actionlint (mục 8). ShellCheck đã thêm vào `engineering` (người duy trì duyệt 2026-12-16, xem mục 9); actionlint giữ ở "khi cần".
3. Giữ `gitleaks` 8.30.1. Mở một mục theo dõi Betterleaks: kiểm repo chính thức, giấy phép, phiên bản, validation có gọi mạng mặc định không, rồi mới so với gitleaks.
4. Không thêm tool nén context, chỉ mục hay MCP vào toolset nào.

## 7. Đối chiếu báo cáo bổ sung (2026-12-16)

Người duy trì cung cấp một báo cáo do AI khác viết ("Kiến trúc bộ công cụ và chức năng thiết yếu cho môi trường thi hành của AI Agent"). Bảng dưới đối chiếu từng ý chính với nguồn gốc, đọc ngày 2026-12-16. **Khớp** là nguồn gốc nói đúng như vậy; **khớp một phần** là đúng hướng nhưng số hoặc điều kiện khác; **sai** là nguồn gốc nói khác; **chưa kiểm** là không đọc được nguồn gốc trong lượt này và không dùng làm căn cứ.

| # | Ý trong báo cáo | Nguồn gốc đã đọc | Kết luận |
| --- | --- | --- | --- |
| 1 | `rg` 0,082 s, GNU grep 0,671 s trên Linux kernel | [README ripgrep](https://github.com/BurntSushi/ripgrep): `rg` 0,082 s khi tôn trọng `.gitignore`; GNU grep 0,674 s chỉ có ở bảng dùng whitelist `.c`/`.h`, nơi `rg` 0,063 s. Máy i9-12900K, không ghi ngày | Khớp một phần: ghép số từ hai bảng |
| 2 | 13,5 GB: `rg` 1,664 s, grep 9,484 s | Cùng README: file khoảng 13 GB; đó là số khi thêm `-n`, không có `-n` là 1,042 s và 6,577 s | Khớp |
| 3 | Trong 10 phút, `rg` làm 500 lượt tìm, grep 2 lượt | Không tìm thấy nguồn. Chênh lệch 3–13 lần không thể cho 250 lần số lượt | Sai, bỏ |
| 4 | Khoảng cách hẹp lại khi nhiều kết quả | README: 83 triệu dòng khớp, `rg` 6,948 s và GNU grep 15,217 s (2,19 lần) | Khớp |
| 5 | Cursor Instant Grep 0,013 s; repo trên 1 triệu file làm `rg` quá 15 s | Cursor tự báo 16,8 s với `rg` và 13 ms với index cục bộ trên repo của họ ([tổng hợp](https://www.zenml.io/llmops-database/fast-regex-search-indexing-for-ai-agent-tool-performance)); chỉ có trong Cursor. Ngưỡng 1 triệu file chưa kiểm | Khớp một phần, số tự báo |
| 6 | `fd` nhanh 2,37 lần; cần `-H` để thấy file ẩn | [README fd](https://github.com/sharkdp/fd): bỏ file ẩn **và** file trong `.gitignore` mặc định; `-H` chỉ mở file ẩn, `-I` mở file bị ignore, `-u` mở cả hai. Benchmark của tác giả: 13–23 lần trên khoảng 4 triệu file, cùng 546 kết quả. Số của blog DEV chưa kiểm | Khớp một phần: `.env` thường bị ignore nên cần `-HI` hoặc `-u`, không chỉ `-H` |
| 7 | uv nhanh 12–53 lần (DZone, Pynions) | [BENCHMARKS.md](https://github.com/astral-sh/uv/blob/main/BENCHMARKS.md) chỉ có biểu đồ trên Trio, macOS, không có tỉ lệ bằng chữ. Hai bài kia chưa đọc | Chưa kiểm, không dùng số |
| 8 | uv không đọc `pip.conf`, `PIP_INDEX_URL` | [Tài liệu uv](https://docs.astral.sh/uv/pip/compatibility/): đúng; uv dùng `UV_INDEX_URL`, `uv.toml` hoặc `[tool.uv.pip]` | Khớp |
| 9 | ast-grep 42–44 ms, 11 MB; Semgrep 13 s, 327 MB; tiết kiệm 96% RAM | [codemod/benchmark](https://github.com/codemod/benchmark): bảng khớp (43, 41, 44 ms; 10–11 MB; Semgrep 13.111 ms, 327 MB khi viết lại). 500 file JS/TS sinh tự động, Apple Silicon, trung vị 3 lần. **Codemod tài trợ ast-grep**; biểu đồ tổng kết khác bảng. Ví dụ 212 và 166 kết quả trên Medium chưa kiểm | Khớp số, có xung đột lợi ích |
| 10 | gitleaks hơn 150 rule, entropy, không gọi mạng | [README gitleaks](https://github.com/gitleaks/gitleaks): ba chế độ `git`, `dir`, `stdin`; có entropy; không nêu số rule và không nói gì về gọi mạng. Mới: "Gitleaks is feature complete… Future releases will be security patches only" | Khớp một phần; số rule chưa kiểm |
| 11 | Betterleaks là bản kế nhiệm cùng định dạng rule và CLI | Tin ra mắt 03/2026 ([Aikido](https://www.aikido.dev/blog/betterleaks-gitleaks-successor), [BleepingComputer](https://www.bleepingcomputer.com/news/security/betterleaks-a-new-open-source-secrets-scanner-to-replace-gitleaks/)): cùng tác giả, đọc `.gitleaks.toml`, MIT, validation viết bằng CEL. Một trang so sánh 12/2026 ghi lịch sử phiên bản mâu thuẫn. Chưa đọc repo | Khớp theo báo chí; chưa kiểm repo và hành vi mạng |
| 12 | TruffleHog gọi API ngoài để xác minh, chậm 10–30 lần | [README TruffleHog](https://github.com/trufflesecurity/trufflehog): xác minh bằng API (ví dụ AWS `GetCallerIdentity`); tắt bằng `--no-verification`; `--no-update` tắt kiểm cập nhật. Không nêu mức chậm | Khớp về hành vi; con số chưa kiểm |
| 13 | Steve Kinney: Claude Code, Cursor, Codex đã commit credential thật; quét hai lớp; `detect-secrets` | [Bài học](https://stevekinney.com/courses/self-testing-ai-agents/secret-scanning-with-gitleaks): "watched Claude Code, Cursor, and Codex all commit credentials", không nói thật hay giả. Quét lịch sử bằng `gitleaks git --redact`; trước commit chép index ra thư mục tạm rồi `gitleaks dir`; CI dùng `gitleaks-action@v2`, repo của tổ chức cần `GITLEAKS_LICENSE` miễn phí; dùng giá trị giả rõ ràng; allowlist kèm comment. Không nhắc `detect-secrets` | Khớp phần lớn; "thật" và `detect-secrets` không có trong nguồn |
| 14 | `actionlint -shellcheck=` tắt ShellCheck | [Usage](https://github.com/rhysd/actionlint/blob/main/docs/usage.md): chuỗi rỗng tắt rule ShellCheck và Pyflakes, và chạy nhanh hơn | Khớp |
| 15 | agent-browser chạy trên Node.js, có `playwright-extra` chống bot, tự đóng banner cookie | [README](https://github.com/vercel-labs/agent-browser): CLI Rust native, daemon điều khiển Chrome qua CDP; không nhắc Playwright hay chống bot; banner phải tự đóng rồi snapshot lại | Sai |
| 16 | Clearing `clear_tool_uses_20250919`: ngưỡng 100K, giữ 3 lượt, không tốn suy luận | [Context editing](https://platform.claude.com/docs/en/build-with-claude/context-editing): beta `context-management-2025-06-27`, mặc định 100.000 input token, giữ 3 lượt, có `exclude_tools`. Chi phí được nêu là ghi lại cache; không nói trực tiếp về suy luận | Khớp phần lớn |
| 17 | Compaction `compact_20260112`: tối thiểu 50K, mặc định 150K | [Compaction theo ngưỡng](https://platform.claude.com/docs/en/build-with-claude/compaction-threshold): beta `compact-2026-01-12`, mặc định 150.000, tối thiểu 50.000. [Trang tổng quan](https://platform.claude.com/docs/en/build-with-claude/compaction) nay khuyên dùng compaction theo yêu cầu (`compact-2026-09-04`) khi có | Khớp, cần cập nhật |
| 18 | Memory tool `memory_20250818`, thư mục `/memories`, 6 lệnh | [Memory tool](https://platform.claude.com/docs/en/agents-and-tools/tool-use/memory-tool): đúng; ứng dụng tự lưu dữ liệu phía client, phải chặn path traversal | Khớp |
| 19 | Cookbook: đỉnh 335.279 xuống 169.938, cuối 13.749; 9 lần clearing, 1 compaction (~2.839 token), 7 lần memory; phải đặt `exclude_tools: ["memory"]` | [Notebook](https://platform.claude.com/cookbook/tool-use-context-engineering-context-engineering-tools): đúng các số, 13 lượt, 3 file memory; notebook khuyên `exclude_tools: ["memory"]`, trang context editing thì không. Ngưỡng được chỉnh để cả ba cùng chạy (demo); trace có 6 thao tác memory nhưng tổng kết ghi 7 | Khớp; là demo, không phải benchmark |
| 20 | Headroom bật `HEADROOM_BEACON` mặc định, gửi bản tóm tắt ẩn danh | [beacon.py v0.45.0](https://github.com/headroomlabs-ai/headroom/blob/v0.45.0/headroom/telemetry/beacon.py): bật mặc định, "content-free session summary"; tắt bằng `HEADROOM_BEACON=off`, `HEADROOM_TELEMETRY=off`, `DO_NOT_TRACK=1` hoặc chế độ offline; giá trị không nhận ra vẫn gửi | Khớp, bổ sung cách tắt |
| 21 | XERJ: một binary Rust, lập chỉ mục và MCP | [xerj-org/xerj](https://github.com/xerj-org/xerj) qua kết quả tìm kiếm: có thật; cài bằng `curl \| sh`; `--insecure` tắt xác thực; có Corpus Hub; nhiều fork cùng README; "40 lần ít token" là tự báo. `XERJ_MCP_TOKEN`, `--http` chưa kiểm. Chưa đọc giấy phép, phiên bản, telemetry | Có thật; chưa kiểm chi tiết |
| 22 | `find-skills` khoảng 4,7 triệu lượt cài; `npx skills add` | vercel-labs/skills (MIT) có thật. Lượt cài khác nhau giữa các trang (3,7–4,8 triệu). `find-skills` chọn skill theo lượt cài và sao, rồi chạy `npx skills add … -g -y` sau khi người dùng đồng ý | Có thật; số không ổn định |
| 23 | Progressive disclosure giảm 10–15 lần token; CodeAnt AI (13% ngân sách token); MemOS (35,24%); Cognee; Aegis; Agent-Context (`memory-prune.sh`, `ttl:Nd`); Typst "tức thời" | Không đọc nguồn gốc trong lượt này | Chưa kiểm |

**Điều báo cáo bổ sung làm thay đổi:** ghi chú `pip.conf` của uv; cờ `-HI`/`-u` của `fd`; tình trạng chỉ còn vá bảo mật của gitleaks; cách tắt beacon của Headroom; tham số clearing, compaction, memory của Claude API. **Điều không đổi:** không đưa nén context, chỉ mục hay MCP vào mặc định; không gỡ pre-commit của một repo đang dùng nó; không coi số benchmark của tác giả là kết quả trên runner của Foundation.

## 8. Đo ShellCheck và actionlint trên repo này (2026-12-16)

Đo theo mục 5, bước 1–3, trên cây làm việc ngày 2026-12-16. Đây là phép đo công cụ chạy được và bắt được gì trên repo, **không phải eval agent**: chưa so nhánh agent có và không có công cụ, nên chưa nói được gì về token hay tỷ lệ làm đúng.

**Điều kiện.** ShellCheck 0.9.0 (bản có sẵn trên máy, GPL-3.0, chưa ghim). actionlint 1.7.12 tải từ release, khớp checksum của file `checksums.txt` cùng release (chưa có provenance độc lập), giấy phép MIT, chạy từ thư mục tạm, không cài vào PATH. Tài liệu actionlint đi kèm không nhắc telemetry. Chạy actionlint dưới `strace` bắt `connect` và `sendto`: **0 lệnh gọi mạng AF_INET**. Đó là một lần chạy trên một workflow, không chứng minh mọi chế độ.

| | ShellCheck | actionlint |
| --- | --- | --- |
| Đầu vào | 160 file `.sh` đã theo dõi bởi Git | 1 workflow, [verify.yml](../../.github/workflows/verify.yml), 27 dòng, 2 bước `run:` |
| Thời gian | khoảng 9,2 giây cho cả 160 file | 0,01 giây (0,00 giây khi tắt linter phụ) |
| Bộ nhớ đỉnh | không đo | 14,7 MB (6,4 MB khi tắt linter phụ) |
| Kết quả | 1.098 phát hiện trong 118 file: 936 info, 148 warning, 10 error, 4 style | **0 phát hiện** |
| Đối chứng | — | workflow cố ý sai: bắt đúng nhãn runner gõ sai, `github.event.issue.title` nhúng thẳng vào script (injection) và 3 lỗi shell qua ShellCheck. Khi tắt linter phụ, chỉ còn 2 phát hiện đầu |

**ShellCheck: nhiều nhưng phần lớn là nhiễu.**

- 761 info là SC2016 (ngoặc đơn không mở rộng biến), thường cố ý trong test và trong chuỗi mẫu. 87 là SC2015, 46 là SC1091 (không theo `source`; `-x` xử lý được).
- 10 "error" đều là SC2148 (thiếu shebang) trong các file fixture của ca eval, nên không phải lỗi thật. Lọc fixture ra thì không còn error.
- 105 warning SC2034 "biến không dùng", chủ yếu trong file test và `lib.sh` (biến để file khác dùng). Phần lớn không phải lỗi; nhưng không tách được nếu không đọc từng chỗ.
- Còn lại là vài điểm đáng xem, chưa sửa vì ngoài phạm vi lượt đo:
  - SC2086 `printf ... $t` trong `store.sh`: bảy bản sao giống nhau ở các skill memory và knowledge. Tên file có khoảng trắng sẽ bị tách.
  - SC2064 trong `routing-stage.sh`: `trap "rm -f '$tmp'"` mở rộng ngay, tên file có dấu nháy đơn làm hỏng trap.
  - SC2010 và SC2094 trong `context.sh`: ba bản sao giống nhau.
  - SC2174: `mkdir -p -m 700` chỉ đặt quyền cho thư mục cuối.
- Hệ quả cho cổng: bật mặc định sẽ báo đỏ ngay. Nếu thêm, phải chọn mức (`-S warning`), loại thư mục fixture (`evals/cases/**/files/`) và thêm `-x`, rồi ghi số phát hiện nền để chỉ chặn phát hiện mới.

**actionlint: đúng công cụ, nhưng repo chưa có việc cho nó.** Repo chỉ có một workflow nhỏ và nó sạch. Giá trị nằm ở việc bắt lỗi sau này khi sửa workflow, được chứng minh bằng ca đối chứng. Nó chỉ đáng cài ở project có nhiều workflow.

**Kết luận, chờ người duy trì duyệt** (điều chỉnh mục 6, hàng "Lint shell và CI"):

1. **ShellCheck** có lý do mạnh hơn: repo có 160 script Bash và `make verify` hiện không có linter shell. Nếu thêm vào `engineering`, đi kèm cấu hình bắt buộc ở điểm trên; chưa nên thêm vào `make verify` khi chưa có số phát hiện nền. Cần ghim bản: bản 0.9.0 trên máy là bản cũ, và catalog yêu cầu checksum theo D21.
2. **actionlint** không còn là ứng viên đầu tiên cho toolset mặc định. Giữ ở "khi cần": project có workflow thì cài, chạy kèm `-shellcheck=` khi đã chạy ShellCheck riêng.
3. Chưa đo: eval agent có và không có hai công cụ (cần người duy trì chạy theo mục 5), ShellCheck bản mới nhất, nền tảng khác Linux x86-64, và cách `uvx`, `pip` hoặc gói hệ điều hành ảnh hưởng nguồn tải.

## 9. ShellCheck đã thêm vào toolset `engineering` (2026-12-16)

Người duy trì duyệt thêm ShellCheck vào `engineering` ngày 2026-12-16. Đã làm trong [catalog](../../scripts/tools/catalog.json): tool `shellcheck` 0.12.0 (GPL-3.0-only, nền tảng `linux-x86_64`, `linux-aarch64`, `darwin-aarch64`), năng lực `shell-lint`, và `engineering` thành `ast-grep`, `gitleaks`, `shellcheck`. Test đếm tool trong `tests/scripts/tools/tools.test.sh` đổi theo (8 tool; profile `developer` 7 tool).

**Còn thiếu, nên tool này chưa được quản lý cài (giống `gitleaks` và các tool khác):**

- Quyền riêng tư để `unknown` ở cả bốn kênh, chưa có rà source tại tag `v0.12.0` và chưa có lượt quan sát cô lập theo D28. Một lần chạy 0.12.0 dưới `strace` trên script của repo không thấy `connect` hay `sendto` qua `AF_INET`; đó chưa phải bằng chứng D28.
- Hai bản ghi `sha256` do agent tính từ file tải về. Digest trên trang release không đọc được (API trả 403, trang không hiển thị), nên chưa đối chiếu với nguồn thứ hai. `verified` để `false`.
- Phiên bản 0.12.0 ghim, khác bản 0.9.0 cài trên máy này. Với 0.12.0 và bộ lọc (`-S warning`, `-x`, bỏ `evals/cases/**/files/`), repo còn **250 phát hiện** mức warning trở lên; con số của mục 8 là của 0.9.0 nên không so trực tiếp.
- Chưa đưa ShellCheck vào `make verify`: cần chốt bộ lọc và số phát hiện nền trước.

## 10. Rà source ShellCheck tại tag v0.12.0 (2026-12-16)

**Đã duyệt** (người duy trì, 2026-12-16): phần rà source này. Duyệt không đổi kết luận: trạng thái riêng tư vẫn `unknown`, `verified` vẫn `false`.

**Phạm vi.** Clone nông tag `v0.12.0`, commit `5e068a5700cfc7e21db525029ec393626d36fbd4`, giấy phép GPL-3.0. Đã đọc [ShellCheck.cabal](https://github.com/koalaman/shellcheck/blob/v0.12.0/ShellCheck.cabal), `shellcheck.hs` (CLI), các `import` và các lệnh đọc, ghi file, biến môi trường trong `src/`, và kiểm binary phát hành `linux.x86_64`. Đây là **rà tĩnh**: theo [R4](tool-privacy-and-telemetry.md), không thấy chỉ dấu không chứng minh không có, và D28 còn cần một lượt quan sát cô lập cho phép mạng.

| Kênh hoặc câu hỏi | Điều đã thấy | Kết luận hẹp nhất |
| --- | --- | --- |
| Thư viện mạng | Thư viện phụ thuộc của cabal gồm `aeson`, `array`, `bytestring`, `containers`, `deepseq`, `Diff`, `fgl`, `filepath`, `mtl`, `parsec`, `QuickCheck`, `regex-tdfa`, `transformers` (file thực thi thêm `directory`). Không có `process`, `network`, `http`, `tls` hay `curl` | Trong source này không có đường mạng nào được khai báo; chưa xét thư viện hệ thống do GHC liên kết |
| Telemetry, báo lỗi, kiểm tra bản mới | Tìm `telemetry`, `analytics`, `sentry`, `crash report`, `update`, `beacon`, `usage` trong `src/`, `shellcheck.hs`, README và cabal: chỉ trùng tên module `ShellCheck.Analytics` (kiểm tra lỗi script, không phải thống kê) và `Debug.Trace` | Không thấy kênh nào trong ba kênh của D21 |
| Chạy tiến trình khác | Không có `System.Process`, `callProcess`, `readProcess`, `foreign import`, `unsafePerformIO` | Không gọi lệnh ngoài |
| Nơi ghi | Chỉ một lệnh ghi file: `writeFile "/tmp/test.dot"` trong `ShellCheck.Debug`; CLI `shellcheck.hs` không import module này. Kết quả đi ra stdout và stderr; `-f diff` chỉ in | Không ghi gì khi dùng thường |
| Nơi đọc | File được truyền vào; `.shellcheckrc` và `shellcheckrc` ở thư mục file và các thư mục cha, `${XDG_CONFIG_HOME}/shellcheckrc`; **mới ở 0.12.0:** `.editorconfig` và `${XDG_CONFIG_HOME}/editorconfig.ini` (khóa `shellcheck.*`); `--files-from`; file `source` khi dùng `-x` | `--norc` tắt đọc rc và editorconfig; `--rcfile` chỉ định riêng |
| Biến môi trường | `SHELLCHECK_OPTS` được chèn trước tham số dòng lệnh; `TERM` quyết định màu | Môi trường chạy phải không đặt `SHELLCHECK_OPTS` ngoài ý muốn (ví dụ `-e` bỏ rule) |
| Binary phát hành | `linux.x86_64`: liên kết tĩnh, không phụ thuộc thư viện động (`ldd`: "not a dynamic executable"). Chuỗi URL trong binary chỉ có `shellcheck.net` (đường dẫn wiki in cùng cảnh báo), một liên kết báo lỗi GHC; không có ký hiệu `getaddrinfo`, `gethostbyname`, `libcurl`, `openssl` | Khớp với việc không có mạng; chưa đo nền tảng arm64 và macOS |
| Chạy thử | Một lần chạy 0.12.0 trên script của repo dưới `strace` bắt `connect` và `sendto`: 0 lệnh gọi `AF_INET` | Chưa thay thế lượt quan sát cô lập của D28 |

**Điều chưa kiểm:**

- Binary phát hành có đúng là build từ source này hay không. Chỉ so tên và checksum do chính tôi tính, chưa có digest hay provenance độc lập.
- Môi trường chạy của GHC (RTS): chưa kiểm biến `GHCRTS` và cờ `+RTS`; cabal không đặt `rtsopts`, nên theo mặc định GHC chỉ nhận một số tùy chọn an toàn. Đây là suy luận, chưa thử.
- Arm64 Linux và macOS arm64. Chưa quan sát có mạng.
- Gói Debian, Homebrew hoặc `cabal install` có thể thêm bước riêng; kênh cài Homebrew đã được nêu ở [R4](tool-privacy-and-telemetry.md).

**Hệ quả cho catalog.** Mục `shellcheck` đã ghi bằng chứng source và đặt `runtime` là `network: none`, `writes: none`. Trạng thái riêng tư **vẫn `unknown`** và `verified` vẫn `false`: D28 yêu cầu cả rà source lẫn một lượt quan sát cô lập, và hai `sha256` chưa đối chiếu. Để hoàn tất, bạn cần một lượt chạy cô lập có mạng ghi lại kết nối, và một nguồn thứ hai cho digest.

Repo upstream có thư mục `.claude/` (cấu hình cho AI agent). Tôi không đọc và không làm theo nó.
