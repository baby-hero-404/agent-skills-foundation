# So sánh nguồn cho `project-analysis`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.2: `project-analysis`, "Phân tích architecture, stack, modules" (P0). Bước 10, phần 1a của [OpenSpec](../openspecs/project-intelligence/tasks.md#phase-1-project-analysis). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | Phần 1a **đã duyệt** (người duy trì, 2026-12-04). Phần 1b **đã duyệt** (người duy trì, 2026-12-04) |

**Nhu cầu** (bước 1 của `skill-discovery`): đọc một repository có sẵn tại một commit, rồi trả về Stack, Lệnh, Cấu trúc và các ranh giới đã khai báo, mỗi mục kèm nguồn, mà không ghi file nào. Từ khóa tìm: "codebase analysis", "repo map", "project overview", "explore codebase", "codebase", "onboarding".

## Kết quả `skill-discovery`

**Searched:**

- Repository này: 6 skill trong `skills/`. Tất cả là meta-skill về skill, không skill nào phân tích project.
- Skill đã nạp trong phiên: `explore-codebase`, `code-graph-analysis`, `architecture-audit` của `prompt_base`. Theo [audit ngày 2026-12-03](prompt-base-audit.md), chúng chỉ được dùng để lấy ý tưởng.
- Repository đã duyệt: `anthropics/skills` `6e83444`, `obra/superpowers` `22f0b46`, `vercel-labs/agent-skills` `5a37a63`. Mình đã đọc frontmatter của mọi `SKILL.md`, và không có skill nào phân tích codebase.
- skills.sh với 6 từ khóa trên. Mình mở 3 kết quả gần nhất, nằm ở bảng dưới. Các kết quả còn lại chỉ xem tên, **chưa mở**. Ví dụ: `codebase-analysis` (`solatis/claude-config`), `repo-map` (`proompteng/lab`), `project-overview` (`lobehub/lobehub`), `improve-codebase-architecture` (`mattpocock/skills`; đã có [ghi chú riêng](notes/mattpocock-skills.md), và gần với `architecture-review` hơn).

**Ứng viên:**

