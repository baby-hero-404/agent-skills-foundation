# So sánh nguồn cho `architecture-review`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.2: `architecture-review` (P1). Bước 10, phần 6a và 6b của [OpenSpec](../openspecs/project-intelligence/tasks.md#phase-6-architecture-review). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | Phần 6a và 6b: chờ duyệt |

**Nhu cầu** (bước 1 của `skill-discovery`): tìm vòng phụ thuộc giữa các module (kèm chuỗi import kiểm được), vi phạm ranh giới mà project đã khai báo (kèm dòng import và nơi khai báo), và phạm vi ảnh hưởng của một diff. Không điểm số, không sửa code (D12). Từ khóa tìm: "architecture review", "circular dependencies", "module boundaries".

## Kết quả `skill-discovery`

**Searched:**

- Repository này: `project-analysis` (liệt kê ranh giới đã khai báo, không kiểm tra). Không skill nào kiểm tra kiến trúc.
- Skill đã nạp trong phiên: `architecture-audit` của `prompt_base`. Theo [audit ngày 2026-12-03](prompt-base-audit.md), chỉ lấy ý tưởng.
- skills.sh với 3 từ khóa trên. Mình mở 1 kết quả, ở bảng dưới. Các kết quả còn lại chỉ xem tên, **chưa mở**. `improve-codebase-architecture` (`mattpocock/skills`) đã có [ghi chú riêng](notes/mattpocock-skills.md).

**Ứng viên:**

