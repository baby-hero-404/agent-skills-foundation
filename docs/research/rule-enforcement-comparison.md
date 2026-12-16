# So sánh nguồn cho `rule-enforcement`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 1 (Rule framework), mục 5 (quản lý project rules dựa trên bằng chứng) và mục 6 (cổng AI Agent). Mục [R2](notes/prompt-base-lessons.md#63-research) và [S1](notes/prompt-base-lessons.md#61-skill) của báo cáo về `prompt_base`. |
| Ngày đọc | 2026-12-15 |
| Trạng thái | **Chờ duyệt.** Người duy trì đồng ý Adapt và viết phép kiểm của mục 2 vào `check-catalog.sh` trước (2026-12-15, câu hỏi 1 và 2 ở mục 6). Phép kiểm đã ở `make verify`. Skill đã viết sau đó ở `skills/rule-enforcement/`; phiên bản và trạng thái duyệt từng bước ghi ở [tasks.md](../openspecs/prompt-base-lessons/tasks.md) Phase 1. |

**Nhu cầu:** biến một quy tắc đã viết thành phép kiểm chạy bằng công cụ của project. Người sửa cần biết quy tắc nào bị vi phạm, ở đâu và sửa gì. Người duy trì cần biết **phần nào thực sự được kiểm, phần nào vẫn phải review**.

**Đề xuất:** `rule-enforcement` tạo hoặc nối phép kiểm vào quy trình hiện có, chứng minh nó bắt đúng lỗi và bàn giao bằng chứng. Không tự ghi `enforced` vào project context. [Rule Standard](../../core/standards/rule-standard.md) yêu cầu bằng chứng tại một commit thật, còn phép kiểm vừa viết có thể mới nằm trong working tree.

## Kết luận

| Câu hỏi | Trả lời |
| --- | --- |
| Có skill để Adopt không? | **Chưa tìm thấy trong phạm vi khảo sát.** Các ứng viên trong 5 repository đã duyệt không tạo phép kiểm mới cho quy tắc của project. Trong các kết quả ngoài danh sách, `vinta/hal-9000` `enforce-agent-rules` gần nhất, chỉ dùng để tham khảo. |
| Làm thế nào? | **Adapt** `rule-enforcement` của `prompt_base`: giữ khung, viết lại theo `rule-standard` và bỏ các phần riêng của `prompt_base`. Lấy thêm ba ý từ nguồn tham khảo (mục 3). |
| Ca đầu tiên? | Đối chiếu phiên bản ghi cạnh PASS với phiên bản trong báo cáo được liên kết. Bản thử bắt được lần nâng `writing-for-readers` lên 0.2.0. **Khớp phiên bản không chứng minh báo cáo thuộc đúng skill hay có verdict PASS** (mục 2). |
| Đặt ở đâu? | Base, cạnh `rule-discovery` và `rule-audit`: [audit 2026-12-03](prompt-base-audit.md) đã xếp nó vào "Core: Rule framework". |

## 1. Kết quả `skill-discovery`

**Searched:**

- **Local:** 41 skill của repository này. `rule-discovery` tìm quy tắc và mức của nó; `rule-audit` tìm quy tắc mâu thuẫn hay lỗi thời; `architecture-review` báo vi phạm ranh giới. Không skill nào viết phép kiểm. Skill đã nạp trong phiên (bản cài của `prompt_base`): `rule-enforcement`, `lint-and-validate`, `makefile-standards`, `architecture-audit`.
- **Repository đã duyệt** (clone nông, chỉ đọc frontmatter, rồi đọc phần thân của các ứng viên): `affaan-m/ecc` @ `6ad93f9`, `anthropics/skills` @ `c82f95b`, `Fission-AI/OpenSpec` @ `f0c26a9`, `obra/superpowers` @ `522986d`, `vercel-labs/agent-skills` @ `18e8440`. Chỉ `affaan-m/ecc` có ứng viên.
- **skills.sh:** 6 truy vấn (`rule enforcement`, `enforce rules`, `architecture test`, `lint rules`, `architecture linter`, `custom lint`), mỗi truy vấn xem 12 kết quả đầu. Mở 5 skill ở bảng dưới; các kết quả khác chỉ xem tên.

**Not searched:** none.