| Skill | Nguồn và commit | Giấy phép | Khớp | Khuyến nghị |
| --- | --- | --- | --- | --- |
| `acquire-codebase-knowledge` | [`github/awesome-copilot`](https://github.com/github/awesome-copilot/tree/43a11657b19afaa96568f4736a14f80583b8f583/skills/acquire-codebase-knowledge) `43a1165` | MIT (frontmatter và gốc repo) | Stack, Cấu trúc và Lệnh, mỗi ý có bằng chứng. Nhưng nó ghi 7 file vào `docs/codebase/`, chạy `scripts/scan.py` trên working tree, và còn bao gồm kiến trúc, quy ước, mối lo | **Reference only**: ngoài danh sách đã duyệt |
| `codebase-onboarding` | [`affaan-m/ecc`](https://github.com/affaan-m/ecc/tree/4adeee6732a12d1540f49a4d50a38ce8c97f9a53/skills/codebase-onboarding) `4adeee6` | MIT (gốc repo) | Trinh sát qua manifest, entry point, cây 2 cấp. Nhưng nó ghi `CLAUDE.md` và một hướng dẫn onboarding, và còn suy ra quy ước | **Reference only**: ngoài danh sách đã duyệt |

**Excluded:** `generate-custom-instructions-from-codebase` (`github/awesome-copilot` `43a1165`): việc khác, vì nó so sánh hai phiên bản để viết chỉ dẫn migration. Không ứng viên nào có nội dung đáng ngờ.

**Conclusion:** không có skill phù hợp để Adopt. Tự viết `project-analysis` ở phần 1c, lấy ý tưởng từ các nguồn bên dưới.

**Temporary clones removed:** các bản clone trong thư mục scratchpad của phiên.

## Các nguồn đã đọc

| | Nguồn | Commit | Giấy phép | Đã đọc | Chưa kiểm tra |
| --- | --- | --- | --- | --- | --- |
| A | [`Aider-AI/aider`](https://github.com/Aider-AI/aider): repo map | `5dc9490` | Apache-2.0 | `aider/website/docs/repomap.md`; `aider/repomap.py` dòng 47–145 (ngân sách token), 365–530 (PageRank có personalization), 629–700 (đưa file quan trọng lên đầu, tìm nhị phân cho vừa ngân sách); `aider/special.py` (danh sách file quan trọng ở gốc); `aider/repo.py` dòng 433–463 (liệt kê file từ cây của commit `HEAD`) | Truy vấn `tags.scm` của Tree-sitter; [bài blog về repo map](https://aider.chat/2023/10/22/repomap.html) |
| B | `acquire-codebase-knowledge` | `43a1165` | MIT | `SKILL.md` (173 dòng); `references/stack-detection.md`; danh sách hàm của `scripts/scan.py` (không chạy) | `assets/templates/*`, `references/inquiry-checkpoints.md` |
| C | `codebase-onboarding` | `4adeee6` | MIT | `SKILL.md` (234 dòng) | Bản dịch `ja-JP`, `zh-CN` |
| D | `explore-codebase` của `prompt_base` | `6e2c070` (bản clone trên máy) | Của người duy trì | `SKILL.md` (77 dòng) | `references/perspectives-and-template.md` |
| E | `code-graph-analysis` và `tools/code_graph.py` của `prompt_base` | `6e2c070` | Của người duy trì | Cả hai file | |

## Lấy gì, bỏ gì

| Ý tưởng | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Liệt kê file từ cây của một commit, không đi qua working tree | A (`repo.py` 433–463) | **Lấy** | Đúng với D15: `git ls-tree -r <sha>`. File bị `.gitignore` không có trong cây, nên không cần một danh sách thư mục loại trừ viết tay. Cách chạy an toàn sẽ chốt ở 1b. |
| Đọc trước một nhóm file "quan trọng" ở gốc: manifest, build, CI, cấu hình, container | A (`special.py`), B, C (trinh sát) | **Lấy, sửa** | Đây là thứ tự đọc rẻ nhất và đủ cho Stack và Lệnh. Skill ghi theo nhóm (manifest, file build, workflow CI), không liệt kê tên công cụ (D13). Thứ tự chi tiết chốt ở 1b. |
| Giữ đầu ra trong một ngân sách cố định; khi vượt thì tóm lại chứ không cắt ngang | A (tìm nhị phân theo `--map-tokens`) | **Lấy** | Đã có trong giới hạn từng mục của [rule-standard C2](../../core/standards/rule-standard.md#c2-sections-and-limits). |
| Xếp hạng symbol bằng PageRank trên đồ thị định nghĩa và tham chiếu (Tree-sitter) | A, ghi chú | **Để 1b** | Cần engine (D14). Mục Cấu trúc ở mức thư mục và entry point, có thể không cần xếp hạng symbol. 1b thử tự đọc trên một repository lớn thật, và chỉ khi thiếu mới xét repomap của Aider. |
| In chữ ký hàm, bỏ phần thân (`⋮`) | A | **Bỏ** | Contract không có mục symbol, và 40 dòng Cấu trúc không chứa nổi. |
| Mỗi ý có bằng chứng; điều không xác định được thì ghi rõ là không xác định, không đoán | B (Output Contract), C, D | **Lấy** | Contract đòi mỗi mục có nguồn. Ghi "không xác định được" kèm lý do, giống ca "repository không có lệnh nào" ở 1c. |
| README là ý định, manifest và code là thực tế. Báo khi hai bên lệch nhau | B (Outdated README, Intent vs. Reality), C ("trust the code") | **Lấy** | Ngăn Stack lấy từ README đã cũ. Chỗ lệch được báo trong đầu ra, không ghi vào context. |
| Monorepo: `workspaces`, `packages/`, `apps/`; mỗi package có dependency riêng | B (Gotchas) | **Lấy** | Cấu trúc liệt kê từng package. Package lớn trỏ tới `AGENTS.md` lồng nhau của nó (C2). |
| Phân biệt dependency chạy production với công cụ dev | B (Gotchas) | **Lấy** | Stack chỉ ghi những gì định hình cách viết code, không liệt kê mọi dependency (C, Anti-Patterns). |
| Bỏ qua thư mục sinh tự động (`dist/`, `build/`, `generated/`) | B, C | **Lấy, sửa** | Phần lớn đã bị `.gitignore`. Nếu chúng được commit thì ghi là "sinh tự động" trong Cấu trúc, không mô tả như mã nguồn. |
| Path alias của TypeScript (`tsconfig.json` `paths`) | B (Gotchas) | **Để 1b** | Chỉ cần khi xác định entry point theo import. Nếu đưa vào skill thì phải viết chung, không riêng cho một ngôn ngữ (D13). |
| `.env.example` cho biết các biến môi trường cần có | B (Gotchas) | **Để 1b** | Contract chưa có chỗ. Nếu lấy thì chỉ ghi tên biến, không bao giờ ghi giá trị. |
| Chạy `scripts/scan.py` để quét | B | **Bỏ** | Quét working tree chứ không quét tại SHA (trái D15), dùng danh sách loại trừ viết tay thay cho git, và ghi file vào repository đích. Base làm Markdown trước (D2). |
| Ghi 7 tài liệu vào `docs/codebase/`, hoặc ghi `CLAUDE.md` và một hướng dẫn onboarding | B, C | **Bỏ** | `project-analysis` không ghi file ([design.md, Approach](../openspecs/project-intelligence/design.md#approach)). Việc ghi thuộc về `project-bootstrap`, sau khi người dùng duyệt. |
| Suy ra quy ước đặt tên, cách xử lý lỗi, quy ước commit | B (`CONVENTIONS.md`), C (Phase 3) | **Chuyển** sang `rule-discovery` (Phase 2) | Đó là quy tắc `inferred`, cần bằng chứng hai vị trí và người dùng duyệt (D7). |
| Mẫu kiến trúc, luồng dữ liệu, điểm nóng theo churn trong git | B, C, D | **Chuyển** sang `architecture-review` (Phase 6), hoặc **bỏ ở v0.1** | Analysis chỉ liệt kê ranh giới đã khai báo, không đánh giá (design.md). Churn cần lịch sử đầy đủ, mà clone nông thì không có (C tự ghi điều này). |
| Mức tin cậy High / Medium / Low cho từng phát hiện | D | **Bỏ** | Contract chỉ có hai trạng thái: có nguồn, hoặc ghi "không xác định được". Một trục thứ ba làm sync và audit khó so. |
| Repository lớn: hỏi người dùng nên tập trung vào package nào | D | **Lấy, sửa** | Mặc định tóm ở cấp một (C2). Người dùng có thể chỉ định một đường dẫn để phân tích sâu hơn. Ngưỡng chốt ở 1b. |
| Đọc theo đồ thị import từ entry point; đồ thị gọi hàm bằng AST Python (`code_graph.py`); vẽ Mermaid | D, E | **Bỏ** ở analysis | Gọi hàm chỉ có ở Python, cần engine (D14), và là việc của `architecture-review`. Context phải là văn bản đọc được mà không cần công cụ. |
| Bảng công cụ theo ngôn ngữ (`madge`, `pydeps`, `go-callvis`) | E | **Chuyển** sang 6b | Làm tài liệu tham khảo cho pack engineering, không đưa vào skill (D13). |

## Đầu vào cho phần 1b

Phần 1b cần quyết định, dựa trên bảng trên:

1. Thứ tự đọc: nhóm file quan trọng ở gốc, rồi manifest của từng package, rồi entry point. Ngưỡng nào thì chuyển sang chỉ tóm ở cấp một.
2. Thử tự đọc trên một repository lớn thật, để biết có cần xếp hạng symbol (A) hay không.
3. Cách chạy git an toàn trên repository không đáng tin, và cách đọc tại SHA: `git ls-tree -r <sha>`, `git cat-file -p <sha>:<path>`, và nhận ra hai trường hợp không có SHA.
4. Có lấy path alias và `.env.example` (chỉ tên biến) vào phạm vi hay không.

## Phần 1b: công cụ

Thử ngày 2026-12-04 với git 2.43.0 trên Linux. Mọi thử nghiệm chạy trong thư mục tạm, và đã xóa sau khi xong.

### Kết luận: không cần engine

`project-analysis` v0.1 không dùng engine nào (D14, mức 3: agent tự đọc). Lý do: không mục nào của contract cần xếp hạng symbol. Cấu trúc ở mức thư mục và entry point, và thử nghiệm dưới đây cho thấy git cùng việc đọc manifest là đủ. Repo map của Aider, `universal-ctags` và Tree-sitter vì vậy **không cần, và chưa kiểm tra như một dependency**. Phần 6b (`architecture-review`) sẽ xét lại nếu cần đồ thị import.

### Thử trên hai repository lớn

Clone nông với `--no-checkout`, nên không có working tree. Mọi thứ được đọc qua object của git.

| | [`facebook/react`](https://github.com/facebook/react) `65cb72f` | [`astral-sh/ruff`](https://github.com/astral-sh/ruff) `dc095a5` |
| --- | --- | --- |
| File được theo dõi | 7.285 (40,6 MB) | 11.353 (97,8 MB) |
| File ở gốc | 27 | 30 |
| Manifest ở mọi độ sâu | 115 `package.json`, 14 `Cargo.toml` | 57 `Cargo.toml`, 46 `pyproject.toml`, 7 `package.json` |
| Package theo cấu hình workspace | `packages/*`: 40 package, 18 là private | `crates/*`: 55 crate |
| Dự án lồng nhau, ngoài workspace gốc | `compiler/`: manifest, workspace, lockfile và `CLAUDE.md` riêng | `playground/`, `python/*`, `scripts/*`: manifest riêng ở độ sâu ≤ 2 |
| Nguồn lệnh | 34 script trong manifest gốc; 82 dòng `run:` khác nhau trong 26 workflow CI | `AGENTS.md` (242 dòng); 90 dòng `run:` khác nhau trong 30 workflow CI |
| Entry point | 1 package có trường `bin` | 6 crate có `src/main.rs`; `ENTRYPOINT` trong `Dockerfile` |
| File lớn ở gốc | `yarn.lock` 15.282 dòng, `CHANGELOG.md` 3.043 dòng | `Cargo.lock` 5.885 dòng, `ruff.schema.json` 5.652 dòng |

Điều rút ra:

1. **Không bao giờ đưa danh sách file thô vào context.** Danh sách dài 7.285 và 11.353 dòng. Chỉ đưa số file theo từng thư mục, tính bằng lệnh: cấp một, rồi cấp hai cho các thư mục lớn.
2. **Lockfile, schema sinh tự động và changelog là những file lớn nhất ở gốc, và không file nào cần đọc.** Chỉ riêng việc có lockfile đã cho biết package manager.
3. **Cấu hình workspace mới cho biết đâu là package; có manifest thì chưa chắc là package.** Phần lớn trong 46 `pyproject.toml` của ruff là dữ liệu test, kể cả ở những thư mục không tên `tests` (ví dụ `crates/ty_completion_eval/truth/`).
4. **Có dự án lồng nhau nằm ngoài workspace gốc.** `compiler/` của React có manifest, workspace và file chỉ dẫn riêng. `CLAUDE.md` ở gốc ghi rõ điều này.
5. **Lệnh nằm rải rác.** Có lệnh trong file chỉ dẫn, script của manifest, và dòng `run:` của CI. Mục Lệnh chỉ có 25 dòng, nên phải chọn mỗi việc một lệnh.
6. **Entry point tìm được bằng dấu hiệu chung:** trường khai báo binary trong manifest, file `main` theo quy ước ở gốc package, `ENTRYPOINT` hoặc `CMD` của container.
7. **Tên file không phải ASCII bị git đặt trong ngoặc kép**, như 169 đường dẫn của ruff. `-c core.quotePath=false` bỏ được việc này.

### Thứ tự đọc và ngưỡng

Skill gọi các file theo nhóm (manifest, lockfile, cấu hình workspace, file build, workflow CI), không liệt kê tên công cụ (D13). Tên cụ thể chỉ xuất hiện trong ví dụ.

1. **Chốt mốc và kiểm tra an toàn**, theo hai mục bên dưới.
2. **Cây thư mục:** đếm số file theo thư mục cấp một. Liệt kê cấp hai cho các thư mục nhiều file nhất, trong giới hạn 40 dòng của mục Cấu trúc.
3. **File ở gốc:** liệt kê hết. Đọc các file khai báo project: manifest, cấu hình workspace, file build hoặc task runner, file ghim phiên bản toolchain, và file chỉ dẫn (`AGENTS.md`, `CONTRIBUTING`). File chỉ dẫn chỉ được đọc để lấy lệnh; quy tắc trong đó là việc của `rule-discovery`. README chỉ được đọc như ý định (1a).
4. **Kích thước:** file ≤ 200 dòng thì đọc hết. File dài hơn thì tìm phần cần dùng (khối script, khối workspace, target, tiêu đề về build và test) rồi đọc quanh chỗ khớp. Không đọc lockfile, file sinh tự động, changelog, code vendored hay minified, và blob trên 1 MB (kiểm bằng `git cat-file -s`).
5. **Package:**
   - Lấy package từ cấu hình workspace. Có tối đa 10 package thì mỗi package một dòng: tên, đường dẫn, mô tả lấy từ manifest. Nhiều hơn 10 thì mỗi mẫu glob một dòng, kèm số lượng và tối đa 5 ví dụ, ghi là "lấy mẫu".
   - Manifest ở độ sâu ≤ 2 mà không thuộc workspace là một dự án riêng. Ghi mỗi dự án một dòng, trỏ tới file chỉ dẫn của nó nếu có.
   - Manifest sâu hơn mà không thuộc workspace thì chỉ đếm, và ghi là "có thể là dữ liệu test".
6. **Lệnh:** mỗi việc một lệnh: cài đặt, build, test, test một ca, lint, format, kiểm tra kiểu, chạy. Nguồn được ưu tiên theo thứ tự: file chỉ dẫn của project, rồi script của manifest và target của file build, rồi dòng `run:` của CI. Lệnh chỉ thấy trong CI thì ghi là "CI chạy". Việc nào không có nguồn thì ghi "không tìm thấy", kèm những nơi đã tìm.
7. **Entry point:** dùng các dấu hiệu ở điểm 6 phần trên.
8. **Ranh giới:** chỉ ghi ranh giới mà project khai báo, như cấu hình giới hạn import giữa các module, hoặc tài liệu kiến trúc nêu các tầng. Không tự suy ra.
9. **Báo phạm vi đã đọc:** phần nào đọc hết, phần nào lấy mẫu, phần nào bỏ qua (lockfile, dữ liệu test, dự án lồng nhau).

**`.gitignore`:** khi đọc tại SHA, `git ls-tree` chỉ liệt kê file được theo dõi, nên file bị ignore tự động vắng mặt. Khi đọc working tree, dùng `ls-files` với các cờ ở bảng dưới. Khi thư mục không phải repository git, đọc `.gitignore` ở gốc như dữ liệu để bỏ qua các đường dẫn trong đó, và ghi rằng `.gitignore` chỉ được áp dụng một phần.

### Chạy git trên repository không đáng tin

Thử nghiệm dùng một repository có `.git/config` thù địch: `core.fsmonitor`, `core.hooksPath` cùng hook trong `.git/hooks/`, filter `clean`, `smudge` và `process` được gán qua `.gitattributes`, `diff.external`, `textconv`, `log.showSignature` cùng `gpg.program`, và `core.pager`. Mỗi cơ chế trỏ tới một script vô hại, chỉ tạo một file đánh dấu.

| Lệnh | Chạy chương trình ngoài? |
| --- | --- |
| `git rev-parse --show-toplevel --is-inside-work-tree --is-shallow-repository`, `git rev-parse --verify --quiet HEAD^{commit}` | Không |
| `git config --list --show-origin --show-scope` | Không |
| `git ls-tree -r -l --full-tree <sha>` | Không |
| `git cat-file -p <sha>:<path>`, `git cat-file -s`, `git show <sha>:<path>` | Không |
| `git diff --name-status -M <a> <b>`, có hoặc không có `--no-ext-diff --no-textconv` | Không |
| `git diff <a> <b>` (in nội dung) | **Có:** `diff.external`, `smudge` |
| `git log -1 --format=%H` trên commit có chữ ký | **Có:** `gpg.program`. Thêm `--no-show-signature` thì không |
| `git ls-files` | **Có:** `core.fsmonitor`. Thêm `-c core.fsmonitor=false -c core.hooksPath=/dev/null` thì không, kể cả `--others --exclude-standard` |
| `git status --porcelain` | **Có:** `core.fsmonitor`, `clean`, hook `post-index-change` |
| `git -c core.fsmonitor=false status --porcelain` | **Có:** `clean`, hook `post-index-change` |
| `git -c core.fsmonitor=false -c core.hooksPath=/dev/null status --porcelain` | **Có khi có filter:** `clean` chạy hay không tùy trạng thái index. Không có filter thì không |
| `git -c core.hooksPath=/dev/null worktree add --detach <dir> <sha>` | **Có:** `core.fsmonitor`, `smudge` |

**Quyết định** (`rule-discovery`, `project-bootstrap` và `project-sync` dùng lại đúng như vậy):

1. **Lệnh đầu tiên** là `git -C <dir> rev-parse --show-toplevel`, để nhận ra các trường hợp ở mục sau.
2. **Đọc config như dữ liệu, trước mọi lệnh khác:** chạy `git config --list --show-origin --show-scope` và giữ các dòng có scope `local` hoặc `worktree`, tức config đi theo repository. Ngoài ra liệt kê các file không có đuôi `.sample` trong thư mục hook (`git rev-parse --git-path hooks`). Khóa cần báo là những khóa chạy một chương trình hoặc đổi nơi git đọc: `core.fsmonitor`, `core.hooksPath`, `filter.*`, `diff.external`, `diff.*.textconv`, `diff.*.command`, `merge.*.driver`, `core.pager`, `pager.*`, `core.editor`, `core.sshCommand`, `core.askPass`, `credential.helper`, `gpg.program`, `gpg.*.program`, `log.showSignature`, `core.worktree`, `include.*`, `includeIf.*`, và `alias.*` bắt đầu bằng `!`. Báo khóa, giá trị và file chứa nó. Không xóa, không sửa config.
3. **Chỉ dùng các lệnh "Không" trong bảng trên**, luôn kèm `-c core.quotePath=false`. Các lệnh `log` luôn kèm `--no-show-signature`. Các lệnh `diff` luôn kèm `--no-ext-diff --no-textconv`, dù đã thử thấy không cần, để phòng trường hợp đổi phiên bản git.
4. **Lệnh đọc working tree** (`ls-files`, `status`) luôn kèm `-c core.fsmonitor=false -c core.hooksPath=/dev/null`. Chỉ chạy `status` khi bước 2 không thấy `filter.*` nào. Nếu có filter, đừng chạy `status`: báo rằng không kiểm tra được thay đổi chưa commit mà không chạy filter đó, và ghi rằng kết quả chỉ mô tả SHA.
5. **Không bao giờ:** `worktree add`, `checkout`, `switch`, `stash`, `diff` in nội dung, hay bất kỳ lệnh ghi nào. Cũng không sửa config git của người dùng: gặp lỗi "dubious ownership" thì dừng và báo, không thêm `safe.directory`.

`-c core.hooksPath=/dev/null` mới chỉ được thử trên Linux. Trên Windows, cần thử lại trước khi tuyên bố skill hỗ trợ.

### Đọc tại SHA

- **Chốt SHA:** `git rev-parse --verify --quiet HEAD^{commit}` trả SHA đầy đủ. Nếu SHA được truyền vào thì kiểm bằng `<sha>^{commit}`. Ngày cho mốc lấy bằng `git log -1 --no-show-signature --format=%cI <sha>`.
- **Liệt kê:** `git -c core.quotePath=false ls-tree -r -l --full-tree <sha>`. Kết quả được ghi vào một file tạm ngoài repository, rồi chỉ đưa các con số tổng hợp vào context (điểm 1 ở trên). Cột kích thước dùng cho ngưỡng 1 MB.
- **Đọc:** `git cat-file -p <sha>:<path>`. Lệnh này trả nguyên blob: không qua filter, không qua textconv.
- **Các loại mục đặc biệt trong cây:**
  - Mode `120000` là symlink: `cat-file` trả về đường dẫn đích, không đi theo nó, nên không thể đọc ra ngoài repository. Ghi lại đích, không đọc.
  - Mode `160000` là submodule: liệt kê, không đọc.
  - Blob là con trỏ LFS: ghi rằng nội dung không có trong repository.
- **Không dùng worktree.** Thử nghiệm cho thấy `worktree add` vẫn chạy `core.fsmonitor` và `smudge`, kể cả khi đã tắt hook.

**Nhận ra khi không có SHA:**

| Trường hợp | Dấu hiệu | `project-analysis` gọi riêng | `project-bootstrap`, `project-sync` |
| --- | --- | --- | --- |
| Không phải repository git | `rev-parse` thoát mã 128, "not a git repository" | Đọc thư mục bằng công cụ đọc file của agent, không dùng git. Ghi rõ kết quả mô tả thư mục, không gắn với commit nào, và `.gitignore` chỉ được áp dụng một phần | Dừng (specs) |
| Repository chưa có commit | `rev-parse --git-dir` thành công, `--verify HEAD^{commit}` thoát mã 1 | Đọc working tree theo bước 4 ở trên, ghi rõ không có commit | Dừng, không tự commit (specs) |
| Thư mục nằm trong một repository cha | `--show-toplevel` khác thư mục được yêu cầu | Hỏi người dùng: phân tích repository cha, hay chỉ thư mục đó (đọc tại SHA, giới hạn bằng `-- <path>`) | Hỏi như vậy trước khi chốt SHA |
| Clone nông | `--is-shallow-repository` trả `true` | Vẫn đọc tại SHA bình thường. Chỉ những gì cần lịch sử mới bị ảnh hưởng (sync khi mốc cũ không còn trong clone) | Như bên trái |
| Thư mục thuộc người dùng khác | Lỗi "dubious ownership" | Dừng và báo. Không thêm `safe.directory` | Như bên trái |

### Phạm vi: path alias và `.env.example`

- **Path alias:** bỏ ở v0.1. Entry point được tìm qua manifest, không qua import, nên không cần alias.
- **`.env.example`:** không vào context, vì thông tin về môi trường thuộc phần người viết ([rule-standard C4](../../core/standards/rule-standard.md#c4-what-only-people-write)). Analysis có thể nêu tên các biến trong câu trả lời, như một gợi ý cho phần người viết. Nó không bao giờ đọc `.env` hay giá trị của biến.

### Nơi đặt cách làm dùng chung

Theo Agent Skills, một skill chỉ đọc được file trong thư mục của chính nó. Đề xuất:

- Bản gốc của hai mục "Chạy git trên repository không đáng tin" và "Đọc tại SHA" nằm ở `skills/project-analysis/references/git-reading.md`, viết ở 1c.
- `rule-discovery`, `project-bootstrap` và `project-sync` mỗi skill mang một bản sao y hệt. Dòng đầu của mỗi bản sao ghi bản gốc nằm ở đâu, giống cách `skill-evaluator/references/case-format.md` làm với Skill Standard.
- Phase 8 kiểm tra các bản sao vẫn giống bản gốc, bằng `diff`.

> **Cập nhật 2026-12-08:** theo tiêu chuẩn B7, các lệnh trong `git-reading.md` đã được chuyển thành [`scripts/git-read.sh`](../../skills/project-analysis/scripts/git-read.sh), có test [`evals/git-read.test.sh`](../../tests/skills/project-analysis/git-read.test.sh). Người duy trì đã duyệt ngày 2026-12-08 ([project-intelligence/tasks.md](../openspecs/project-intelligence/tasks.md), mục B7). Bản gốc vẫn ở `project-analysis`. Script được chép giống hệt sang 14 skill, không còn chỉ 3, và các bản sao được so bằng `sha256sum` thay cho `diff`. `git-reading.md` giữ nguyên tên các mục, nhưng giờ chỉ nói lệnh nào cần chạy và mã thoát của nó.
