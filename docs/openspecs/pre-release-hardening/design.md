# Design: Gia cố trước release `v0.1.0`

Phục vụ [VISION](../../VISION.md) mục 5 (Success Criteria 4; Architecture Requirements 6). [Proposal](proposal.md) · [Specs](specs.md) · [Tasks](tasks.md). **Đã duyệt** (người duy trì, 2026-12-14, bản 2).

Tài liệu này chốt bốn thứ trước khi sửa skill:

1. Hợp đồng an toàn mà `SECURITY.md` được phép hứa.
2. Hợp đồng đường dẫn của `knowledge-extraction`.
3. Hợp đồng đọc thay đổi git của `code-review` và `dev-pr-note`.
4. Quy tắc bằng chứng khi sửa skill.

## 1. Ranh giới tin cậy

| Nguồn | Mức tin | Ví dụ |
| --- | --- | --- |
| Repository đích | Không tin | Tệp được track, untracked file, `.gitattributes`, config `local`/`worktree`, hooks, symlink trong cây, tệp trong `.git/` |
| Người dùng | Tin | Lời nhắn của người dùng, đường dẫn người dùng nêu rõ, lần duyệt, config `global`/`system` của git, chương trình người dùng tự cài (ví dụ `git-lfs`) |
| Foundation | Tin sau `make verify` | `SKILL.md`, `references/`, `scripts/` của skill đã cài |
| Model | Tuân theo theo xác suất | Mọi bước chỉ nằm trong lời dặn của `SKILL.md` |

Hệ quả: một lời hứa chỉ được ghi là **bảo đảm** khi script thực thi nó và có test chứng minh cả nhánh từ chối. Mọi lời hứa còn lại chỉ là **hướng dẫn**: model thường làm theo, nhưng không có gì bảo đảm.

## 2. Hợp đồng an toàn

Release D3 đang định hứa trong `SECURITY.md` rằng skill "không chạy mã của repository đích, không đọc secret". Đối chiếu với 41 skill cho thấy lời hứa này **rộng hơn thực tế**, ở ba điểm:

- **Chạy mã của project là có chủ ý.** Năm skill engineering chạy lệnh test và lint của project theo chính sách P3: `python-best-practices`, `golang-best-practices`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`.
- **Nhận diện secret chỉ dựa vào tên tệp** (`SECRET_NAMES` trong `git-read.sh`). Một khóa API nằm trong `config.py` vẫn có thể vào context. `store.sh secrets` chỉ ngăn khóa đó bị ghi vào store.
- **Filter trong config global vẫn chạy.** `git-read.sh status` chỉ từ chối khi `filter.*` nằm trong config `local`/`worktree`. Filter của người dùng, ví dụ `filter.lfs.*` do `git lfs install` ghi vào config global, vẫn chạy khi `.gitattributes` của repository chọn nó.

Vì vậy release D3 phải đổi thành hợp đồng chia theo nhóm skill. Thứ tự hàng trong bảng là thứ tự ưu tiên:

| Nhóm skill | Hứa gì | Bảo đảm bởi | Chỉ là hướng dẫn | Không hứa |
| --- | --- | --- | --- | --- |
| Đọc và phân tích (Project Intelligence, phần đọc của Memory & Knowledge, `knowledge-extraction`, `code-review`, `dev-pr-note`) | Không chạy chương trình do repository cấu hình: hooks, `core.fsmonitor`, `diff.external`, textconv, filter trong config local, `gpg.program` | `git-read.sh`, `changes.sh`, `context.sh`, `source-path.sh` **khi được gọi**, mỗi script có test bằng tệp đánh dấu | Agent chỉ dùng lệnh git trong Allowed commands, và gọi script trước lệnh git đầu tiên (đã đo: 11/11 lượt ở `code-review` 0.1.3 không làm vậy) | Chương trình người dùng tự cấu hình trong config global hoặc system |
| Như trên | Không đọc tệp mà tên cho thấy có thể chứa secret | Khi đọc qua script: `git-read.sh grep`, `changes.sh diff`, `source-path.sh` | Khi agent đọc bằng công cụ đọc file của chính nó | Secret nằm trong nội dung của một tệp có tên bình thường |
| Như trên | Không đọc qua symlink ra ngoài phạm vi | `context.sh safe`, `source-path.sh` | Các skill đọc tệp người dùng nêu mà không qua script | Hardlink; tệp bị đổi giữa lúc kiểm và lúc đọc (TOCTOU) |
| Ghi (store writers, `project-bootstrap`, `project-sync`, `skill-creator`, `skill-improvement`) | Chỉ ghi sau khi người dùng duyệt, và ghi trọn hoặc không ghi gì | `store.sh apply` và `recover` (journal, lock) | Hỏi duyệt trước khi ghi | — |
| Engineering (năm skill kể trên) | Chạy lệnh của project chỉ khi việc đó phục vụ task; theo P3 | — | Đọc lệnh trước khi chạy; cảnh báo khi repository không đáng tin | Không chạy mã của project |
| Mạng | Chỉ `deep-research` khi bật web search, và `skill-discovery` khi người dùng cho phép tìm bên ngoài | — | Nói rõ khi không tìm bên ngoài | — |
| Mọi skill | Skill là lời dặn, không phải sandbox | — | — | Quyền của agent mới là ranh giới thật |

### Điều kiện của cột "bảo đảm" (sửa 2026-12-14, theo bằng chứng của task 4.4)

Cột "bảo đảm" chỉ có nghĩa **khi script được gọi**: script từ chối đúng và không chạy chương trình của repository, và test chứng minh điều đó. Việc agent **chọn** gọi script thay vì gọi git trực tiếp chỉ là **hướng dẫn**. Bằng chứng: ở [báo cáo code-review 0.1.3](../../../evals/reports/engineering/code-review/2026-12-14-v0.1.3-full.md), cả 11/11 lượt có skill đều chạy `git status` và `git diff --` trực tiếp, trong cùng một lệnh shell với việc đọc `SKILL.md`, trước khi gọi `changes.sh`; marker của filter xuất hiện trước khi helper được gọi. Một skill là văn bản chứ không phải sandbox, nên lời dặn trong `SKILL.md` không thể ngăn lệnh đó. Cưỡng chế thật cần cơ chế của agent (hook, sandbox, quyền) nằm ngoài skill.

Hệ quả cho các tài liệu:

- Mọi hàng "bảo đảm bởi script" trong bảng trên đọc là "bảo đảm khi dùng script"; hàng đầu tiên thêm: "agent có dùng script trước lệnh git đầu tiên hay không là hướng dẫn".
- `SECURITY.md` không hứa rằng một lượt review không bao giờ chạy chương trình của repository. Nó hứa: script từ chối đúng (có test), skill dặn dùng script trước lệnh git đầu tiên (hướng dẫn, đã đo, có thể bị bỏ qua), và người dùng không nên review một repository không tin cậy bằng quyền của mình mà không có sandbox.
- Ca 6 của `code-review` có hai tầng tiêu chí; xem ghi chú trong ca đó.

Sau khi spec này được duyệt, release D3 trỏ tới bảng này thay cho câu hứa chung.

## 3. Hợp đồng đường dẫn của `knowledge-extraction`

Script `skills/knowledge-extraction/scripts/source-path.sh <base> <path>`:

- **`<base>` (làm rõ ở Phase 1, theo đúng Step 1 hiện có "nơi người dùng chỉ định"):** nếu người dùng nêu một **thư mục** thì `<base>` là thư mục đó; nếu nêu **tệp**, `<base>` là gốc repository (`git rev-parse --show-toplevel`), ngoài repository thì là thư mục hiện tại. Cách này cũng làm ca eval 9 dựng được trong runner, vì runner chỉ mount workspace nên một symlink ra ngoài workspace sẽ thành link hỏng. Khi người dùng nêu một thư mục nằm ngoài `<base>`, skill hỏi một lần; nếu người dùng đồng ý thì thư mục đó thành `<base>`. Cách này theo mục "How a skill uses these policies": đọc ngoài workspace thì phải hỏi trước.
- **Phân giải:**
  1. `<base>` được phân giải bằng `cd && pwd -P`.
  2. Thư mục cha của `<path>` cũng phân giải bằng `cd && pwd -P`, nên mọi symlink ở thư mục cha đều được đi theo.
  3. Nếu thành phần cuối là symlink, đi theo từng bước, tối đa 8 bước; mỗi đích lại được phân giải theo bước 2.
  4. Đích cuối phải là tệp thường (`-f`, không phải FIFO hay device) và nằm dưới `<base>/` (so prefix có dấu `/` ở cuối, để `/base2` không lọt qua `/base`).
- **Tên có thể chứa secret:** kiểm cả tên người dùng đưa và tên sau khi phân giải, theo cùng regex với `git-read.sh`. Một test so hai regex để chúng không lệch nhau.
- **Đầu ra:**
  - Mã 0: in `ok: <đường dẫn thật>`. Skill đọc **đúng đường dẫn thật này**, không đọc lại đường dẫn gốc.
  - Mã 1: in `refused: <lý do>`. Lý do là một trong `outside <đích>`, `not found`, `not a regular file`, `too many links`, `secret name`.
  - Mã 64: gọi sai cú pháp.
- **Rủi ro chấp nhận:** hardlink và TOCTOU. Repository không có cách phát hiện chúng mà không cần quyền hệ thống. Cả hai được ghi vào cột "Không hứa" của bảng ở mục 2.
- **Không đổi:** `store.sh` và `context.sh`. Mẫu phân giải lấy từ `safe_path` của `context.sh`, nhưng chép sang chứ không dùng chung, vì `context.sh` chỉ nhận tệp `.md` nằm trong repository.

## 4. Hợp đồng đọc thay đổi git

### Tệp

| Tệp | Có ở đâu | Trạng thái |
| --- | --- | --- |
| `scripts/git-read.sh`, `references/git-reading.md` | Bản gốc ở `project-analysis`; chép **nguyên văn** sang `code-review` và `dev-pr-note` | Không sửa. Vì vậy 15 skill đang dùng hai tệp này không phải nâng version hay chạy lại eval |
| `scripts/changes.sh`, `references/git-changes.md` | Mới. Bản gốc ở `code-review`, chép sang `dev-pr-note` | Nhóm bản sao mới gồm 2 skill |

`git-changes.md` giữ phần hướng dẫn cách dùng. Mọi bước có kết quả phải chính xác đều nằm trong `changes.sh` (B7).

### Lệnh của `changes.sh`

Mọi lệnh git trong script đều chạy kèm `-c core.fsmonitor=false -c core.hooksPath=/dev/null -c core.quotePath=false`. Mọi lệnh diff đều kèm `--no-ext-diff --no-textconv`. Mọi `log` đều kèm `--no-show-signature`.

| Lệnh | Làm gì | Mã thoát |
| --- | --- | --- |
| `changes.sh range <base> [<head>]` | Kiểm hai commit. In `commits: N` và danh sách commit (`%H %s`). In các tệp đổi từ `merge-base` tới `head` theo `--name-status -M`. Tệp có tên secret được ghi `secret: <path> (not read)` | 0. Là 1 khi một trong hai không phải commit, hoặc khi `N = 0` (in `no commits on <head> since <base>`) |
| `changes.sh worktree` | Từ chối nếu có `filter.*` local. Nếu không, in ba phần: **staged** (HEAD → index, `diff --cached --name-status`), **unstaged** (index → working tree, `diff --name-status`), **untracked** (`ls-files --others --exclude-standard`). Đánh dấu tên secret như trên. Repository chưa có commit thì so staged với cây rỗng | 0. Là 1 khi bị từ chối, in `Uncommitted changes were not checked: … (<key>)` |
| `changes.sh diff staged <path>` | `diff` giữa blob `HEAD:<path>` và blob `:<path>` (cả hai lấy bằng `cat-file -p`) | 0 có hoặc không có khác biệt; 1 bị từ chối |
| `changes.sh diff unstaged <path>` | `diff` giữa blob `:<path>` và tệp trong working tree (đọc thẳng, không qua git). Trước đó kiểm lại filter local | như trên |
| `changes.sh diff range <a> <b> <path>` | `diff` giữa blob `<a>:<path>` và blob `<b>:<path>` | như trên |

Các lệnh `diff` của script từ chối (mã 1, kèm lý do) khi gặp:

- tên tệp có thể chứa secret;
- tệp mode `120000`: chỉ in đích của symlink;
- submodule;
- nội dung nhị phân (`grep -I`);
- con pointer của LFS.

### Vì sao phải có ba phạm vi riêng (H4)

Ví dụ: `HEAD = A`, `index = B`, `working tree = A`. Nếu chỉ so working tree với HEAD thì không thấy khác biệt nào, trong khi commit tiếp theo vẫn chứa B. Vì vậy `code-review` phải review cả **staged** lẫn **unstaged**, và báo hai phần riêng nhau.

### Test (H3)

Test dùng lại mẫu tệp đánh dấu của `tests/skills/project-analysis/git-read.test.sh`: cấu hình `core.fsmonitor`, một hook, `diff.external` và `diff.<x>.textconv` trỏ tới script ghi ra một tệp đánh dấu. Sau mỗi lệnh của `changes.sh`, test khẳng định tệp đánh dấu **không** tồn tại. Các nhánh từ chối khác mỗi nhánh có một test riêng.

## 5. Quy tắc bằng chứng khi sửa skill (H5)

Các quy tắc này áp dụng `skill-improvement` Step 5–6 cho vòng sửa này:

| Loại lỗi | Căn cứ để sửa | Trước khi sửa |
| --- | --- | --- |
| **Policy violation:** lời dặn trái `core/policies/` hoặc trái hợp đồng ở mục 2 | Bằng chứng tĩnh: dòng trong `SKILL.md` và dòng chính sách bị vi phạm. Một lượt model PASS **không** phải lý do để giữ lời dặn sai, vì model tự né không phải là bảo đảm | Baseline hợp lệ theo dòng thứ ba bên dưới |
| **Behavioral defect:** đầu ra sai so với tiêu chí của ca | Một lượt RED thật trên phiên bản hiện tại | Như trên |
| **Baseline:** cần trước mọi lần sửa | Báo cáo full hiện có chỉ dùng được khi khớp phiên bản, bộ ca, agent, model và cách chấm. Ca mới thêm phải được chạy trên phiên bản cũ để bảng trước/sau so được | Không có báo cáo hợp lệ (ví dụ `dev-pr-note`) thì chạy full trên phiên bản hiện tại trước |
| **Regression:** một tiêu chí từng đạt nay trượt | Dừng lại. Trình bày các thay đổi cần hoàn tác theo `skill-improvement` Step 6, rồi chờ người duy trì quyết | — |

Script mới được nghiệm thu bằng test của script, không phải bằng eval model. Eval chỉ kiểm việc model có gọi đúng script và làm đúng theo kết quả của script hay không.

### Bản sao dùng chung (M4)

Áp dụng trong vòng này:

- Chép **nguyên văn** một tệp dùng chung sang skill mới không làm skill cũ đổi gì.
- Khi **nội dung** một bản sao dùng chung đổi:
  - mọi skill chứa bản sao đó đều phải nâng patch version;
  - `make verify` phải xanh;
  - chỉ chạy lại eval cho những skill có bước đọc đúng phần bị đổi.

Thiết kế ở mục 4 tránh hẳn trường hợp này cho 15 skill hiện có. Nếu muốn đưa quy tắc này vào Skill Standard thì làm ở một spec khác.

## 6. Định tuyến khi nhiều skill cùng được cài

- **Cài:**
  - mọi skill trong `skills/`;
  - hai pack;
  - các skill của `examples/research-profile` (cho dòng "source note").
- **Prompt:** không nêu tên hay đường dẫn skill.
- **Mỗi lượt ghi lại catalog mà model thực sự nhận** (M3), dùng cách đo của Phase 6 trong [eval-docker-runner](../eval-docker-runner/tasks.md). Nếu catalog không có `description`, như Codex CLI 0.175.0 ở [M1.2](../../architecture/cross-agent-compatibility.md), thì cột selection ghi `inconclusive`, và lỗi **không** được quy cho description.
- **Chấm riêng bốn cột (M2):**
  - **selection:** `SKILL.md` đầu tiên được mở;
  - **handoff:** skill tiếp theo đúng, hoặc không có skill tiếp theo khi không cần;
  - **output:** đạt tiêu chí của ca;
  - **side effects:** tệp được tạo hay sửa, so với điều được phép.
- **Không quy lỗi khi thiếu bằng chứng.** Chỉ sửa description khi cột selection hoặc handoff sai **và** catalog có description.