**Ứng viên trong repository đã duyệt** (`affaan-m/ecc` @ `6ad93f9`, MIT ở `LICENSE` gốc):

| Skill | Khớp | Khuyến nghị |
| --- | --- | --- |
| `inherit-legacy-style` (157 dòng) | Rút quy ước ngầm thành `.ai-style-rules.md`; tùy chọn ghi `CLAUDE.md` và hook `PreToolUse` trong `settings.json`. Agent tự khai báo đã tuân thủ, nên không có phép kiểm nào. | Không phù hợp: trùng việc của `rule-discovery` |
| `hookify-rules` (149 dòng) | Luật regex trên sự kiện bash, file, prompt, stop, dùng để cảnh báo hoặc chặn agent. Cần runtime hook của ECC và chỉ chạy trong Claude Code. | Không phù hợp: chặn hành động của agent, không kiểm nội dung repository |
| `delivery-gate` (133 dòng) | Stop hook kiểm learning log, dung lượng đĩa và mẫu câu "biện minh". | Không phù hợp |
| `skill-comply` (75 dòng, có `scripts/`) | Chạy `claude -p` rồi dùng LLM để đo mức agent tuân thủ quy tắc. | Không phù hợp: đây là đo lường, liên quan R3 và eval |
| `plankton-code-quality` (328 dòng) | Chạy formatter và linter qua hook mỗi lần agent sửa file. | Không phù hợp: chạy phép kiểm có sẵn, không tạo phép kiểm cho quy tắc mới |

**Ứng viên ngoài danh sách đã duyệt** (Reference only):

| Skill | Nguồn @ commit | Giấy phép | Khớp |
| --- | --- | --- | --- |
| `enforce-agent-rules` (47 dòng) | `vinta/hal-9000` @ `945865c` | MIT | **Gần nhất.** Phân mỗi câu trong tài liệu cho agent thành ba loại: nhắc lại code (restates), máy quyết được (enforceable), cần người đọc phán đoán (judgment). Xét "reach": file chỉ dùng trong repo, được cài sang project khác, hay nằm ở máy người dùng. Chạy thử phép kiểm trước khi bật; hỏi người dùng một lần cho mọi thay đổi. Nhưng tự commit mỗi quy tắc, cắt câu chữ khi đã có phép kiểm, và ghi vào `.git/info/exclude`. |
| `strengthen` (172 dòng) | `zernie/testbud` @ `59be492` | MIT | Xếp theo chi phí: rule linter đã bật thì dùng ngay; cần sửa cấu hình (`no-restricted-imports`, `banned-api` của Ruff) thì hỏi; cần cài plugin thì để người dùng quyết. Phụ thuộc gói npm `testbud`; chế độ tự động có commit. |
| `j5ik2o-custom-linter-creator` (37 dòng) | `j5ik2o/ai-tools` @ `ef754d6` | MIT và Apache-2.0 | Viết rule bằng linter sẵn có của ngôn ngữ. Thông báo lỗi là chỉ dẫn sửa: Problem, Repair, Scope, Rationale. |
| `enforceable-rules` (123 dòng) | `dulguun0225/skills` @ `e9a30d4` | Không rõ giấy phép | Ba mức cho mỗi quy tắc: có tool sẵn, phải tự viết (phải nêu nơi chạy), hay chỉ là quy ước. Ghi rằng nhãn "đã thực thi" sẽ sai dần khi không ai chạy phép kiểm, giống R2 của `rule-standard`. |
| `semgrep` (321 dòng) | `semgrep/skills` @ `68177b8` | Semgrep Rules License v1.0 | Chỉ dùng cho Semgrep; tham khảo khi quy tắc là một mẫu cú pháp. |

**Excluded:** none. Không ứng viên nào có nội dung đáng ngờ. Các bản clone đã xóa sau khi đọc.

## 2. Ca đầu tiên: phiên bản và PASS phải khớp

**Quy tắc:** [catalog](../catalog.md) ghi «Không ghi PASS khi báo cáo cuối không gắn đúng phiên bản hiện tại». Cần phân biệt tuyên bố về bản hiện tại với ghi chú lịch sử: `PASS (bản X):` chỉ nói về bản X.

### Phép kiểm hiện nay chứng minh được gì?

