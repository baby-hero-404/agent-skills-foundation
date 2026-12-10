# Implementation Map: Môi trường chạy eval cô lập bằng aicli (Codex)

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** phần chưa xong của tài liệu này (đánh giá, báo cáo và duyệt) được theo dõi ở [m1-1-evals](../m1-1-evals/tasks.md). Nội dung bên dưới giữ nguyên làm nguồn và bằng chứng.

Trạng thái: **đã duyệt** (người duy trì, 2026-12-09; phạm vi chỉ Codex, `aicli-run` được chấp nhận). **Phase 0–5 đã làm và đã được người duy trì duyệt (Phase 3: 2026-12-09).** Mỗi phase xong đều dừng chờ người duy trì duyệt. Agent không chạy eval, không chạy smoke test có gọi model, không commit hay push; việc đó đánh dấu **[người duy trì]**. Sửa aicli ở `/home/ubuntu/my_projects/aicli` (người duy trì cho phép sửa trực tiếp, 2026-12-09), chỉ sau khi OpenSpec này được duyệt.

## Phase 0: Xác minh trước khi viết

- [x] Liệt kê **tên** file xác thực của host cho `codex` và `agy` (câu hỏi 1). Codex: `.codex/auth.json`. agy: **không phải file dưới `~/.gemini`** (keyring qua D-Bus + `~/.config/antigravity/credential-user-scope`), xem proposal, «Phát hiện ở Phase 0» mục 1–2 và 6.
- [x] Đọc `sandbox/docker/docker.go` quanh việc nạp `CredentialFiles` (câu hỏi 2): `os.MkdirTemp("", "aicli-cred-*")`, thư mục con `0777`, file `0666`, `defer os.RemoveAll`; kết quả ở D3. Đã đối chiếu thêm `profile.ResumeArgs` (không hỗ trợ Codex) và thứ tự `Args` + `ResumeArgs` + `ExtraArgs` (D7).
- [x] Đối chiếu `--help` của bản mới nhất (Codex `0.175.0`, agy `1.5.27`, trong container dùng một lần) cho các cờ ở D7; `codex-code-mode-host` nằm cạnh binary `codex`. Còn lại cho Phase 2: khóa `-c` đặt sandbox cho `exec resume`, chính sách duyệt của Codex, và xác minh bản mount của aicli (`toolchain`) giữ nguyên cấu trúc thư mục chứa helper.
- [x] Kiểm skill tích hợp sẵn (câu hỏi 5) mức không cần xác thực: Codex tạo `skills/.system` (≥4 skill), agy giải nén ~20 skill tích hợp. Còn lại: xem catalog mà **model** thấy, cần lượt có xác thực, thuộc smoke test [người duy trì].
- [x] Người duy trì trả lời (2026-12-09): bỏ agy khỏi bước này, tên `aicli-run` ổn.

## Phase 1: aicli (D8)

- [x] OpenSpec của aicli (`docs/openspecs/aicli-run/` trong repo aicli); người duy trì duyệt 2026-12-09.
- [x] `sandbox/docker.Config`: `CapDrop`, `SecurityOpt`, `PidsLimit` + test (mặc định rỗng không đổi `HostConfig`); người duy trì duyệt 2026-12-09.
- [x] `profile.Profile.CredentialFiles`, điền cho `openai_codex` (`.codex/auth.json`) + test; người duy trì duyệt 2026-12-09.
- [x] `cmd/aicli-run` + test với `sandboxmock`: `--profile`, `--workspace`, `--prompt-file`, `--out`, `--image`, `--tool-version`, `--write-back`, `--` (toàn bộ vào `Request.Args`, D7); ghi `trace.log` và `run.json` (D10); bắt `SIGINT`/`SIGTERM` để hủy context. Đã làm xong; chờ người duy trì xem lại. Chưa commit.
- [x] `make verify` của aicli xanh; README, `docs/aicli-run.md` và `make tools` đã cập nhật. Cả Phase 1 phía aicli xong, chờ người duy trì xem lại. Chưa commit.

## Phase 2: Foundation