| Skill | Nguồn và commit | Giấy phép | Khớp | Khuyến nghị |
| --- | --- | --- | --- | --- |
| `architecture-review` | [`getsentry/warden`](https://github.com/getsentry/warden/tree/3f45cf4126e5932b2ab43fff64eb8baf3cd7187b/.agents/skills/architecture-review) `3f45cf4` | FSL-1.1 (Functional Source License, chuyển sang Apache-2.0 sau hai năm) | Cùng tên, nhưng đo việc khác: file lớn hơn 500 dòng, lỗi bị nuốt, kẽ hở kiểu TypeScript, độ phủ test, "LLM-friendliness". Có ngưỡng con số và mức độ nghiêm trọng, không có vòng phụ thuộc hay ranh giới khai báo | **Reference only**: trái D12 (ngưỡng con số), gắn với TypeScript (D13), và giấy phép FSL không phải giấy phép mở |

**Excluded:** không có. Không ứng viên nào có nội dung đáng ngờ.

**Conclusion:** không có skill phù hợp để Adopt. Tự viết `architecture-review` ở phần 6c.

## Các nguồn đã đọc

| | Nguồn | Commit | Giấy phép | Đã đọc |
| --- | --- | --- | --- | --- |
| A | `architecture-audit` của `prompt_base` | `6e2c070` | Của người duy trì | `SKILL.md` (70 dòng) |
| B | `architecture-review` của `getsentry/warden` | `3f45cf4` | FSL-1.1 | `SKILL.md` (121 dòng) |
| C | `tsort` của GNU coreutils | 9.4 trên máy | GPL-3.0, gọi như một chương trình riêng | Thử trên danh sách cạnh có vòng |

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Tìm quy tắc đã khai báo trước; không áp quy tắc của mình | A, Method 1 | **Lấy** | D12, B1 |
| Vẽ bản đồ trước khi phán xét | A, Method 2 | **Lấy** | Danh sách cạnh module → module, kèm dòng import |
| Vòng phụ thuộc: trích các dòng import khép vòng | A, bảng Strain | **Lấy** | D12 |
| Vi phạm ranh giới: dòng import và quy tắc nó phạm | A, bảng Strain | **Lấy** | D12 |
| Hub module, shallow module, code đặt sai chỗ, quy tắc lặp ở nhiều module | A, bảng Strain | **Bỏ** | Cần ngưỡng hoặc phán đoán không có bằng chứng đúng/sai rõ ràng (D12) |
| Đề xuất bước nhỏ nhất; không viết lại | A, Method 4 và Guardrails | **Lấy** | Mỗi phát hiện một đề xuất; skill không sửa code |
| Khi quy tắc khai báo và code lệch nhau quá nhiều: hỏi trước khi liệt kê hàng trăm vi phạm | A, Stop and ask | **Lấy** | Giới hạn báo cáo: tối đa 20 vi phạm mỗi ranh giới, còn lại đếm |
| Liệt kê phần chỉ khảo sát, chưa xem kỹ | A, Scope | **Lấy** | Mục "Not checked" |
| Ngưỡng file > 500 dòng, fan-out > 10, mức critical/high | B | **Bỏ** | D12: ngưỡng con số không có nguồn |
| Lỗi bị nuốt, kẽ hở kiểu, độ phủ test, LLM-friendliness | B | **Bỏ** | Việc khác (review code), và gắn với một ngôn ngữ |
| "What's working well" | B | **Bỏ** | Không kiểm được |

## Phần 6b: engine (D14)

### Bậc 1: tool project đã cấu hình

**Nhận ra bằng dấu hiệu chung, không liệt kê tên tool (D13):**

- Một script trong manifest, một target trong file build, hoặc một bước CI, mà tên hoặc lệnh chứa các từ như `depend`, `import`, `boundar`, `layer`, `cycle`, `circular`, `arch`, `graph`.
- Một file cấu hình ở gốc hay ở gốc package, hoặc một mục trong manifest, có tên chứa các từ đó.
- Một file test có tên chứa `architecture` hay `arch`: đó là kiểm tra kiến trúc chạy bằng test runner của project.

**Hiện lệnh và xin phép:** lệnh lấy nguyên văn từ script, target hay bước CI của project, không tự viết. Skill hiện lệnh, nơi nó được khai báo (`<file>:<line>`), và nói rằng chạy nó là chạy code của project và tool của nó. Chỉ chạy khi người dùng cho phép lệnh đó. Không được phép thì chuyển sang tự đọc, và ghi "project's tool not run" trong báo cáo.

### Bậc 2: published tool

Chỉ đề xuất, không cài (D14). Danh sách bên dưới là tham khảo cho pack engineering, **không đưa vào skill**.

### Bậc 3: agent tự đọc

1. **Module:** package của workspace nếu có; nếu không, thư mục cấp 1 dưới thư mục mã nguồn; với project rất nhỏ thì từng file. Báo cáo ghi mức chia module đã dùng.
2. **Import:** tìm câu lệnh import của các ngôn ngữ có trong repository bằng `git grep -n -E` tại commit. Cú pháp import là kiến thức chung của agent; skill không ghi cú pháp của ngôn ngữ nào.
3. **Giải import thành module:** đường dẫn tương đối, và tên package mà workspace khai báo. Import tới thứ không có trong repository (dependency, thư viện chuẩn) bị bỏ qua.
4. **Danh sách cạnh:** một file tạm, mỗi dòng `<module nguồn> <module đích>`, và một file thứ hai giữ `<module nguồn> <module đích> <path>:<line>` làm bằng chứng.
5. **Tìm vòng:** `tsort <file cạnh>`. Khi có vòng, `tsort` in "input contains a loop" và các module trong vòng ra stderr, theo thứ tự cạnh (đã thử ở trên: ba module trong vòng được in đúng thứ tự). Với mỗi cặp liên tiếp, lấy một dòng import từ file bằng chứng: đó là chuỗi import kiểm được. Không có `tsort` (hoặc bản của hệ điều hành in khác) thì tìm vòng bằng cách đọc danh sách cạnh, và nói vậy. `tsort` là một chương trình riêng của hệ điều hành, không phải engine của base.

**Giới hạn phải ghi vào báo cáo:** alias và path mapping của build tool, re-export qua file trung gian, import động hay có điều kiện, import qua chuỗi (dependency injection, reflection, plugin), code sinh ra không được commit. Một cạnh qua alias chưa giải được thì liệt kê là "not resolved".

### Xem xét một diff

- Danh sách file đổi: `git diff --name-status -M` giữa hai commit (nhánh so với base, hoặc commit người dùng đưa).
- Dòng import mới: so blob hai phía bằng `cat-file` (như `git-reading.md`), không dùng `git diff` in nội dung.
- Phạm vi ảnh hưởng: file import file hoặc module bị đổi (tìm tên module hoặc đường dẫn tại commit đích), và test liên quan (test import file bị đổi, hoặc có tên theo file đó).
- Vi phạm ranh giới **do diff gây ra**: chỉ những dòng import mới.

### Danh sách tool tham khảo cho pack engineering (chưa kiểm tra)

Chưa đọc giấy phép, phiên bản hay cách cài của tool nào trong danh sách này.

| Ngôn ngữ | Tool |
| --- | --- |
| JavaScript, TypeScript | dependency-cruiser, madge |
| Python | import-linter, pydeps |
| Java, Kotlin | ArchUnit |
| PHP | deptrac |
| .NET | NetArchTest |
| Go | Compiler từ chối vòng import giữa package; `go list -deps` liệt kê phụ thuộc |
| Rust | Cargo từ chối vòng phụ thuộc giữa crate; vòng giữa module trong một crate thì không |