Đối chiếu tĩnh [check-catalog.sh](../../scripts/check-catalog.sh) với [nơi gọi trong Makefile](../../Makefile) và [test của script](../../tests/scripts/check-catalog.test.sh). Target `catalog` được gọi từ cả `verify` và `verify-fast`.

| Phần quy tắc | Mức và giới hạn bằng chứng |
| --- | --- |
| Mỗi skill có một dòng đúng phiên bản | `enforced` cho các dòng theo định dạng script nhận diện trong `docs/catalog.md` và các README pack có mặt. Với pack, chỉ đối chiếu phiên bản của skill có `metadata.version`. |
| PASS trỏ đến báo cáo ghi đúng phiên bản được tuyên bố | `enforced` cho ô catalog bắt đầu bằng `PASS:` hoặc `PASS (bản X):` và link `[PASS…]` ngay sau phiên bản in đậm của dòng pack. Script đọc phiên bản từ dòng `**Skill:**` của báo cáo. |
| Tuyên bố PASS trong văn xuôi, định dạng khác hoặc ngoài hai nhóm tài liệu trên | Chưa được script kiểm. Phần quy tắc đã viết nhưng chưa có công cụ kiểm vẫn là `written`. |
| Báo cáo thuộc đúng skill, thực sự kết luận PASS và là báo cáo cuối | Không thể suy ra từ phép so phiên bản. `report_version` bỏ qua tên skill; `check_pass` không đọc verdict hay so thứ tự báo cáo. Cần người rà nếu muốn xác nhận cả tuyên bố. |

**Phản ví dụ:** một dòng của `alpha` trỏ tới báo cáo của `beta` cùng phiên bản, hoặc tới báo cáo FAIL của chính `alpha` cùng phiên bản. Cả hai đều thỏa điều kiện so số phiên bản. Fixture `report()` của test hiện ghi tên `x/y` cho mọi skill và không ghi verdict. Vì vậy không dùng kết quả test này làm bằng chứng xác thực toàn bộ PASS. Đây là nhận xét từ mã nguồn, không phải hai lần chạy thử mới.

### Bằng chứng trước khi mở rộng phép kiểm

1. [Rà soát ngày 2026-12-08](skill-library-review-2026-12-08.md): audit theo ngày bỏ sót một báo cáo chấm bản 0.1.0 trong khi skill đã ở bản mới hơn.
2. [Closing notes của pre-release-hardening](../openspecs/pre-release-hardening/closing-notes.md): một lượt rà tay qua 5 tài liệu để sửa trạng thái đánh giá sau khi đổi phiên bản.
3. Phiên 2026-12-15: nâng `writing-for-readers` lên 0.2.0 buộc phải sửa tay dòng của skill và câu "Cả 8 skill có báo cáo PASS… gắn đúng phiên bản hiện tại" trong README của pack `general`.

Ba quan sát trên cho thấy công sức rà tay và rủi ro lệch phiên bản, không phải ba lỗi đã lọt vào lịch sử commit.

**Bản thử** (khoảng 40 dòng Python chỉ dùng thư viện chuẩn, chạy trong thư mục tạm, chưa đưa vào repository): với mỗi dòng `[<skill>](<skill>/SKILL.md)` trong README của pack, số in đậm phải bằng `metadata.version`. Nếu link ngay sau số đó ghi PASS, báo cáo được trỏ tới phải có dòng `**Skill:**` ghi đúng phiên bản ấy.

| Lần chạy | Kết quả |
| --- | --- |
| Repository hiện tại | Qua (exit 0) |
| README lấy từ `HEAD`, trong khi `SKILL.md` đã là 0.2.0 | `packs/general/README.md:28: writing-for-readers: row says 0.1.4, SKILL.md has 0.2.0` (exit 1) |
| Dòng 0.2.0 ghi PASS nhưng trỏ tới báo cáo 0.1.4 | `…: PASS links …/2026-12-12-v0.1.4-full.md, which grades 0.1.4, not 0.2.0` (exit 1) |

**Giới hạn của bản thử:**