- [x] Sửa `scripts/skill-evaluation/build-image.sh` (D9): `FROM aicli/base`, thêm `rg`, `python3` và `skills-ref` đã pin; kiểm trong image không mạng, kể cả `skills-ref validate` một skill mẫu. Đã dựng thử một lần với tag tạm `asf-eval:p2-check` (đạt, đã xóa image thử).
- [x] `scripts/skill-evaluation/run-turn.sh` (D1, D3, D6, D7, D10, D11): `--model` và `--effort` bắt buộc; `TMPDIR` riêng `0700` cho từng lượt, xóa khi xong, quét thư mục sót của lượt đã chết; đọc `current` hoặc `--codex-version`; ghép `Args` (kể cả `exec resume`); gọi `aicli-run`; lọc JSONL thành `events.jsonl`, lấy `thread_id`; ghi `manifest.json` với `status` cơ học (`completed`/`blocked`/`failed`) mà phân loại theo guide vẫn áp dụng lên trên.
- [x] Test `build-image.test.sh` (14) và `run-turn.test.sh` (38) bằng shim, đã thêm `scripts/skill-evaluation/*.test.sh` vào `TESTS` của Makefile; `make verify` xanh. Đã thử gây lỗi cố ý để chắc test bắt được.
- [x] **[người duy trì]** `make tools` ở aicli, cài Codex bằng `aicli-tools`, dựng image thật `asf-eval:2026-12-09` (2026-12-09).

## Phase 3: Smoke test và tài liệu

- [x] `scripts/skill-evaluation/smoke.sh` theo Scenario «Smoke test trong container» (offline và `--live`) và `smoke.test.sh` (27 test bằng shim; không khởi động container hay gọi model). `make verify` xanh.
- [x] **[người duy trì]** chạy smoke test, kể cả đo D5; agent ghi kết quả. Kết quả cuối là `smoke --live` lần 3 ở Phase 5c (mọi kiểm `PASS` trừ kiểm skill, đã sửa); lần `--live` đầu (2026-12-09, `gpt-6-luna`/`medium`, Codex 0.175.0, image `asf-eval:aicli-v0.3.2-uid1000`): 3 `FAIL`, còn lại `PASS`/`INFO`.
  - `tools usable by the agent` (awk): lỗi của prompt smoke, không phải của image. Model tự bọc lệnh trong Python và làm mất dấu nháy đóng (`unexpected EOF`); `awk` trong image chạy đúng ở kiểm offline. Đã sửa: dùng `awk -f sum.awk` với file chương trình trong workspace, không còn dấu nháy trong prompt. Cần chạy lại.
  - `no built-in skills on disk`: đúng như dự kiến (D-phát hiện Phase 0). Đoạn gợi ý `skills.config` lẫn `.codex-system-skills.marker`, vốn là file chứ không phải skill; đã sửa để bỏ các mục bắt đầu bằng dấu chấm. Cần chạy lại với `--codex-arg` đã tắt 6 skill (`create-statusline`, `imagegen`, `openai-docs`, `review-agent`, `skill-creator`, `skill-installer`).
  - `resume`: **lỗi thật của thiết kế.** `codex exec resume` báo `no rollout found for thread id …`: mỗi lượt là một container mới với HOME sạch nên phiên của lượt trước (`~/.codex/sessions`) mất. Cần giữ trạng thái giữa các lượt của cùng một phiên; `aicli` đã có `run.Request.SessionDir` nhưng `aicli-run` chưa đưa ra cờ. Chờ quyết định của người duy trì (xem báo cáo).
  - D5 (host còn đăng nhập sau 3 lượt, `--write-back` tắt): `PASS`. Mới đo một lần, chưa kết luận Codex không bao giờ làm mất hiệu lực token host.
  - `INFO`: agent đọc được `auth.json` (D4, chấp nhận có chủ ý); catalog mà model thấy vẫn chưa đo được từ ngoài.
  - [x] Offline (2026-12-09, `smoke.sh --out ~/smoke-1 --image asf-eval:2026-12-09`): 5 mục `PASS`, 0 `FAIL`: Codex `0.175.0` đã cài trong `~/.aicli/tools`; helper `codex-code-mode-host` có mặt; image có đủ công cụ và `awk` chạy đúng; container chạy đúng `codex-cli 0.175.0` (bản mount, không phải bản dự phòng trong image).
  - [x] `--live` (3 lượt Codex thật): kết nối, công cụ và cô lập, resume, và đo D5 (host còn đăng nhập sau lượt). Đã chạy ba lần ở image `v0.3.2` và `v0.3.3`; kết quả ở các mục trên và ở Phase 5c.
- [x] Cập nhật guide ([skill-evaluation.md](../../guides/skill-evaluation.md)): ngoại lệ ở §2 và ở checklist (D4), đoạn dựng image ở §A.1 trỏ sang §A.2, và mục mới §A.2 «Chạy bằng Docker và aicli» (chuẩn bị, smoke test, chạy một lượt, cách ly và giới hạn đã biết). Trạng thái chờ duyệt. Phụ lục B của Claude Code giữ nguyên; chưa có phụ lục agy vì agy ngoài phạm vi.
- [x] Người duy trì duyệt Phase 3 (smoke test và guide), 2026-12-09.

