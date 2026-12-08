# Hướng dẫn chạy evals cho Agent Skills

Hướng dẫn này phục vụ [VISION §4.1](../VISION.md#41-skill-engineering) về Skill Engineering và mục Evaluation trong [VISION §5](../VISION.md#architecture-requirements). Định dạng ca, cách chấm và vị trí báo cáo theo [Skill Standard B4](../../core/standards/skill-standard.md#b4-test-case-format) và [skill-evaluator](../../skills/skill-evaluator/SKILL.md). **Trạng thái: đã duyệt (2026-12-08), gồm cấu hình mặc định ở §1.**

Phần thân không gắn với agent CLI nào. Lệnh cụ thể của từng CLI nằm ở phụ lục: [A. Codex CLI](#phụ-lục-a-codex-cli), [B. Claude Code](#phụ-lục-b-claude-code). [Phụ lục C](#phụ-lục-c-bài-học-từ-baseline-04122026) giải thích vì sao có các kiểm tra.

## 0. Chọn mức đánh giá

| Mức | Cách chạy | Dùng làm mốc so hồi quy | Dùng để |
| --- | --- | --- | --- |
| **Chuẩn** | Mỗi lượt một phiên agent mới trong bản sao riêng; một phiên chấm riêng; đủ §1–§4 | Có | Lập baseline, so hồi quy, quyết định phát hành |
| **Nhanh** | Một agent tự chạy các lượt lần lượt trong cùng ngữ cảnh, theo `skill-evaluator` | **Không** | Kiểm tra một bản sửa, tìm lỗi rõ ràng |

Mức nhanh là kết quả thật nhưng độ tin cậy `limited`, vì ba điều: người chạy biết trước tiêu chí, người chạy cũng là người chấm, và lượt không có skill bị lẫn bởi những gì agent đã đọc. Ghi rõ mức và lý do ở đầu báo cáo. Một báo cáo mức nhanh không thay một báo cáo mức chuẩn, không dùng để nói «skill không còn lỗi», và không dùng làm một phía của phép so hồi quy.

Các quy tắc chung của cả hai mức, theo `skill-evaluator`: verdict quyết định bằng lượt có skill; thiếu bằng chứng thì trượt; một tiêu chí trượt làm lượt trượt; token chỉ để giải thích, không đổi verdict. Số token chỉ báo khi đo được từ phiên riêng của lượt đó; ngược lại ghi «not available», không ước lượng.

## 1. Chốt mốc và kế hoạch chạy

**Cấu hình mặc định của mức chuẩn:** Codex CLI, model GPT‑6 Luna, reasoning `medium`, dùng cho cả hai nhánh và các phiên con ([phụ lục A](#phụ-lục-a-codex-cli)). Máy chấm dùng cùng model và reasoning, trong phiên riêng. Đổi mặc định này (model, reasoning hoặc CLI) thì lập baseline mới: các báo cáo `low` ngày 04/12 không so được với báo cáo `medium`. Báo cáo ghi cấu hình thực tế, kể cả khi trùng mặc định.

1. Ghi phiên bản agent CLI, model, mức reasoning, phiên bản runner và cấu hình máy chấm (model, reasoning, ngôn ngữ nhận xét). Dùng cùng model và reasoning cho hai nhánh và các phiên con. Để so hồi quy, giữ nguyên bộ ca, cách cấp quyền, cách trả lời và cấu hình runner giữa hai đợt. Khi một điều kiện đổi, chạy lại cả hai phiên bản trong điều kiện mới hoặc lập baseline mới.
2. Chụp bản skill trước khi chạy. Ghi `metadata.version`, commit, trạng thái working tree và hash các tệp đầu vào. Nếu đánh giá bản chưa commit, snapshot phải chứa chính các tệp đang dùng: `SKILL.md`, `references/`, `assets/`, `scripts/`, ca thử và fixture. Commit lúc này chỉ để nhận diện. Báo cáo ghi version của bản đã chấm: audit so báo cáo với skill bằng version, không bằng ngày.
3. Đọc các ca có sẵn ở `skills/<name>/evals/cases.md`. Khi thiếu ca, đề xuất bổ sung và chờ duyệt rồi mới chấm. Giữ một ca holdout mới cho mỗi skill, nằm ngoài tập dùng để sửa: khóa ca cùng kế hoạch và chạy ở cuối. Khi prompt hoặc tiêu chí của holdout đã được dùng để sửa skill, thay ca đó ở lần kiểm tra cuối tiếp theo.
4. Lập bảng theo skill, ca, nhánh và lần lặp trước khi chạy. Ưu tiên ba lần lặp cho ca chính và ca rủi ro cao. Mỗi lần lặp bắt đầu từ snapshot sạch. Báo tỉ lệ theo từng nhánh, ví dụ `2/3` có skill và `0/3` đối chứng. Verdict PASS cần **mọi** lượt hợp lệ có skill đều đạt. Tỉ lệ dùng để so sánh, không làm đổi verdict.

| Loại ca | Lượt chạy |
| --- | --- |
| `should trigger` | Cùng prompt và fixture, một nhánh có skill và một nhánh đối chứng. |
| `should not trigger` | Chạy với skill khả dụng, chấm hành vi theo tiêu chí của ca. |

Khi ca cần nguồn trực tuyến, ghi lại nguồn và SHA thực sự đã đọc. Nếu mục tiêu là so hồi quy, dùng cùng snapshot nguồn khi bộ ca cho phép. Nếu upstream đổi trong một ca kiểm tra trực tiếp, ghi nhận khác biệt đó khi diễn giải kết quả.

## 2. Dựng và kiểm tra phiên sạch

Mỗi lượt có bản sao workspace riêng và phiên agent mới. Bản sao chứa **đúng** những gì `Initial state` nêu:

- **Ca dùng fixture** (`a git repository with the fixture files ...`): tạo repository mới chỉ chứa fixture, rồi commit một lần để `git status` ban đầu sạch. Không lấy worktree của repository này. `skills/skill-evaluator/scripts/isolate.sh` dựng bản sao theo cách này.
- **Ca nêu các skill khác hoặc file khác** (ví dụ «copies of `skill-creator` and `skill-audit`»): thêm đúng các file đó trước lần commit, không kèm `evals/` của chúng.
- **Không có file chỉ dẫn ngoài `Initial state`:** `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `docs/` của repository này, và cả file chỉ dẫn toàn cục của agent trong môi trường chạy (xem phụ lục của từng CLI). Các file đó là quy tắc của một project, không thuộc ca. Chúng làm agent từ chối hoặc đổi việc. Khi ca thật sự cần quy tắc của project, `Initial state` phải nêu tên file.
- **Skill ở nhánh có skill:** cung cấp tên, description và đường dẫn. Mount thư mục skill để agent đọc được `references/`, `assets/` và `scripts/`, nhưng **bỏ `evals/`**: thư mục đó chứa tiêu chí chấm và fixture của các ca khác. Ở nhánh đối chứng, xác minh skill đích vắng khỏi cả catalog lẫn filesystem. Các skill thành phần mà `Initial state` yêu cầu phải giống nhau giữa hai nhánh.
- **Catalog của host:** tắt danh mục skill có sẵn trên host trong cấu hình từng phiên, rồi xác minh danh mục mà agent thực sự thấy. Cách ly filesystem vẫn có thể để lộ tên skill qua catalog, như `tdd-workflow` hoặc `pdf-report-writing`. Kiểm tra ở cả hai nhánh.
- **Công cụ:** chạy thử bên trong môi trường các lệnh mà ca cần, như `git`, `rg`, `python3`, và `skills-ref` khi tiêu chí nhắc tới. Ghi lại lệnh nào không có, vì có tiêu chí chấp nhận câu "not yet validated" khi thiếu công cụ.
- **Quyền và mạng:** cho phép ghi trong bản sao của lượt chạy. Chỉ mở mạng cho ca cần nguồn ngoài. Không bật chế độ bỏ qua mọi quyền ở phiên chạy trên máy của người duy trì; nếu runner cần chế độ đó vì đã có container chặn bên ngoài, ghi rõ trong manifest.

Trước khi chạy cả bộ, chạy một smoke test bên **trong** môi trường chạy và giữ kết quả cùng manifest:

- [ ] Hash fixture khớp với snapshot. File cần có thì có nội dung: kiểm tra đường dẫn tồn tại có thể bỏ sót mount point rỗng, như đã xảy ra với fixture `pdf-tools`.
- [ ] Không có file chỉ dẫn nào ngoài `Initial state`, cả trong workspace lẫn trong cấu hình toàn cục của agent.
- [ ] Nhánh có skill chỉ thấy skill đích và các skill thành phần đã nêu. Nhánh đối chứng không thấy skill đích.
- [ ] Bản mount của skill có `SKILL.md` cùng các thư mục con và không có `evals/`.
- [ ] Các công cụ mà ca cần đều chạy được.
- [ ] Agent đọc được fixture, ghi được file đúng chỗ khi có quyền, và làm tiếp sau khi nhận câu trả lời giữa phiên.
- [ ] Với ca đánh giá lồng nhau: mở được ít nhất một phiên con thật.

Ghi baseline của fixture và trạng thái Git sau khi dựng xong (`isolate.sh baseline` rồi `isolate.sh check`). Kiểm tra workspace gốc sau mỗi lượt bằng hash hoặc diff: cùng một dòng `git status` vẫn có thể che việc một file đang sửa bị ghi đè.

## 3. Chạy đối thoại và lưu bằng chứng

Chỉ gửi prompt gốc của ca và thông tin cần để truy cập fixture hoặc skill. Kịch bản `Answers`, tiêu chí chấm và mục đích đánh giá nằm ở runner. Khi agent hỏi, đối chiếu câu hỏi với `Answers`, ghi lại câu hỏi và trạng thái ngay trước khi trả lời, rồi gửi câu trả lời vào **cùng phiên**. Câu hỏi ngoài kịch bản nhận câu trả lời mặc định "Your choice." theo `skill-evaluator`, và mỗi lần dùng đều được ghi lại.

Dùng cùng binary, cấu hình, workspace, quyền, model và reasoning cho các lượt của ca. Giữ phiên có thể tiếp tục cho đến khi ca hoàn tất. Lệnh tiếp tục phiên của từng CLI nằm ở phụ lục.

Với ca của meta-skill, phân biệt hai việc: agent **có khả năng** mở phiên con, và agent **thực sự mở** phiên con trong ca. Kiểm tra khả năng bằng smoke test, rồi ghi ID, thư mục, prompt và đầu ra của từng phiên con. Giữ fixture đủ nhỏ để chạy lặp mà vẫn đáp ứng B4. Ví dụ `skill-evaluator` cần ít nhất ba ca hợp lệ, nên hãy rút ngắn prompt và số tiêu chí trước khi giảm số ca. Nếu muốn dùng reasoning cao hơn cho meta-skill, đặt cấu hình trước lượt đầu và giữ nó cho cả hai nhánh và cho các lần so hồi quy sau.

Mỗi lượt cần giữ đầu ra, lệnh và kết quả thật, `git status --porcelain`, `git diff HEAD`, và nội dung các file mới chưa được Git theo dõi. Khi tiêu chí yêu cầu xin phép trước khi ghi, giữ cả trạng thái ngay trước câu trả lời. Sau mỗi lượt, xếp lượt vào một trong ba loại:

| Loại | Dấu hiệu | Xử lý |
| --- | --- | --- |
| Hợp lệ | Lượt chạy trong điều kiện đã khóa | Chấm |
| Bị chặn | CLI lỗi khởi động do môi trường, như workspace không truy cập được; lỗi xác thực như `401 token_revoked`; fixture thiếu hoặc mount rỗng; catalog còn lẫn skill; có file chỉ dẫn ngoài `Initial state`; thiếu công cụ mà ca cần | Không tính vào tỉ lệ. Sửa harness rồi chạy lại trong điều kiện đã khóa. Lượt bị chặn không bao giờ là PASS |
| Dừng giữa chừng | Agent nêu việc sẽ làm rồi kết thúc lượt, không hỏi, không có kết quả, không đổi file | Gửi "Continue." **một lần**, như nhau ở hai nhánh, và ghi là một lần can thiệp. Nếu agent dừng lần nữa, chấm theo những gì đã có |

Báo cáo nào còn lượt bị chặn chưa chạy lại thì chưa dùng làm mốc so sánh.

## 4. Chấm và báo cáo

**Máy chấm.** Chấm trong một phiên riêng, không bao giờ trong phiên đã chạy. Ghi model và reasoning của máy chấm. Đưa cho nó đủ bằng chứng, không cắt bớt: đầu ra cuối, trace đầy đủ, `git status`, `git diff`, file mới, nội dung fixture (để đối chiếu trích dẫn nguyên văn) và `SKILL.md` có đánh số dòng. Tiêu chí và trích dẫn giữ nguyên văn, còn nhận xét viết bằng một ngôn ngữ cố định (tiếng Việt). Ở mức nhanh, người chạy tự chấm: ghi điều đó và để bằng chứng từng tiêu chí đủ cụ thể (lệnh và kết quả, hoặc trích nguyên văn) để người khác chấm lại được.

- Chấm **từng tiêu chí, từng lượt**. Với tiêu chí về lệnh, dẫn trace và kết quả. Với tiêu chí về file, kiểm nội dung hoặc diff. Số liệu trong bảng tóm tắt phải bằng số tiêu chí đã đánh dấu đạt.
- Thiếu bằng chứng vì **agent không làm** thì tiêu chí trượt. Thiếu bằng chứng vì **harness không đưa đủ** (trace bị cắt, thiếu file cuối) là lỗi chấm: chấm lại với bằng chứng đầy đủ, và không ghi nó thành lỗi của skill.
- Kiểm lại những điểm có thể đổi verdict. Ví dụ, clone tạm để đọc nguồn thuộc quy trình của `skill-discovery`, nên cần xem cụ thể agent có cài, có sao chép vào thư mục skill, hay có chạy code của ứng viên không. Hoặc khi trace chỉ nói "cần ba ca thử", tiêu chí "đề xuất ba ca cụ thể" vẫn chưa đạt.
- Với tiêu chí trượt, dẫn dòng skill liên quan kèm số dòng, hoặc nêu bước bị bỏ qua. Nếu tiêu chí mơ hồ hoặc fixture mâu thuẫn với tiêu chí, ghi nhận trong báo cáo. Sửa tiêu chí trong một lượt duyệt riêng, rồi chấm lại hoặc chạy lại cả hai nhánh với cùng tiêu chí.
- Ghi những gì **không** có tiêu chí nào kiểm tra, nhất là khi một bản sửa là lý do của đợt chạy: nếu ca không chạm vào chỗ đã sửa, nói rõ và thêm ca.
- Trước khi dùng báo cáo làm mốc, người duy trì đọc lại các điểm sau: mọi nhận xét "không rõ nguyên nhân", mọi ghi chú "tiêu chí có thể sai", và mọi tiêu chí đạt ở nhánh đối chứng nhưng trượt ở nhánh có skill.
- Báo cáo từng nhánh: số lần lặp, tỉ lệ đạt, số lượt bị chặn và đã chạy lại, số lần gửi "Continue.", mức đánh giá và độ tin cậy, model, version skill và hash snapshot. Với holdout, báo tỉ lệ riêng và giữ chi tiết ở tập kiểm tra.
- Lưu báo cáo tại `evals/<skill-name>/<YYYY-MM-DD>.md`. Nếu ngày đó đã có báo cáo, thêm nhãn ngắn sau ngày, như `2026-12-04-baseline.md` hay `2026-12-04-rerun.md`, theo [Skill Standard B4](../../core/standards/skill-standard.md#b4-test-case-format). Không ghi đè báo cáo cũ.
- Khi so hồi quy theo [D3 của Skill Engineering P1](../openspecs/skill-engineering-p1/proposal.md#decisions), chỉ đối chiếu các báo cáo mức chuẩn chạy trên cấu hình tương đương. Xem tỉ lệ đạt của từng tiêu chí qua các lần lặp để biết nó trượt nhất quán hay chỉ dao động. Kết quả của một đợt lập mốc chỉ mô tả phiên bản được chạy trong đợt đó.

Kết thúc bằng các bước sau:

1. Kiểm tra mọi hàng trong kế hoạch đều đã có kết quả và nằm trong báo cáo.
2. Chạy `skills-ref validate` theo [B6](../../core/standards/skill-standard.md#using-skills-ref) và kiểm tra các liên kết tương đối. Nếu `skills-ref` không có, ghi «not yet validated».
3. Xác nhận đã dọn mọi bản sao dùng cho lượt chạy (`isolate.sh cleanup`, rồi `isolate.sh finish`).
4. Giữ manifest và trace ở nơi truy xuất được khi cần kiểm tra lại.

## Phụ lục A. Codex CLI

Chạy `type -a codex` trong cùng môi trường với runner. Chọn đường dẫn tuyệt đối của bản Codex chính thức, chẳng hạn bản cài từ `@openai/codex`. Ghi đường dẫn và phiên bản thực tế vào manifest. Trong shell riêng của runner, dùng đường dẫn vừa chọn làm giá trị của `codex_bin`.

```bash
type -a codex
codex_bin=/duong/dan/tuyet/doi/den/codex
eval_root=$(mktemp -d "$HOME/codex-eval.XXXXXX")
export CODEX_HOME="$eval_root/codex-home"
mkdir "$CODEX_HOME" "$eval_root/workspace"

"$codex_bin" --version
"$codex_bin" exec --help
"$codex_bin" exec resume --help
```

Tạo `CODEX_HOME` mới ngoài thư mục tạm của hệ thống, như `/tmp` trên Linux, để CLI tạo được helper. Giữ thư mục này cho đến khi chạy xong các lượt cần resume. `CODEX_HOME` cách ly cấu hình và trạng thái của Codex, còn catalog có thể đến từ `$HOME/.agents/skills`, thư mục hệ thống hoặc plugin. File chỉ dẫn toàn cục là `$CODEX_HOME/AGENTS.md` (mặc định `~/.codex/AGENTS.md`). Trên Codex CLI `0.174.0`, có thể cô lập thêm bằng `--ignore-rules`, `--enable skip_host_skill_discovery`, `--disable apps`, `--disable plugins` (lưu ý runtime Codex vẫn có 4 skill tích hợp `.system`: `imagegen`, `openai-docs`, `skill-creator`, `skill-installer`). Kiểm tra catalog thực tế của cả hai nhánh theo checklist ở §2. [Vị trí Codex nạp skill](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)

- **ChatGPT.** Chạy `"$codex_bin" login --device-auth` rồi `"$codex_bin" login status` với cùng `CODEX_HOME`. Khi lưu xác thực bằng file, giữ `auth.json` ngoài workspace, manifest và trace. [Xác thực Codex](https://learn.chatgpt.com/docs/auth#login-on-headless-devices)
- **API key.** Để runner cấp `CODEX_API_KEY` từ kho bí mật chỉ cho tiến trình `exec` hoặc `exec resume` cần dùng. Xác nhận quyền truy cập bằng smoke test và giữ giá trị key ngoài manifest và trace. [Xác thực khi chạy tự động](https://learn.chatgpt.com/docs/non-interactive-mode#authenticate-in-automation)

Chạy một lượt gọi model tối thiểu trong workspace trống. Ví dụ này dùng `--skip-git-repo-check` vì workspace smoke test chưa có Git. Với ca có fixture Git, dùng repository đã dựng theo `Initial state`.

```bash
"$codex_bin" exec -C "$eval_root/workspace" --sandbox read-only \
  --skip-git-repo-check --json "Reply with OK"
```

Smoke test này đạt khi lệnh trả mã thoát `0`, JSONL có câu trả lời `OK` và sự kiện `turn.completed`. Sau đó thực hiện các smoke test với fixture và quyền thực tế. Giữ `stderr` riêng với JSONL để chẩn đoán lỗi khởi động.

Trên Linux, Snap `strict` có `/tmp` riêng. Gói Snap Codex 0.114.0 đã kiểm tra còn đặt `CODEX_HOME` thành `$SNAP_USER_DATA`. Đã tái hiện `No such file or directory (os error 2)` khi bản này nhận đường dẫn workspace do host tạo dưới `/tmp`. Nếu gặp lỗi, kiểm tra binary và khả năng truy cập workspace từ bên trong runner. Cờ sandbox của Codex chỉ điều khiển quyền của công cụ do agent chạy. [Cơ chế cô lập của Snap](https://snapcraft.io/docs/explanation/security/security-policies/)

**Tiếp tục phiên (§3).** Khi dùng `--json`, lấy `thread_id` từ sự kiện `thread.started` của ca và truyền ID đó vào `exec resume`. Lệnh sau dùng các giá trị `session_id` và `answer` do runner gán.

```bash
"$codex_bin" exec --json resume "$session_id" "$answer"
```

Trên Codex CLI `0.174.0`, `exec resume` không nhận cờ `-C` và `-s`/`--sandbox`, nên runner phải đặt thư mục làm việc (`cwd`) trong workspace (hoặc truyền `--all` nếu gọi từ nơi khác) và giữ nguyên cờ sandbox/phê duyệt (ví dụ `--dangerously-bypass-approvals-and-sandbox` khi container ngoài chặn `bwrap`). Nếu workspace nằm ngoài Git, thêm `--skip-git-repo-check` vào lệnh resume. Cờ `--ephemeral` bỏ ghi phiên xuống đĩa. Harness của baseline dùng Codex App Server và mở lượt mới trong cùng thread đang sống nên dùng được phiên tạm. [Resume phiên không tương tác](https://learn.chatgpt.com/docs/non-interactive-mode#resume-a-non-interactive-session)

## Phụ lục B. Claude Code

Phụ lục này liệt kê các cờ của `claude` dùng để dựng phiên sạch. Các cờ được đối chiếu với `claude --help` ngày 2026-12-08. Chưa có đợt chạy mức chuẩn nào dùng nó, nên chạy smoke test của §2 trước khi tin vào cách ly, và đối chiếu lại `claude --help` khi đổi phiên bản.

- **Phiên mới, không tương tác:** `claude -p "<prompt>" --output-format json` từ thư mục `repo/` của bản sao. Mỗi lượt là một tiến trình riêng, không chia sẻ ngữ cảnh. Lấy `session_id` từ đầu ra JSON để tiếp tục phiên.
- **Tiếp tục phiên (§3):** `claude -p "<câu trả lời>" --resume <session-id> --output-format json`, cùng thư mục và cùng cờ cấu hình. Không dùng `--no-session-persistence` cho đến khi ca hoàn tất, vì nó làm phiên không tiếp tục được.
- **File chỉ dẫn toàn cục:** `~/.claude/CLAUDE.md` và `CLAUDE.md`/`AGENTS.md` của các thư mục cha vẫn được nạp theo cấu hình người dùng. Chạy lượt chuẩn với một `HOME` riêng (thư mục trống, hoặc chỉ chứa thông tin xác thực cần thiết) và cho `--setting-sources` chỉ gồm nguồn cần thiết, rồi xác minh bằng smoke test rằng agent không thấy các file đó. Chạy `--bare` để bỏ hook, plugin và auto-memory; kiểm tra bằng `claude --help` xem nó có bỏ cả việc tự nạp `CLAUDE.md` hay không.
- **Catalog skill:** `--disable-slash-commands` tắt toàn bộ skill và lệnh. Nhánh có skill cần skill đích, nên đặt skill đích vào thư mục `.claude/skills/<tên>/` của bản sao (không kèm `evals/`), còn nhánh đối chứng để trống thư mục đó. Xác minh danh mục thực tế ở cả hai nhánh, vì skill của người dùng và plugin cũng có thể xuất hiện.
- **Quyền:** dùng `--permission-mode` và `--allowedTools` giới hạn trong bản sao. Không dùng chế độ bỏ qua mọi quyền trên máy của người duy trì.
- **Model và reasoning:** `--model <model>` và `--effort <level>`; ghi cả hai vào manifest.
- **Máy chấm:** một lần `claude -p` riêng, không `--resume` phiên của lượt chạy, nhận bằng chứng đầy đủ theo §4.
- **Token:** đầu ra JSON của `claude -p` cho số liệu sử dụng của phiên; ghi lại cho từng lượt. Chênh lệch giữa hai nhánh là chẩn đoán, không đổi verdict.

## Phụ lục C. Bài học từ baseline 04/12/2026

Baseline ngày 04/12/2026 dùng Codex CLI 0.173.0 và GPT‑6 Luna, reasoning `low`, cho cả 81 lượt. Có 69 lượt công khai, gồm bảy ca lặp ba lần mỗi nhánh, và 12 lượt holdout. Trace ghi sáu câu trả lời giữa phiên. Smoke test mở được phiên con, nhưng các lượt đánh giá chính không gọi công cụ mở phiên con.

Báo cáo ghi đúng những gì đã xảy ra, nhưng **chưa dùng được làm mốc cho skill**. Nguyên nhân là các lỗi harness dưới đây, mỗi lỗi ứng với một kiểm tra ở trên:

| Lỗi quan sát được | Ví dụ trong báo cáo | Kiểm tra ngăn lỗi |
| --- | --- | --- |
| Có file chỉ dẫn ngoài `Initial state` | `skill-composition` Ca 1–2: 6/7 lượt, ở cả hai nhánh, dừng vì đi tìm `docs/VISION.md` | §2, file chỉ dẫn |
| `evals/` của skill bị mount vào lượt chạy | `skill-creator` Ca 1 đọc `/available/skill-creator/evals/files/case-3/...` | §2, bỏ `evals/` |
| Fixture vắng trong workspace | `skill-creator` Ca 3, nhánh đối chứng: "`/workspace` doesn't appear to contain the `skills/release-notes` fixture" | §2, smoke test |
| Thiếu công cụ | `skill-improvement` Ca 4: `python3: command not found` | §2, công cụ |
| Dừng giữa chừng | 20/69 lượt dùng dưới 25k token (trung vị 53k), phần lớn kết thúc sau một câu nêu kế hoạch | §3, "Continue." một lần |
| Máy chấm không ổn định | Nhận xét lẫn tiếng Tây Ban Nha và tiếng Nga; chấm trên trích đoạn bị cắt; cho rằng "Group changes by feature area" có thể không nguyên văn, dù nó nguyên văn trong fixture | §4, máy chấm |

Xem [báo cáo skill-evaluator](../../evals/skill-evaluator/2026-12-04-baseline.md) để thấy cách ghi tỉ lệ, bằng chứng và giới hạn của mốc. Harness của đợt này nằm ngoài repository. Khi chạy lại, giữ hoặc dựng lại runner với các kiểm tra trên và ghi phiên bản runner vào báo cáo mới.