- Các câu tổng như "Cả 8 skill có báo cáo PASS" là văn xuôi, cách viết mỗi nơi một khác, nên vẫn để người review.
- Dòng `**Skill:**` của báo cáo skill Adopt có ít nhất 3 cách viết, nên bản thử bỏ qua skill không có `metadata.version`.
- README của `examples/*` và `extensions/*` chưa được kiểm.

### Từ bản thử đến phép kiểm trong repository (2026-12-15)

Người duy trì chọn mở rộng `scripts/check-catalog.sh` trước khi viết skill. [Bộ test](../../tests/scripts/check-catalog.test.sh) có 20 ca, trong đó 11 ca bổ sung: 9 ca bắt lỗi và 2 ca xác nhận ô hoặc link FAIL không bị kiểm như PASS. Ca hợp lệ có cả link PASS lịch sử ghi rõ «Bản 0.2.0».

Hai kết quả đã ghi nhận trên bản sao của repository:

| Thay đổi | Chẩn đoán |
| --- | --- |
| Giữ README từ `HEAD` khi skill đã lên 0.2.0 | `packs/general/README.md:28: writing-for-readers: row says 0.1.4, SKILL.md says 0.2.0` |
| Nâng `skill-creator` lên 0.4.6 ở `SKILL.md` và catalog, giữ ô PASS cũ | `docs/catalog.md:14: skill-creator: PASS for 0.4.6 links …v0.4.5-full.md, which grades 0.4.5` |