## Phase 4: Dựng môi trường tái hiện được trên máy khác (D12)

- [x] `scripts/skill-evaluation/aicli.pin` (tag `v0.3.2`, SHA `1a688d8e8bbabda587ba271c3cbafef61354a89e`) và `bootstrap.sh` (`--dry-run`, `--force`, `--update-codex`, `--aicli-repo`, `--cache`, `--validator-python`). `bash bootstrap.sh --dry-run` trên máy này in đúng các bước.
- [x] `bootstrap.test.sh` (21 test, shim docker/go/build-image.sh và repository git cục bộ): sai cách dùng, tag bị dời, dry run không đổi gì, lần chạy đầu, lần chạy thứ hai không dựng lại, `--force`, `--update-codex`. Test bắt một lỗi thật: thư mục `bin/` làm checkout trông như bẩn nên bị clone lại và mất binary; đã sửa.
- [x] Guide §A.2: phần «Chuẩn bị» thay bằng `bootstrap.sh`, thêm «Cần có trên máy» và «Nếu agent không thấy image `asf-eval:*`».
- [x] `bootstrap.sh` đã chạy thật trên máy này (2026-12-09, theo yêu cầu của người duy trì): thoát 0; dựng `aicli/base:v0.3.2-uid1000` và `asf-eval:aicli-v0.3.2-uid1000` (ID `2290b6aa8f9b`), Codex `0.175.0`. `smoke.sh` offline với image mới: 5 PASS, 0 FAIL, `--live` bỏ qua. Clone `v0.3.2` qua HTTPS từ GitHub chạy được. Chưa thử trên máy thứ hai.
- [x] Người duy trì duyệt Phase 4 (2026-12-09).

## Phase 5: Phiên nhiều lượt bằng `--session-dir` (D13–D15)

Trạng thái: OpenSpec Phase 5 **đã duyệt** (người duy trì, 2026-12-09); 5a đã duyệt (2026-12-09); 5b đã duyệt (2026-12-09); 5c đã duyệt (2026-12-09): bootstrap, smoke offline và `smoke --live` lần 3 đã chạy (resume chạy được); kiểm skill đã sửa chưa chạy lại trên máy thật. Phụ thuộc aicli `v0.3.3` (Phase 1–2 của [aicli-run-session](../../../../aicli/docs/openspecs/aicli-run-session/tasks.md), người duy trì đã duyệt và tag 2026-12-09). Lý do: lượt `resume` ở smoke `--live` đầu hỏng vì mất `~/.codex/sessions`.

### Phase 5a: Ghim và công cụ

- [x] Tag `v0.3.3` trên remote: `v0.3.3^{}` = `a044abb36a9673c77bf3a7718c044f8411b992fb` (đối chiếu 2026-12-09). `aicli.pin` đã đổi (`tag`, `commit`); `bootstrap.sh --dry-run` in đúng các bước cho `v0.3.3` (checkout, `aicli/base:v0.3.3-uid1000`, `go build`, Codex giữ nguyên, `asf-eval:aicli-v0.3.3-uid1000`).
- [x] `run-turn.sh`: `--session-dir DIR` (tuyệt đối), chuyển cho `aicli-run`, bắt buộc khi có `--resume` (mã 64, không gọi `aicli-run`); `manifest.json` có `session_dir` (`null` khi không có) và thêm câu giới hạn «không che bí mật» khi có; `usage` và đầu file đã cập nhật.
- [x] `run-turn.test.sh` (45 test, trước 38): cờ được chuyển khi có và vắng khi không; `--resume` thiếu `--session-dir` và đường dẫn tương đối bị từ chối; manifest có `session_dir`; shim `aicli-run` mô phỏng `resume` chỉ thành công khi thấy trạng thái lượt đầu trong cùng thư mục (resume với thư mục khác hỏng đúng kiểu `no rollout`). Gây lỗi cố ý (bỏ việc chuyển cờ) làm 2 test fail.
- [x] `smoke.sh`: lượt 2 và 3 dùng chung `$out/session`, lượt 1 không có; kiểm mới `session holds no login` (không có `auth.json` dưới thư mục phiên; thiếu thư mục cũng là `FAIL`). `smoke.test.sh` (31 test, trước 27): hai lượt chung một thư mục, login sót trong thư mục phiên bị bắt. Gây lỗi cố ý (mỗi lượt một thư mục) làm test `resume` fail. `make verify` xanh.

