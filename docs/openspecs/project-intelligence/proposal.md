# Proposal: Project Intelligence — 7 skill phân tích và quản lý context của project

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4.2: `project-bootstrap`, `project-analysis`, `rule-discovery` (P0); `rule-audit`, `architecture-review`, `context-audit`, `project-sync` (P1). Mục 5, Objectives: "Xây dựng Project Intelligence giúp AI phân tích và hiểu repository có sẵn" và "Thiết kế cơ chế trích xuất, xác minh và quản lý project rules dựa trên evidence". Mục 5, Success Criteria thứ hai. |
| Nguồn | [Ghi chú project_intelligence.md](../../research/notes/project_intelligence.md) (chỉ tham khảo, không phải quyết định); [audit `prompt_base`](../../research/prompt-base-audit.md) mục 1 (Core) và câu hỏi 6. |
| Đi sau | Skill Engineering [P0](../skill-engineering-p0/proposal.md), [P1](../skill-engineering-p1/proposal.md), [P2](../skill-composition/spec.md). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-04): toàn bộ OpenSpec. Người duy trì đã chọn ba hướng cùng ngày: gộp cả 7 skill vào một OpenSpec, làm Markdown trước, và quyết định nơi ghi project context ở phần so sánh nguồn. Mỗi phần trong [tasks.md](tasks.md) vẫn dừng chờ duyệt riêng (D1). |

## Problem

Base đã có bộ skill để tìm, tạo, đánh giá, cải thiện và ghép skill. Nhưng nó chưa có gì giúp agent hiểu một repository có sẵn:

1. **Mỗi phiên bắt đầu từ con số không.** Agent phải tự khám phá lại stack, cấu trúc, lệnh build/test và quy ước của project, hoặc người dùng phải giải thích lại. Base chưa có cách nào ghi những điều đó thành project context (VISION Layer 4) có thể dùng lại.
2. **Quy tắc của project không có bằng chứng.** Quy tắc nằm rải rác trong `AGENTS.md`, `CLAUDE.md`, `.cursor/rules/`, cấu hình linter, hoặc chỉ nằm ngầm trong code. Chưa có cách nào trích chúng ra, gắn với bằng chứng, và phân biệt quy tắc có công cụ thực thi với quy tắc chỉ được viết ra. `rule-enforcement` (giữ lại theo audit) chỉ kiểm tra những quy tắc đã viết.
3. **Context cũ dần mà không ai biết.** Code đổi nhưng context và quy tắc không đổi theo. Quy tắc trỏ tới thư mục đã xóa, hai file quy tắc chỉ dẫn ngược nhau, và file context phình to dần.

## Goal

Có 7 skill Project Intelligence, phiên bản 0.1.0, theo [Skill Standard](../../../core/standards/skill-standard.md). Mỗi skill đi qua đúng 3 phần như các đợt trước: so sánh nguồn, chuẩn bị công cụ, viết skill. Mỗi skill có ca kiểm tra và báo cáo đánh giá.

## Success

- Chạy `project-bootstrap` trên một repository chưa có context. Kết quả là một project context đúng định dạng chốt ở Phase 0: stack, cấu trúc, lệnh build/test, và các quy tắc có bằng chứng. Nó chỉ được ghi sau khi người dùng duyệt. Một phiên mới đọc context đó trả lời được "chạy test thế nào" và "code X nằm ở đâu" mà không cần quét lại repository.
- Sau khi code đổi, `project-sync` chỉ cập nhật phần context bị ảnh hưởng, và ghi lại commit mới làm mốc.
- `rule-audit`, `architecture-review` và `context-audit` mỗi skill cho ra một báo cáo. Mỗi vấn đề trong báo cáo có bằng chứng kiểm được (file, dòng, lệnh) và một đề xuất.
- Mỗi năng lực trong 7 năng lực được phủ bởi một trong hai loại skill:
  - một skill của base: qua `skills-ref validate`, checklist của Skill Standard, và có báo cáo đánh giá kết luận đạt;
  - một published skill được Adopt theo D5: ghim commit, đọc và ghi đúng contract của Phase 0, và qua cùng các ca nghiệm thu với báo cáo đánh giá kết luận đạt.