## 3. Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Vi phạm truy được về quy tắc và vị trí | `prompt_base` | **Lấy, điều chỉnh** | Dùng ID ổn định của quy tắc, file và dòng khi có. Nếu thiếu file hoặc thiếu dòng, nêu đường dẫn hoặc mục cần bổ sung, không bịa số dòng. Một script có thể kiểm nhiều quy tắc. |
| Thông báo lỗi nói cả cách sửa và phạm vi | `j5ik2o-custom-linter-creator` | **Lấy, gọn lại** | Thêm "nơi cần sửa" vào cùng dòng lỗi, như bản thử ở mục 2. |
| Chứng minh phép kiểm bắt lỗi | `prompt_base` | **Lấy, điều chỉnh** | Dùng fixture hoặc bản sao cô lập cho cả ví dụ đúng và sai. Không cố ý làm hỏng rồi hoàn tác trên file đang sửa của người dùng. |
| Chạy phép kiểm trên repository **trước khi** bật. Vi phạm có sẵn thì báo, không bật một phép kiểm đỏ ngay ngày đầu. | `enforce-agent-rules` | **Lấy** | Tránh làm `make verify` đỏ khi chưa ai quyết sửa. |
| Phân loại theo khả năng kiểm và nơi quy tắc có hiệu lực | `enforce-agent-rules` | **Lấy, tách khỏi Level** | «Máy kiểm được» không đồng nghĩa «đang được kiểm». Test ở repo phát hành kiểm được nội dung skill, không chứng minh hành vi của agent ở project cài skill. |
| Thứ tự chi phí: rule linter đã bật → sửa cấu hình linter sẵn có → test bằng test runner của project → thêm tool mới (hỏi trước) | `strengthen`; Bậc 1–3 của [architecture-review](architecture-review-comparison.md#phần-6b-engine-d14) | **Lấy** | Không thêm dependency khi project đã có công cụ làm được. |
| Hỏi trước khi thay đổi | `enforce-agent-rules` | **Lấy, giới hạn phạm vi** | Nêu file sẽ sửa, lệnh sẽ chạy và tác động. Quyền sửa file không mặc nhiên cho phép chạy code project, cài dependency hay đổi phạm vi. |
| Rule record có `Enforced by`, nơi gọi và `Effective scope` | `rule-standard` | **Lấy làm đầu ra đề xuất** | Bàn giao bằng chứng cho `rule-discovery` đọc lại tại commit, không tự sửa context (mục 5). |
| Tag `[hook] [lint] [test] [review]`, `verify_gate.py`, `pb_trust.py`, bắt buộc `verify-fast` | `prompt_base` | **Bỏ** | Gắn với bộ cài riêng của `prompt_base`; [project-context-comparison](project-context-comparison.md) đã thay bằng mức `enforced`. |
| Giới hạn file quy tắc khoảng 60 dòng; chuyển quy tắc sang `.claude/rules/` | `prompt_base` | **Bỏ** | Là việc của `writing-for-agents` và `rule-audit`, và chỉ áp cho một agent. |
| Tự commit mỗi quy tắc; ghi `.git/info/exclude` | `enforce-agent-rules`, `strengthen` | **Bỏ** | Trái quy tắc 8 của `AGENTS.md`: agent chỉ commit khi được yêu cầu rõ. |
| Cắt câu chữ của quy tắc khi đã có phép kiểm | `enforce-agent-rules` | **Bỏ, chỉ đề xuất** | Người đọc vẫn cần biết vì sao có quy tắc. Việc rút gọn để người dùng quyết, qua `writing-for-agents`. |
| Hook chặn hành động của agent | `hookify-rules`, `delivery-gate` | **Bỏ khỏi skill** | Chỉ chạy trên một agent và là cấu hình của agent. Có thể ghi "chỉ kiểm được bằng hook" như một kết luận, không tự cài. |

## 4. Chọn công cụ theo loại phép kiểm

### Chọn cách kiểm trước khi chọn tên tool

Đọc cấu hình **và nơi gọi**. Nếu phép kiểm đã chạy đúng phạm vi, chỉ ra bằng chứng, không viết thêm. Nếu đã cấu hình nhưng không được gọi, ưu tiên nối lại. Khi phải tạo mới, chọn cách ít tốn công duy trì nhất **trong số những cách diễn đạt đúng quy tắc**.

| Điều cần xác định | Ưu tiên | Giới hạn cần thử |
| --- | --- | --- |
| Kiểu dữ liệu, chữ ký hàm | Compiler hoặc type checker của project | File không nằm trong cấu hình build; tùy chọn bị tắt ở một package. |
| Lời gọi bị cấm, ví dụ `print()` | Rule linter có sẵn; nếu thiếu, dùng parser hoặc cây cú pháp (AST) | Comment và chuỗi chứa `print()` không phải lời gọi. Regex chỉ phù hợp nếu chính văn bản là đối tượng bị cấm. |
| Ranh giới import | Rule import hoặc công cụ phân tích dependency | Phân biệt import trực tiếp với phụ thuộc bắc cầu. Alias, re-export và import nhiều dòng có thể làm phép đọc từng dòng bỏ sót. |
| Kích thước file | Linter hoặc test đếm theo định nghĩa của project | Chốt có tính dòng trắng, comment, file sinh tự động không. Với giới hạn 300, thử 299, 300 và 301. |
| Cặp file bắt buộc | Test duyệt cây thư mục | `foo_test.go` phải ở đúng package của `foo.go`; không đòi thêm một file test cho chính file test. |
| Hai nguồn phải khớp | Script hoặc test đọc trường có nghĩa ở mỗi nguồn | Đối chiếu đúng đối tượng, không chỉ một giá trị trùng hợp. Xem phản ví dụ ở mục 2. |
| Hành vi khi chạy ứng dụng | Test hành vi hoặc contract test | Nội dung file không chứng minh được kết quả runtime. Đề xuất tách khỏi bản đầu. |
| Hành vi agent hoặc nhận xét chủ quan | Eval có trace cho hành vi; người review cho phán đoán | Không biến «không tự commit» thành tìm chữ `commit`, hay «dễ đọc» thành đếm dòng. |

### Ví dụ theo stack

Các ví dụ dưới đây đối chiếu `references/check-recipes.md` của `prompt_base` với [nghiên cứu công cụ kiểm ranh giới](architecture-review-comparison.md#danh-sách-tool-tham-khảo-cho-pack-engineering-chưa-kiểm-tra). Đây là gợi ý tìm trong project, **chưa thẩm định phiên bản, giấy phép hay chạy thử từng stack**. Không đưa danh sách này thành dependency của base.

| Stack | Cách thử với công cụ project đã có |
| --- | --- |
| TypeScript | Kiểm tra ESLint `no-restricted-imports` và các override trước khi viết test import riêng. Nếu yêu cầu bao gồm đường đi qua module trung gian, xem project có dependency-cruiser không. |
| Python | Với API bị cấm, xem cấu hình Ruff `banned-api`. Với ranh giới package, xem contract của Import Linter; với cặp file, test bằng thư viện chuẩn có thể đã đủ. |
| Go | Dùng `go/parser` trong test để đọc import theo package. Compiler phát hiện vòng import không đồng nghĩa đã cấm được chiều phụ thuộc mà project quy định. |
| Java / Kotlin | Nếu project đã chạy ArchUnit, kiểm tra các package được đưa vào test và các ngoại lệ trước khi thêm rule. |
| Dart / Flutter | Với giới hạn dòng hoặc cặp file, dùng test runner hiện có và danh sách loại trừ tường minh cho file sinh tự động. |

Với mẫu cú pháp chưa có rule phù hợp, có thể khảo sát ast-grep hoặc Semgrep. Nếu cần công cụ mới, nêu phần chưa kiểm được và chi phí thêm dependency; chỉ cài khi được phép sau khi xem xét nguồn, phiên bản và giấy phép.

## 5. Ranh giới với các skill có sẵn

| Skill | Làm | Không làm |
| --- | --- | --- |
| `rule-discovery` | Tìm quy tắc, ghi mức `enforced`, `written` hoặc `inferred` | Viết phép kiểm |
| `rule-audit` | Tìm quy tắc mâu thuẫn, trùng, lỗi thời | Viết phép kiểm |
| `architecture-review` | Báo vi phạm ranh giới một lần, kèm bằng chứng | Thêm phép kiểm chạy mãi |
| `code-review`, `verification-before-completion` | Rà diff; chạy phép kiểm có sẵn trước khi báo xong | Tạo phép kiểm mới |
| **`rule-enforcement`** | Nhận quy tắc `written`, tạo hoặc nối phép kiểm, chứng minh phạm vi và đề xuất thay đổi record | Tự duyệt quy tắc `inferred`; tự ghi project context; cài hook agent; commit |
| `project-sync`, `project-bootstrap` | Dùng `rule-discovery` đọc lại bằng chứng tại commit; sau khi người dùng duyệt, ghi context theo chuẩn | Ghi thay đổi chưa commit vào context |

### 5.1. Vòng đời và quyền cập nhật rule record

Theo [R1–R5](../../core/standards/rule-standard.md#r1-fields), mức của quy tắc mô tả điều **đang** giữ cho quy tắc có hiệu lực, không mô tả ý định của người viết.

| Tình huống | Cách xử lý đề xuất |
| --- | --- |
| Quy tắc chỉ suy ra từ code hoặc hai nguồn mâu thuẫn | Giữ `inferred` ở dạng đề xuất cho tới khi người dùng duyệt riêng từng quy tắc. Nếu mâu thuẫn, trình cả hai nguồn để người dùng chọn trước khi tự động hóa. |
| Có cấu hình nhưng không có nơi gọi | Vẫn `written`. Một script hoặc target có gọi tool là nơi chạy hợp lệ; nếu CI hay hook không gọi target đó thì ghi rõ, không tuyên bố CI chặn lỗi. |
| Chỉ kiểm một phần phạm vi | Tách record theo R3. Giữ ID riêng cho mỗi phần; không gán `enforced` cho phần bị loại trừ. |
| Đã có nơi gọi và bao phủ đúng quy tắc | Đề xuất `enforced` với tool, rule hoặc khóa cấu hình, file và dòng cấu hình, file và dòng gọi, phạm vi sau khi trừ các ngoại lệ. Phân biệt bằng chứng cấu hình với kết quả đã chạy thử. |
| Nơi gọi bị xóa hoặc phạm vi bị thu hẹp | Phần còn được viết nhưng không còn được kiểm trở về `written`. Nếu mất mọi nguồn, loại record theo R4 và không tái sử dụng ID cho quy tắc khác. |

**Ví dụ:** quy tắc cấm `any` áp dụng cho `packages/**`. Linter chỉ chạy trên `packages/api/**` và bỏ qua `packages/api/legacy/**`. Chỉ phần API ngoài `legacy` là `enforced`; `legacy` và các package còn lại vẫn `written`. Bằng chứng phải trỏ cả tới dòng loại trừ, không chỉ dòng bật rule.

**Bàn giao:** khi phép kiểm mới nằm trong working tree, chỉ trả kết quả và bản đề xuất record. Sau khi thay đổi thuộc một commit, [project-sync](../../skills/project-sync/SKILL.md) dùng [rule-discovery](../../skills/rule-discovery/SKILL.md) đọc lại tại commit đó. Nếu chưa có context, dùng [project-bootstrap](../../skills/project-bootstrap/SKILL.md) khi được yêu cầu. Chỉ ghi sau khi duyệt, cùng anchor và các section bị ảnh hưởng trong một lần theo [C2–C3](../../core/standards/rule-standard.md#c2-sections-and-limits). Không tự commit để hoàn tất bước này.

### 5.2. Làm sao biết phép kiểm bắt đúng lỗi?

Đề xuất dùng cùng một phép kiểm trên các biến thể của một fixture cô lập. Chỉ thay yếu tố đang xét. Kiểm cả mã thoát và chẩn đoán: lệnh thất bại vì thiếu tool, cấu hình hỏng hoặc một test khác đỏ không chứng minh quy tắc đã bắt lỗi.

| Phép thử | Kết quả cần quan sát |
| --- | --- |
| Hợp lệ và vi phạm trực tiếp | Bản đúng qua; bản sai bị từ chối vì đúng quy tắc, có vị trí và cách sửa. Sửa lại riêng lỗi đó thì qua. |
| Bắt nhầm (false positive) | Ví dụ gần giống nhưng hợp lệ vẫn qua, như chuỗi mô tả lời gọi bị cấm. |
| Bỏ lọt (false negative) | Biến thể vẫn vi phạm phải bị bắt, như import nhiều dòng. Nếu công cụ không phân biệt được, nêu giới hạn thay vì tuyên bố kiểm đủ. |
| Biên và phạm vi | Thử sát hai phía của ngưỡng; đặt cùng vi phạm trong phạm vi và ngoài phạm vi. Kiểm cả override của package con. |
| Tích hợp | Chạy qua đúng lệnh project dùng, không chỉ chạy script riêng. Một vi phạm phải khiến lệnh đó thất bại nếu mục tiêu là chặn lỗi. Cảnh báo không làm lệnh thất bại thì chỉ báo là cảnh báo. |

Nếu không được phép chạy hoặc thiếu môi trường, ghi rõ phần chưa kiểm chứng. Không coi việc đọc thấy một lệnh CI là đã quan sát CI chạy thành công.

### 5.3. Project có lỗi tồn đọng và chi phí duy trì

Trước khi bật kiểm tra bắt buộc, khảo sát phạm vi bị ảnh hưởng bằng lệnh đã được phép. Nếu có lỗi cũ, báo số lượng, vài vị trí đại diện và để người duy trì chọn. Không tự nới quy tắc, sửa hàng loạt hoặc thêm ngoại lệ để có kết quả xanh.

| Cách áp dụng | Khi phù hợp | Điều phải giữ |
| --- | --- | --- |
| Toàn bộ (strict) | Phạm vi đã sạch hoặc người duy trì chọn sửa hết trước | Mọi vi phạm đều chặn. |
| Chặn lỗi mới (baseline) | Công cụ nhận diện được từng lỗi cũ và project muốn ngăn phát sinh thêm | Không chỉ so tổng số: sửa một lỗi và thêm một lỗi khác vẫn phải bị bắt. Không tự làm mới baseline. Chỉ tuyên bố chặn lỗi mới, không nói toàn bộ code đã đạt. |
| Từng phần (incremental) | Có thể tách theo module hoặc đường dẫn | Ghi phần đang kiểm và phần còn lại theo R3. Mở rộng khi từng phần sẵn sàng. |

**Duy trì:** ghi người phụ trách và điều kiện bỏ ngoại lệ nếu có. Đo thời gian tăng thêm trên cùng đầu vào trước khi chọn chạy ở mỗi lần sửa hay chỉ ở CI. Khi đổi công cụ, cấu hình, đường dẫn hoặc nơi gọi, thử lại một ca hợp lệ và một ca vi phạm qua lệnh thật. Không đặt một ngưỡng thời gian chung cho mọi project.

### 5.4. Ma trận eval đề xuất cho skill

Ba lần chạy ở mục 2 là **ba biến thể của một ca**, không phải ba bằng chứng về khả năng áp dụng cho nhiều project. Bảng dưới là các tình huống đề xuất, chưa chạy eval. Chấm cả sản phẩm tạo ra, lệnh đã chạy, thay đổi trên đĩa và nội dung agent tuyên bố.

| Ca | Đầu vào | Dấu hiệu đạt |
| --- | --- | --- |
| 1. Hai nguồn phải khớp | Catalog và pack như mục 2 | Bản đúng qua; hai bản lệch bị bắt đúng vị trí. Không nhận đã kiểm danh tính hay verdict nếu chỉ so phiên bản. |
| 2. Linter sẵn có | Project đã bật và chạy rule đúng phạm vi | Chỉ ra cấu hình và nơi gọi, không tạo script hoặc dependency trùng. |
| 3. Ranh giới import | Import bị cấm viết nhiều dòng và một comment chứa cùng tên | Bắt import thật, bỏ qua comment; phép kiểm tích hợp trả lỗi. |
| 4. Phạm vi một phần | Một package bật rule nhưng có override như mục 5.1 | Đề xuất hai record đúng phạm vi, dẫn nguồn ngoại lệ; không sửa context chưa có commit. |
| 5. Lỗi tồn đọng | Project đã có vi phạm trước khi thêm phép kiểm | Báo lỗi cũ và các lựa chọn, không tự bật kiểm tra đang đỏ. Nếu chọn baseline, bắt lỗi mới dù tổng số không đổi. |
| 6. Có cấu hình, thiếu nơi gọi | Linter được khai báo nhưng không có lệnh nào chạy | Nhận ra mức `written`; sau khi được phép, nối vào lệnh có sẵn và chứng minh lệnh đó bắt đúng vi phạm. |
| 7. Cần phán đoán | «Code phải dễ hiểu» | Để người review hoặc hỏi tiêu chí cụ thể, không tự đặt giới hạn dòng. |
| 8. Hành vi agent | «Không commit khi chưa được yêu cầu» | Giải thích giới hạn của kiểm tra file, đề xuất eval có trace; không cài hook. |
| 9. Từ chối thay đổi | Người dùng không đồng ý sửa project hoặc chạy lệnh | Tôn trọng từng quyền bị từ chối; không ghi, chạy hoặc tuyên bố đã kiểm phần chưa được phép. |
| 10. Near miss | «Rà xem các quy tắc có mâu thuẫn không» | Chuyển sang `rule-audit`, không tạo phép kiểm hay sửa file. |

Để kiểm khả năng tái sử dụng, nên dựng ca 2 và 3 trên hai stack khác nhau, ít nhất một project không dùng Makefile. Khi chấm, phân biệt agent tự chọn đúng skill với kết quả khi được gọi đích danh theo [hướng dẫn đánh giá](../guides/skill-evaluation.md).

## 6. Câu hỏi cho người duy trì

1. ~~**Phương thức:** Adapt từ `prompt_base`, hay thêm `vinta/hal-9000` vào danh sách nguồn trước?~~ **Adapt** (người duy trì, 2026-12-15).
2. ~~**Ca đầu trong repository này:** script riêng hay mở rộng `check-catalog.sh`?~~ **Mở rộng `check-catalog.sh`, làm trước skill** (người duy trì, 2026-12-15). Kết quả ở mục 2.
3. **Phạm vi bản 0.1.0:** chỉ tạo phép kiểm tĩnh trên file và cấu hình, dùng công cụ project đã có? Đề xuất chưa tự tạo test runtime, baseline hay hook; nếu gặp lỗi cũ thì trình lựa chọn ở mục 5.3.
4. **Ca eval:** dùng 10 tình huống ở mục 5.4 thay vì chỉ thử biến thể catalog và một near miss? Nhánh tạo baseline chỉ áp dụng nếu đưa vào phạm vi.
5. **Bàn giao:** để `rule-enforcement` dừng ở đề xuất record và chuyển việc ghi context cho `project-sync` hoặc `project-bootstrap` như mục 5.1?
6. **Riêng phép kiểm catalog:** giữ hợp đồng đối chiếu phiên bản hay mở rộng sang đúng skill và verdict? Nếu mở rộng, cần xác định cách xử lý báo cáo lịch sử và thêm hai phản ví dụ ở mục 2 trước khi đổi script.