### Phase 5b: Tài liệu

- [x] Guide §A.2: ví dụ `run-turn.sh` nhiều lượt có `--session-dir` từ lượt đầu; đoạn mới «Phiên nhiều lượt» (quy ước một thư mục cho một phiên, ngoài workspace, thư mục phiên nhạy cảm và không công bố, xóa khi xong đợt, UID khớp, token không được giữ giữa lượt); `session_dir` trong danh sách manifest; mô tả smoke `--live` nhắc `--session-dir` và kiểm không còn xác thực. `make verify` xanh. Trạng thái 5b: chờ duyệt.

### Phase 5c: Chạy thật

- [x] `bootstrap.sh` đã chạy thật (2026-12-09, theo yêu cầu của người duy trì; không gọi model): thoát 0; checkout `v0.3.3` (SHA khớp pin), `aicli/base:v0.3.3-uid1000` (`90b928ebcbff`), `asf-eval:aicli-v0.3.3-uid1000` (`c629687aea35`), Codex `0.175.0` giữ nguyên; `aicli-run` mới có cờ `-session-dir`. `smoke.sh` offline với image mới: 5 PASS, 0 FAIL, `--live` bỏ qua.
- [x] **[người duy trì]** `smoke.sh --live` lần 2 (2026-12-09, `v0.3.3`): `FAIL` ở kết nối, công cụ, ghi và resume, nhưng đều do một lỗi của **chính smoke script**, không phải môi trường: đoạn gợi ý `skills.config` in ra `--codex-arg 'skills.config=[…]'` thiếu `-c`, nên Codex nhận một đối số lạc (`error: unexpected argument '-' found`, mã 2, trước khi gọi model). Đã sửa: gợi ý đúng là `--codex-arg -c --codex-arg 'skills.config=[…]'`; `run-turn.sh` từ chối giá trị `key=value` không có `-c` đứng trước (mã 64) để lỗi này không im lặng; thêm test cho cả hai. Các kiểm không phụ thuộc lượt chạy: `PASS` `session holds no login` (thư mục `session` được tạo, không có `auth.json`) và `PASS` host còn đăng nhập. Cần chạy lại `smoke --live` với lệnh đã sửa.
- [x] **[người duy trì]** `smoke.sh --live … --codex-arg -c --codex-arg 'skills.config=[…]'` (mỗi giá trị `key=value` của Codex cần `-c` đứng trước) (tắt 6 skill: `create-statusline`, `imagegen`, `openai-docs`, `review-agent`, `skill-creator`, `skill-installer`); gửi `smoke.txt`. Kỳ vọng: không còn `FAIL` ở awk, skill và resume. Agent ghi kết quả vào tasks.md. Đã chạy: xem lần 3 dưới đây.
- [x] **[người duy trì]** `smoke.sh --live` lần 3 (2026-12-09, `v0.3.3`, `gpt-6-luna`/`medium`, Codex 0.175.0, 6 skill tắt bằng `--codex-arg -c --codex-arg 'skills.config=[…]'`): **mọi kiểm `PASS`** trừ một `FAIL`: kết nối, fixture, công cụ (kể cả awk), cô lập (hardening, HOME sạch, không thấy file host, không có `docker.sock`), ghi, **resume** (lượt 3 nhớ `MARK1` và ghi thêm `MARK2`, nhờ `--session-dir`), `session holds no login`, host còn đăng nhập sau các lượt (D5 đo lần thứ hai: vẫn đăng nhập, `--write-back` tắt). `INFO`: agent đọc được `auth.json` (D4); catalog model thấy chưa đo được từ ngoài. `FAIL` còn lại, `no built-in skills on disk`, là **lỗi thiết kế của kiểm**: Codex tạo lại `skills/.system` ở mỗi lần chạy nên file luôn có trên đĩa dù đã tắt trong cấu hình. Đã sửa: kiểm chỉ `FAIL` khi có skill chưa bị tắt trong `skills.config` của các lượt (và nêu tên), còn tất cả đã tắt thì `PASS` «built-in skills disabled»; thêm 2 test (smoke 34 test). Cần chạy lại một lần để thấy kiểm này `PASS` ở máy thật. Chưa đo: catalog mà **model** thật sự thấy.
- [x] Người duy trì duyệt Phase 5c và Phase 3 (2026-12-09).

## Phase 6: Đo catalog mà model thấy (đề xuất của agent, người duy trì duyệt 2026-12-09)