- `skill-evaluator` có báo cáo đánh giá kết luận đạt. Mọi báo cáo "đạt" ở trên chỉ đáng tin khi công cụ đánh giá tự nó đạt.

## Assumptions

- Repository đích dùng `git` và có ít nhất một commit. Nếu không, `project-bootstrap` và `project-sync` dừng mà không ghi gì, vì không có SHA làm mốc (D15). `project-analysis` gọi riêng vẫn dùng được, vì nó đọc working tree (xem specs).
- Định dạng ca kiểm tra (B4) và định dạng báo cáo của `skill-evaluator` không đổi.
- Như các đợt trước, người duy trì tự chạy `skill-evaluator` trong một phiên sạch. Máy hiện tại có các skill toàn cục gần giống (`init-context`, `explore-codebase`, `architecture-audit`, `rule-enforcement`), nên lượt "không có skill" chạy trên máy này không phải đối chứng thật.
- Các báo cáo đánh giá của Skill Engineering P0, P1, P2 vẫn đang chờ. OpenSpec này không đợi chúng, nhưng Phase 8 không đóng khi `skill-evaluator` chưa có báo cáo đạt.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | Một OpenSpec cho cả 7 skill (người duy trì chọn), làm P0 trước rồi mới P1. Mỗi skill đi qua 3 phần a/b/c. Mỗi phần xong đều dừng chờ duyệt. | Giữ nhịp duyệt từng phần như P0 và P1, dù phạm vi lớn hơn. |
| D2 | **Markdown trước** (người duy trì chọn). Agent đọc repository bằng `git`, tìm kiếm văn bản và các file manifest. Hạ tầng trong ghi chú (Tree-sitter, SQLite FTS5, PageRank, MCP server, FS watcher) là Non-goal của v0.1. Chỉ thêm script hoặc dùng một published tool khi phần b của skill đó chỉ ra rằng agent không tự làm chính xác được. Khi đó kiểm tra nó như một dependency, giống `skills-ref` ở bước 6b. | Giống 1b và 3b của P0. VISION mục 5 yêu cầu hạn chế over-engineering và độc lập với agent. Một MCP server gắn với cách chạy của từng agent. |
| D3 | **Phase 0 chốt contract chung** trước khi viết skill nào: nơi ghi project context (người duy trì chọn quyết định ở phần so sánh), các mục tối thiểu của nó, và định dạng một quy tắc (rule record). | 6 trên 7 skill đọc hoặc ghi project context. Chốt sau thì phải sửa lại nhiều skill. |
| D4 | Định dạng rule record được ghi vào `core/standards/rule-standard.md`. `rule-discovery` và `rule-audit` mang theo một bản tham chiếu trong `references/`, giống `case-format.md` của `skill-evaluator`. | VISION mục 3 đã liệt kê `rule-standard.md`. Hai skill dùng chung một định dạng nên định dạng đó phải nằm ở một chỗ. |
| D5 | **Mỗi skill bắt đầu bằng `skill-discovery`.** Nếu có published skill đạt mức Adopt thì không tự viết, mà ghi lại quyết định Adopt. Một skill chỉ được Adopt khi thỏa cả ba điều kiện: (1) được ghim ở một commit; (2) đọc và ghi đúng contract của Phase 0; (3) qua các ca nghiệm thu mà base viết cho năng lực đó, có báo cáo đánh giá. Thiếu điều kiện (2) thì cao nhất là Extend: fork, ghi `metadata.origin`, rồi sửa cho đúng contract. Nơi lưu ca nghiệm thu của skill Adopt sẽ chốt khi có trường hợp đầu tiên. | VISION mục 4: Adopt, Configure, Extend trước Create. Đây cũng là cách dùng thật đầu tiên của `skill-discovery`. Ba điều kiện giữ cho skill Adopt có cùng mức bảo đảm như skill tự viết. |
| D6 | Thứ tự: Phase 0 (contract) → `project-analysis` → `rule-discovery` → `project-bootstrap` → `project-sync` → `rule-audit` → `architecture-review` → `context-audit`. | Analysis và discovery tạo ra dữ liệu, bootstrap ghép hai skill đó lại. Sync giữ cho kết quả của bootstrap tươi mới. Ba skill audit/review chỉ có ý nghĩa khi đã có context để soi. |
| D7 | **Quy tắc phải có bằng chứng.** Mỗi quy tắc ghi nguồn (file và dòng, khóa cấu hình, hoặc các vị trí trong code) và một trong ba mức: *có công cụ thực thi* (linter, compiler, CI), *chỉ được viết ra*, hoặc *suy ra từ code*. Mức *có công cụ thực thi* cần thêm hai bằng chứng: nơi công cụ được gọi (bước CI, pre-commit, script) và phạm vi hiệu lực, kể cả các override. Quy tắc suy ra từ code chỉ là đề xuất cho tới khi người dùng duyệt. | VISION mục 5: "trích xuất quy tắc dựa trên evidence". Ghi chú đề xuất rút "mẫu ngầm định" nhưng không nói cách kiểm chứng. Một rule có trong file cấu hình chưa chắc được thực thi: cấu hình có thể chỉ áp cho một package, bị override, hoặc linter không bao giờ được gọi. |
| D8 | **Đọc → đề xuất → ghi sau khi duyệt.** `rule-audit`, `architecture-review` và `context-audit` chỉ đọc. `project-bootstrap` và `project-sync` chỉ ghi vào file project context, sau khi người dùng xác nhận. Không skill nào sửa code. | Giống D4 của Skill Engineering P1: hành động là quyết định của người dùng. |
| D9 | `project-sync` chạy khi được gọi, không chạy nền. Nó so commit ghi trong project context với `HEAD` bằng `git diff`, rồi chỉ cập nhật những mục bị ảnh hưởng. **Mốc luôn là một commit có thật:** chỉ sync theo commit. Thay đổi chưa commit chỉ được cảnh báo và liệt kê, không đưa vào context. **Cập nhật theo kiểu all-or-nothing:** nếu còn một mục bị ảnh hưởng chưa xử lý được, thì file context và mốc đều giữ nguyên, và người dùng chỉ nhận bản nháp các mục đã làm được. Diff chỉ dùng để chọn mục cần phân tích lại (theo loại thay đổi: thêm, sửa, xóa, đổi tên). Mục đã chọn được đọc đủ nguồn tại commit mục tiêu. | Tiến trình nền gắn với hệ điều hành và agent, và là một điểm duy trì (persistence point) mà người dùng khó thấy. `git` có ở mọi nơi. Nếu context mô tả cả code chưa commit mà mốc chỉ ghi `HEAD`, thì lần sync hay `context-audit` sau sẽ thấy mốc khớp với `HEAD` dù nội dung đã vượt qua `HEAD`. So commit với commit cũng không phải đọc working tree, nên giảm rủi ro khi repository không đáng tin (xem [design.md](design.md#security-boundaries)). Ghi từng phần sẽ làm các mục trong context mô tả những commit khác nhau, mà contract chỉ có một mốc. Mỗi mục một mốc riêng thì linh hoạt hơn, nhưng làm contract và `context-audit` phức tạp hơn. Giới hạn việc đọc theo danh sách file đổi sẽ bỏ sót package mới (chưa mục nào nhắc tới) và tham chiếu hỏng khi entry point bị xóa hoặc đổi tên. |
| D10 | `context-audit` đánh giá các **file context của project** (kích thước, trùng lặp, mục lỗi thời, mâu thuẫn với code). Nó không đo "context packet" gửi tới LLM. | Gói ngữ cảnh thật nằm bên trong agent, nên không đọc được theo cách độc lập với agent. Precision/recall theo token không có cách đo chung. |
| D11 | `rule-audit` dùng lại cách của `skill-audit` (D5 của P1): đối chiếu có bằng chứng, không embedding, không ngưỡng phần trăm. Nó thêm hai kiểm tra: glob mồ côi (không khớp file nào) và quy tắc nhắc tới đường dẫn hoặc symbol không còn tồn tại. | Giữ cách làm nhất quán trong base. Hai kiểm tra thêm đều cho kết quả đúng/sai rõ ràng. |
| D12 | `architecture-review` chỉ báo những dấu hiệu có bằng chứng: vòng phụ thuộc giữa module (kèm chuỗi import), vi phạm ranh giới mà project đã tự khai báo, và phạm vi ảnh hưởng của một diff (file nào import phần bị đổi). Không có Coupling Score hay ngưỡng "God class" bằng con số. | Ngưỡng con số trong ghi chú không có nguồn. Ranh giới "đúng" là do project quyết định, không phải base (B1). |
| D13 | Kiến thức riêng của từng ngôn ngữ hay framework không vào skill (B1). Skill chỉ mô tả cách đọc chung: manifest, cấu hình, cấu trúc thư mục. Chi tiết của từng stack thuộc về pack. | VISION: base không chứa kiến thức chuyên ngành. |
| D14 | **Skill tự viết, engine không tự viết.** Phần chỉ dẫn (đọc gì, theo thứ tự nào, khi nào hỏi, báo cáo ra sao) là Markdown do base viết, hoặc được Adopt qua D5. Phần engine (parser, phân tích import, thuật toán đồ thị, index) thì base không bao giờ tự viết. Khi một skill cần engine, chọn theo thứ tự: (1) tool mà project đã cấu hình sẵn, chạy sau khi người dùng cho phép; (2) một published tool do người dùng quyết định cài, và được kiểm tra như `skills-ref` ở bước 6b; (3) agent tự đọc bằng `git` và tìm kiếm văn bản, kèm giới hạn ghi rõ trong báo cáo. Tên tool cụ thể của từng ngôn ngữ không viết vào skill (D13); skill chỉ nói "tìm tool mà project đã cấu hình". | Engine là việc khó và đã có người làm tốt. Tự viết lại vừa kém chính xác vừa phải tự duy trì. Ưu tiên tool có sẵn trong project thì không thêm dependency. Trong 7 skill, chỉ `architecture-review` có khả năng cao cần engine, vì tìm import bằng grep dễ sai với alias, re-export, import động và path mapping. `project-analysis` có thể cần khi repository rất lớn. |
| D15 | **Đọc tại một commit cố định.** Mỗi lần `project-bootstrap` hoặc `project-sync` chạy, chúng chốt một SHA mục tiêu ngay từ đầu (là `HEAD` lúc bắt đầu), rồi truyền SHA đó cho `project-analysis` và `rule-discovery`. Khi nhận SHA mục tiêu, hai skill này chỉ đọc nội dung tại commit đó, qua object của git (`git ls-tree`, `git cat-file`), không đọc từ working tree. Khi được gọi riêng mà không có SHA, chúng đọc working tree và nói rõ điều đó. Mốc ghi vào context là chính SHA này. | So hai commit chỉ cho biết file nào đổi. Nếu nội dung lại được đọc từ working tree, thì bản sửa chưa commit sẽ bị gắn mốc `HEAD`. Ví dụ: manifest đổi trong `HEAD`, rồi bị sửa thêm ở máy. Chốt SHA từ đầu cũng tránh trường hợp `HEAD` dời đi giữa lượt chạy. |
| D16 | **Tạo lại context có kiểm soát.** Mặc định, `project-bootstrap` không ghi đè context đã có. Nó chỉ tạo lại khi người dùng yêu cầu rõ, hoặc khi `project-sync` chuyển sang vì mất mốc. Khi tạo lại: tạo bản nháp tại SHA mục tiêu (D15), cho người dùng xem diff so với context hiện tại, chờ duyệt, rồi chỉ thay phần do máy sinh. Phần người dùng tự viết được giữ nguyên. Contract của Phase 0 phải tách được hai phần này. | Nếu không có luồng này, thì nhánh "mất mốc" của sync là ngõ cụt: sync đề xuất bootstrap, còn bootstrap từ chối ghi. Giữ phần tự viết để việc tạo lại không xóa kiến thức mà máy không suy ra được. |

## Trade-offs

- **Markdown trước (D2):** ít dependency và chạy được trên mọi agent. Đổi lại, trên repository rất lớn, việc xếp hạng file quan trọng kém chính xác hơn PageRank trên đồ thị symbol, và tốn token hơn một index có sẵn. Phần 1b của `project-analysis` được phép đổi hướng nếu số đo cho thấy cần.
- **Sync theo yêu cầu, chỉ theo commit (D9):** không có tiến trình nền, và mốc luôn đúng. Đổi lại, context có thể cũ cho tới khi có người gọi sync, và không bao giờ phản ánh code chưa commit. `context-audit` phát hiện context cũ qua mốc commit.
- **All-or-nothing và đọc tại commit cố định (D9, D15):** context không bao giờ trộn nội dung của nhiều commit. Đổi lại, khi thiếu một skill thành phần thì context giữ nguyên bản cũ cho tới khi xử lý được mọi mục. Đọc qua object của git cũng chậm hơn đọc file trực tiếp.
- **Bằng chứng bắt buộc (D7, D12):** báo cáo tin được. Đổi lại, những vấn đề không chỉ ra được bằng chứng sẽ bị bỏ sót.
- **Không tự viết engine (D14):** base nhẹ và không phải duy trì parser cho từng ngôn ngữ. Đổi lại, khi project không có tool sẵn và người dùng không cài thêm, `architecture-review` chỉ cho kết quả gần đúng, và báo cáo phải nói rõ giới hạn đó.
- **Một OpenSpec cho 7 skill (D1):** dễ thấy toàn cảnh. Đổi lại, OpenSpec dài và thời gian từ lúc bắt đầu đến lúc đóng lâu hơn.

## Non-goals

- Tự viết engine trong base: parser, phân tích import, thuật toán đồ thị (D14).
- Index SQLite FTS5, AST bằng Tree-sitter, Personalized PageRank và Repo Map theo symbol.
- MCP server hay bất kỳ dịch vụ chạy nền nào, gồm cả FS watcher.
- Đo context precision/recall theo token.
- Chỉ số kiến trúc bằng con số (coupling score, ngưỡng kích thước class).
- Tự động gộp, sửa hay xóa quy tắc. Tự sửa code.
- Đồng bộ quy tắc giữa định dạng của các agent khác nhau (việc của `rulesync` hay adapters).

## Out of Scope

- Memory & Knowledge (VISION 4.3), gồm `memory-management` và `knowledge-management`.
- Đưa `rule-enforcement` vào repository này. `rule-discovery` chỉ trỏ tới nó khi có.
- Tích hợp vào CI hay pre-commit hook (giai đoạn 3 của ghi chú).
- Adapters cài skill vào từng agent (VISION Layer 5).

## Impact

### Components

`skills/`, `core/standards/`, `docs/research/`.

### Files

- Tạo:
  - `docs/research/project-context-comparison.md` (Phase 0)
  - `core/standards/rule-standard.md` (Phase 0, D4)
  - `skills/project-analysis/`, `skills/rule-discovery/`, `skills/project-bootstrap/`, `skills/project-sync/`, `skills/rule-audit/`, `skills/architecture-review/`, `skills/context-audit/`
  - `docs/research/<skill>-comparison.md` cho từng skill
  - `evals/<skill-name>/<YYYY-MM-DD>.md`: báo cáo đánh giá của từng skill, theo vị trí mà [Skill Standard](../../../core/standards/skill-standard.md) quy định. Success và Phase 8 dựa vào các báo cáo này.
- Sửa:
  - `skills/skill-audit/SKILL.md`: mục "When not to use" trỏ tới `rule-audit`.
  - `AGENTS.md`: thêm bước vào lộ trình (Phase 8).

### Public API

Không có. Contract giữa các skill nằm ở [design.md](design.md#interfaces--contracts).

### Migration

Không có.

### Backward Compatibility

Không ảnh hưởng skill hiện có. Vị trí và định dạng project context là contract mới. Từ sau Phase 0, thay đổi contract này phải cập nhật mọi skill đọc nó.