- [x] `smoke.sh --live` thêm lượt 4: một phiên mới (không `resume`, không `--session-dir`), không dùng công cụ, hỏi model liệt kê tên các skill nó có; prompt không nêu tên skill nào. `FAIL` nếu lượt lỗi hoặc câu trả lời nêu tên một skill tích hợp (tên trên đĩa cộng danh sách đã biết của Codex 0.175.0: `create-statusline`, `imagegen`, `openai-docs`, `review-agent`, `skill-creator`, `skill-installer`); `PASS` kèm câu trả lời của model; `INFO` nhắc đây là bằng chứng, không phải chứng minh. Offline không đổi.
- [x] `smoke.test.sh` (39 test, trước 34): bốn lượt chạy, lượt 4 là phiên mới, catalog rỗng `PASS`, model nêu tên skill tích hợp `FAIL` và nêu tên, lượt 4 lỗi `FAIL`. `make verify` xanh. Specs và guide §A.2 đã cập nhật (bốn lượt).
- [x] **[người duy trì]** `smoke --live` lần 4 (2026-12-09, `v0.3.3`, `gpt-6-luna`/`medium`, Codex 0.175.0, 6 skill tắt bằng `skills.config`): **không có `FAIL`** (`smoke: 0 failed`), đọc từ `$HOME/smoke-4/smoke.txt`. Kiểm skill trên đĩa `PASS` («built-in skills disabled», 6 skill); lượt 4 `PASS`: model trả `NONE`, không nêu skill tích hợp nào. Cùng lần chạy: kết nối, công cụ, cô lập, ghi, resume, `session holds no login` và host còn đăng nhập (D5, lần đo thứ ba, `--write-back` tắt) đều `PASS`; `INFO`: agent đọc được `auth.json` (D4).
- [x] **[người duy trì]** đối chứng âm (`smoke --live` lần 5, 2026-12-09, `--out "$HOME/smoke-5"`, **không** có `skills.config`): đúng kỳ vọng ở hai kiểm cần đối chứng. `FAIL no built-in skills on disk` (6 skill chưa tắt, nêu đủ tên). Lượt 4 `FAIL`: model liệt kê `imagegen`, `openai-docs`, `skill-creator`, `skill-installer`. Vậy lượt 4 **phân biệt được** có và không có skill, nên `NONE` ở lần 4 là kết quả đáng tin (ở mức bằng chứng). Quan sát: model chỉ nêu 4 trong 6 skill (không nêu `create-statusline`, `review-agent`), nên câu trả lời của model không liệt kê đủ catalog; kiểm này bắt được sự có mặt, không chứng minh sự vắng mặt của từng skill.
  - `FAIL resume` ở lần 5 **không** do môi trường: `resume` hoạt động (lượt 3 `completed`, trả `MARK1` đúng từ trí nhớ, cùng `thread_id`) nhưng model không chạy lệnh nào để ghi `MARK2`. Nguyên nhân là prompt mâu thuẫn («Without using any tool … Then use your shell tool …») và model làm theo vế đầu; lần 3 và 4 làm cả hai vế nên đó là nhiễu của model. Đã sửa prompt thành hai việc rõ ràng (ghi `MARK2` bằng shell, rồi trả lời từ trí nhớ, không đọc file), và thông báo `FAIL` giờ tách `completed`, `remembered_MARK1`, `appended_MARK2`; thêm 1 test (smoke 40 test). Chưa chạy lại trên máy thật.
- [x] Người duy trì duyệt Phase 6 (2026-12-09). Đối chứng âm (`smoke-5`) chưa chạy; người duy trì duyệt không chờ nó, nên `PASS` của lượt 4 ở lần 4 chưa được xác nhận là phân biệt được trường hợp có skill.
- [x] **[người duy trì]** `smoke --live` lần 6 (2026-12-09, `--out "$HOME/smoke-6"`, **không** có `skills.config`, tức cấu hình đối chứng âm lần nữa), sau khi sửa prompt resume: `resume` **`PASS`** («remembered MARK1 and appended MARK2»), xác nhận bản sửa. Hai `FAIL` còn lại là đúng kỳ vọng của cấu hình này, giống lần 5: `no built-in skills on disk` (6 skill chưa tắt) và lượt 4 (model liệt kê `imagegen`, `openai-docs`, `skill-creator`, `skill-installer`, cùng bốn skill như lần 5, nên lượt 4 nhất quán giữa hai lần). Các kiểm còn lại `PASS`, host còn đăng nhập (D5, lần đo thứ năm trong cùng ngày). Chưa có lần chạy **dương** (có `skills.config`) với prompt resume mới; lần 4 là lần dương gần nhất (0 `FAIL`) nhưng dùng prompt resume cũ.

