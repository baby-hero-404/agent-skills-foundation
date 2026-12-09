# Proposal: Môi trường chạy eval cô lập bằng aicli (Codex)

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 5 (Architecture Requirements 6, Evaluation) và mục 3, 4.1 (cách ly khi chạy). Nối tiếp [skill-evaluation.md](../../guides/skill-evaluation.md) mục 2, phụ lục A và B. |
| Liên quan | [skill-engineering-p0](../skill-engineering-p0/proposal.md) (`skill-evaluator`); [`build-image.sh`](../../../scripts/skill-evaluation/build-image.sh) hiện có; thư viện [aicli](https://github.com/baby-hero-404/aicli) (checkout cục bộ `/home/ubuntu/my_projects/aicli`). |
| Quy mô | Medium |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-09). Người duy trì chọn (2026-12-09): **phạm vi bước này chỉ có Codex**; Claude Code và Antigravity `agy` để sau; tên `aicli-run` được chấp nhận. Các Phase 0–5 đã làm và đã được người duy trì duyệt (Phase 3 duyệt 2026-12-09; trạng thái từng phase ghi trong [tasks.md](tasks.md)). Việc còn mở: chạy lại `smoke --live` cho kiểm skill đã sửa, và đo catalog mà model thấy. |

## Problem

Guide đã mô tả môi trường cách ly nhưng chưa có công cụ dựng nó:

- `build-image.sh` chỉ dựng image Codex, ghim cứng `0.173.0`, và phải đưa vào binary dựng sẵn từ host (bản mới nhất lúc kiểm là `0.175.0`).
- Chưa có cách đưa xác thực của host vào container mà không ghi vào image, workspace, manifest hay trace.
- Chưa có lệnh chạy một lượt trong container; người duy trì dựng tay mỗi lần (phụ lục E ghi các lỗi do dựng tay).
- Người duy trì muốn chạy với bản CLI mới nhất, nhưng báo cáo phải ghi đúng bản đã chạy.

## Làm gì với aicli

aicli là thư viện Go đã làm phần lớn việc này. Đối chiếu với mã nguồn (đọc ngày 2026-12-09):

| Cần | aicli đã có | Còn thiếu |
| --- | --- | --- |
| Chạy CLI trong container dùng một lần | `sandbox/docker` (container xóa sau lượt, `agent` không phải root, HOME của host không bao giờ được mount) | Cờ cứng hóa: `CapDrop`, `no-new-privileges`, giới hạn PID. `HostConfig` hiện chỉ có network, bộ nhớ, CPU và mount |
| Bản CLI mới nhất, không dựng lại image | `toolchain` + `aicli-tools setup`: cài bản mới nhất trong container với `npm --ignore-scripts`, mount chỉ đọc, `ToolVersions` để ghim từng lượt | Không |
| Đưa xác thực vào container | `run.Request.CredentialFiles` (nội dung theo đường dẫn tương đối với HOME, không qua build context). Runtime Docker **stage tạm trên đĩa host** trong lúc container chạy (D3) | Danh sách file xác thực của từng CLI: `profile.Profile` chỉ có `StateDirs` |
| Xác thực làm mới trong container | `Result.UpdatedCredentialFiles` trả file CLI đã ghi lại | Quyết định ghi ngược về host hay bỏ (D5) |
| Resume, trace | `Request.Args` do người gọi đặt tự do; `Result.Output` | Không có lệnh chạy một lượt (`cmd/` chỉ có `aicli-tools`). `ResumeArgs` không hỗ trợ Codex: resume của Codex là subcommand đặt **trước** prompt (D7) |
| Cờ riêng cho eval | | Profile `openai_codex` đặt sẵn `--full-auto` và không có JSONL (D7) |
| Công cụ của eval | `docker/base` có `bash`, `curl`, `git`, `make`, `patch`, `tini`, Node và tự nhận không quyết định toolchain | Ảnh mở rộng `FROM aicli/base` bên Foundation thêm `ripgrep`, `python3`, `skills-ref` (D9) |

## Goal

Một đường chạy cho cả hai CLI: **`aicli-tools setup` (bản mới nhất) → `aicli-run` đọc xác thực của host trong bộ nhớ, chạy một lượt trong container dùng một lần → ghi trace và manifest.** Kèm smoke test chạy trong container.

## Success

- Sau `aicli-tools setup`, một lệnh chạy một lượt cho `codex`, có resume (guide §3). Manifest ghi phiên bản **thật** của Codex (đọc từ bản được mount), ID image, commit của aicli.
- Xác thực không nằm trong image, workspace, manifest, trace hay log.
- Container chạy với `cap-drop ALL`, `no-new-privileges`, không mount HOME hay `docker.sock` của host.
- Phiên đăng nhập của host còn nguyên sau lượt chạy, hoặc được giữ nguyên nhờ ghi ngược (D5).
- Kiểm thử trong `make verify` không cần mạng, model hay xác thực thật (Foundation dùng `docker` giả; aicli dùng `sandboxmock`).

## Non-goals

- Không có bộ điều phối nhiều lượt (skill × ca × nhánh × lần lặp) và không có phiên chấm. Là bước sau.
- Không hỗ trợ Claude Code và Antigravity (`agy`) trong bước này (người duy trì chọn, 2026-12-09), dù aicli có profile cho cả hai. Lý do với agy: xác thực của agy trên máy này nằm ở keyring, không phải file copy được (Phát hiện ở Phase 0, mục 2). Thêm CLI sau nghĩa là thêm một profile, một bộ cờ ở `run-turn.sh` và, với agy, một cách cấp xác thực.
- Không chặn agent đọc xác thực bên trong container (D4).
- Không dùng `conversation`, `transport/httpapi`, `web/` của aicli.
- Agent không chạy eval và không chạy smoke test có gọi model: người duy trì chạy.
- Agent không commit hay push ở cả hai repository khi chưa được yêu cầu.

## Assumptions

- Linux có Docker (đã có 29.10.1). Go 1.27.3 đã có, để build `aicli-run` và `aicli-tools`.
- Xác thực của host là OAuth đã đăng nhập sẵn. Đường dẫn file tối thiểu chưa xác minh: Phase 0 chỉ liệt kê tên, không đọc nội dung.
- Foundation không import Go. Foundation chỉ gọi binary `aicli-run` và `aicli-tools` đã build từ một commit aicli được ghi lại.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | **«Mới nhất» được chốt khi chạy `aicli-tools setup`, không lúc chạy lượt.** Script chạy một lượt đọc phiên bản `current` của `codex` rồi truyền vào `ToolVersions`, nên cả đợt dùng đúng một bản dù có cron hay `janitor` cập nhật giữa chừng. Manifest ghi các phiên bản đó. Đổi phiên bản giữa đợt là đổi sandbox: thử lại hai nhánh của các ca bị ảnh hưởng (bảng «Thứ đã sửa» của guide). | Đo lường đòi cùng điều kiện cho hai nhánh. |
| D2 | Dùng `toolchain` của aicli để cài CLI, không tự viết bước cài. Kiểm hai điều trong Phase 0: bản mount của Codex có kèm helper `codex-code-mode-host`, và `aicli-tools setup` chạy trong `--image` là ảnh eval. Codex là gói npm `@openai/codex`. Foundation chỉ đối chiếu lại nguồn (R2). | Không lặp logic; aicli đã xử lý checksum, atomic, `--ignore-scripts`. |
| D3 | **Xác thực: `aicli-run` đọc file trong danh sách cho phép của host vào bộ nhớ, truyền qua `run.Request.CredentialFiles`.** Không có bước copy bằng shell. Danh sách cho phép đặt trong `profile.Profile` (trường mới, D8). Manifest chỉ ghi tên file. **Cần nói rõ:** runtime Docker của aicli vẫn ghi file ra đĩa host trong lúc container chạy: `os.MkdirTemp("", "aicli-cred-*")` (nằm trong `$TMPDIR`, mode `0700`), thư mục con `0777` và file `0666` để UID `agent` trong container đọc và ghi được, rồi `defer os.RemoveAll`. `defer` không chạy khi tiến trình bị `SIGKILL`, nên file xác thực có thể sót lại. Giảm thiểu: `aicli-run` bắt `SIGINT`/`SIGTERM` để hủy context cho `defer` chạy; `run-turn.sh` đặt `TMPDIR` riêng (`mktemp -d`, mode `0700`) khi gọi `aicli-run`, xóa nó khi xong và quét thư mục sót của lần trước khi bắt đầu. (Người duy trì chọn copy xác thực của host, 2026-12-09.) | Dùng đường đã có của aicli. Thư mục gốc của staging là `0700` nên người dùng khác trên host không đi vào được, nhưng file vẫn nằm trên đĩa nếu bị `SIGKILL`, nên không hứa «không có file xác thực trên đĩa». |
| D4 | **Container là ranh giới cách ly; chấp nhận agent đọc được xác thực bên trong.** Thêm cờ cứng hóa vào aicli (D8) và bật chúng khi chạy eval. Mạng mở để CLI gọi model. Rủi ro còn lại ghi vào manifest. Codex chạy với sandbox riêng của nó tắt (`--sandbox danger-full-access`), vì bubblewrap lồng trong Docker đã gây lỗi ở đợt `grill-me` 09/12. (Người duy trì chọn, 2026-12-09.) | **Mâu thuẫn với guide mục 2** («kể cả thông tin xác thực»): phải sửa guide, chờ duyệt. |
| D5 | **Làm mới token:** container làm mới token thì token trên host có thể mất hiệu lực (chưa kiểm chứng với bản mới nhất). `aicli-run` mặc định **không** ghi gì lên host; có cờ `--write-back` ghi `UpdatedCredentialFiles` về đúng file đã đọc, ghi nguyên tử, mode giữ nguyên. Smoke test do người duy trì chạy đo xem host còn đăng nhập sau một lượt không. Chỉ khi host mất đăng nhập mới cần bật cờ; nếu cờ cũng không đủ (hai tiến trình làm mới đồng thời) thì chuyển sang token riêng, ở bước sau. | Giữ ghi lên file xác thực của host là hành động người duy trì chọn bật; tránh khẳng định khi chưa kiểm. |
| D6 | Workspace của lượt dựng bằng [`isolate.sh`](../../../skills/skill-evaluator/scripts/isolate.sh) (có sẵn, nằm ở `skills/skill-evaluator/scripts/`, không phải `scripts/skill-evaluation/`); `aicli-run` nhận đường dẫn workspace đã dựng. Skill của ca nằm trong workspace, đã bỏ `evals/`. | Một nguồn dựng workspace. |
| D7 | **`aicli-run` đặt toàn bộ cờ sau `--` vào `run.Request.Args`** (thay thế `Args` của profile, có hỗ trợ `{prompt_file}`), không đẩy vào `ExtraArgs`. Lý do: `Args` của `openai_codex` cứng là `exec --full-auto …`, nên `exec --json` hay `exec resume <id>` không thể thêm ở cuối, và `profile.ResumeArgs` không hỗ trợ Codex. Hệ quả: (1) `run-turn.sh` tự ghép cả subcommand resume vào `Args` (`exec resume <thread_id> --json …`); `aicli-run` không có cờ `--resume` ở bước này; (2) khi `Args` bị thay, `registryRun` trong `run/run.go` trả chuỗi rỗng: nhãn profile gắn vào request sandbox mất, không ảnh hưởng `sandbox/docker`, nhưng phải ghi trong OpenSpec của aicli. **Trace:** `aicli-run` ghi nguyên `Result.Output` (stdout và stderr gộp, đã che bí mật) vào `trace.log`. Codex không có `StreamArgs`, nên JSONL nằm lẫn stderr: `run-turn.sh` lọc theo từng dòng JSON hợp lệ và lấy `thread_id` từ sự kiện `thread.started`. Việc che bí mật làm trace không còn byte-exact; manifest ghi điều đó. Cờ lấy từ guide phụ lục A và đã đối chiếu với `0.175.0` (Phát hiện ở Phase 0, mục 4): `exec --json -m <model> -s danger-full-access --skip-git-repo-check`; `exec resume` không có `-s`, nên sandbox của lượt resume đặt bằng `-c` (khóa cấu hình xác định ở Phase 2). | CLAUDE.md của aicli: không nhắc ứng dụng chủ cụ thể. Đã đối chiếu `profile.ResumeArgs` và thứ tự `Args` + `ResumeArgs` + `ExtraArgs` trong `run.Runner.Run`. |
| D8 | **Sửa aicli ba chỗ, mỗi chỗ nhỏ:** (a) `sandbox/docker.Config`: thêm `CapDrop`, `SecurityOpt`, `PidsLimit`, mặc định rỗng nên không đổi hành vi cũ; (b) `profile.Profile`: thêm `CredentialFiles []string`, điền cho `openai_codex` (`.codex/auth.json`); (c) `cmd/aicli-run`: lệnh chạy một lượt. Mỗi chỗ có test; `make verify` của aicli xanh. OpenSpec bên aicli đặt ở `docs/openspecs/` của aicli theo cách repo đó đang làm. | Đúng phạm vi thiếu ở bảng trên; chỉ thêm, không đổi API cũ. |
| D9 | Sửa `build-image.sh` tại chỗ: thành ảnh `FROM aicli/base` (đã có `git`, `curl`, `bash`, Node) cộng `ripgrep`, `python3` và `skills-ref` đã pin; bỏ phần ghim `0.173.0` và phần nhận binary từ host. Cập nhật guide §A.1 sau khi chạy được. Phụ lục B (Claude Code) giữ nguyên. | Một cách dựng image (R8). |
| D10 | **Ranh giới hai manifest.** `aicli-run` ghi `run.json` chỉ gồm điều nó biết (chi tiết trong OpenSpec của aicli, `docs/openspecs/aicli-run/`; Codex không có id phiên trong `run.json`, `run-turn.sh` lấy `thread_id` từ trace): `profile`, lệnh đã che bí mật, `exit_code`, `success`, các cờ phân loại (`quota_exceeded`, `auth_invalid`, `idle_timeout`, `loop_killed`, `awaiting_input`), `duration_ms`, `tool_versions` (đã yêu cầu), tên file xác thực đã nạp, `wrote_back`, `aicli_commit` (từ build info). `run-turn.sh` ghi `manifest.json` gồm điều aicli không biết: `image_id` (từ `docker image inspect`), CLI, model, reasoning, hash workspace và trạng thái Git ban đầu, định danh skill/ca/nhánh/lần lặp, kết quả smoke test, và **phân loại lượt bị chặn hay chạy được** theo guide (dựa trên các cờ của `run.json`). | Mỗi phần ghi đúng thứ nó có; tránh hai nơi cùng sở hữu một trường. |
| D11 | **Model và reasoning là tham số bắt buộc của `run-turn.sh`** (`--model`, `--effort`), không để CLI tự chọn ngầm, và được ghi vào `manifest.json` (guide mục 1 và §3: cùng model và reasoning cho hai nhánh và các phiên con). Giá trị mặc định khuyến nghị của guide cho Codex là `gpt-6-luna` và `medium`. `-m` và `-c model_reasoning_effort=…` đã có trong `exec` và `exec resume` (Phát hiện ở Phase 0, mục 4). | Đo lường đòi cùng điều kiện, và báo cáo ghi cấu hình thực tế. |
| D12 | **Dựng môi trường bằng `bootstrap.sh` từ bản aicli đã ghim**, không dựng tay. `scripts/skill-evaluation/aicli.pin` ghi `repo`, `tag` (`v0.3.2`) và `commit` (SHA đầy đủ); script clone đúng tag, **từ chối** khi commit của tag khác SHA đã ghim (tag có thể bị dời), dựng `aicli/base:<tag>-uid<uid>` với UID/GID của người chạy (agent trong container ghi vào workspace mount nên UID phải khớp), `go build` `aicli-run` và `aicli-tools`, cài Codex mới nhất, dựng `asf-eval:aicli-<tag>-uid<uid>`. Mỗi bước dùng lại thứ đã có; `--dry-run` chỉ in. Tên image mang tag aicli và UID, không mang phiên bản CLI (D1). Agent khác không tự chạy thật: hỏi người duy trì trước vì script ghi ngoài workspace và dùng mạng (guide §A.2). | Hai máy cùng ghim thì cùng mã nguồn và cùng cách dựng; tránh các bước dựng tay phụ thuộc máy. |
| D13 | **Phiên nhiều lượt cần thư mục trạng thái bền, và nó thuộc `run-turn.sh`.** Lượt `resume` ở container mới không thấy `~/.codex/sessions` của lượt trước (`no rollout found for thread id`, đo ở smoke `--live` đầu, 2026-12-09). aicli `v0.3.3` thêm `aicli-run --session-dir DIR` ([OpenSpec aicli](../../../../aicli/docs/openspecs/aicli-run-session/proposal.md)). `run-turn.sh` nhận `--session-dir DIR` (đường dẫn tuyệt đối) và chuyển nguyên cho `aicli-run`; **bắt buộc khi có `--resume`** (thiếu thì sai cách dùng, mã 64, trước mọi container), và phải truyền từ lượt đầu của phiên nếu phiên có thể được tiếp tục. Quy ước: một thư mục cho một phiên (một ca, một nhánh, một lần lặp), nằm ngoài workspace, không dùng chung giữa các nhánh hay lần chạy song song. | Hai nhánh dùng chung trạng thái thì phép đo không còn độc lập; thiếu thư mục thì nhánh nhiều lượt (`brainstorm`, `grill-me`) không chạy được. |
| D14 | **Thư mục phiên là dữ liệu nhạy cảm và không nằm trong `trace.log`/`manifest.json`.** aicli xóa `auth.json` khỏi thư mục trước và sau mỗi lượt, nhưng phần còn lại không được che bí mật (có thể chứa cả thứ agent đã in ra, kể cả `auth.json` nếu agent đọc nó, D4). `manifest.json` ghi `session_dir` (đường dẫn, hoặc `null`) và không ghi nội dung. Guide dặn: không công bố hay đính kèm thư mục phiên vào báo cáo; xóa khi xong đợt hoặc giữ mode `0700`. `smoke.sh --live` thêm một kiểm: sau các lượt, thư mục phiên không còn file xác thực. | Giữ đúng ranh giới D4 (container là ranh giới) mà không để token nằm lại trên đĩa. |
| D15 | **Ghim aicli chuyển sang `v0.3.3`** (commit `a044abb36a9673c77bf3a7718c044f8411b992fb`, đã có trên remote). Chỉ `aicli.pin` đổi; `bootstrap.sh` đọc tag nên dựng checkout, image base và image eval mới (`aicli/base:v0.3.3-uid<uid>`, `asf-eval:aicli-v0.3.3-uid<uid>`), Codex đã cài thì giữ. Image và cache của `v0.3.2` không bị xóa. | D12: ghim thay đổi trong một thay đổi được duyệt, kèm cả tag và SHA. |

## Open questions

1. ~~Danh sách file xác thực~~ Codex: `.codex/auth.json` (Phase 0). agy ngoài phạm vi.
2. ~~Thư mục tạm của `CredentialFiles`~~ Đã đối chiếu với `docker.go`, kết quả ở D3. Còn lại: `aicli-run` bắt tín hiệu như thế nào (Phase 1).
3. ~~Tên `aicli-run`~~ Người duy trì chấp nhận (2026-12-09).
4. ~~Mặc định của agy~~ Ngoài phạm vi.
5. Catalog skill mà **model** của Codex thấy (Phase 0 chỉ xác định được ở mức không cần xác thực: `skills/.system` có ít nhất `openai-docs`, `imagegen`, `create-statusline`, `skill-creator`). Xác minh bằng smoke test có xác thực do người duy trì chạy.
6. ~~Khóa `-c` cho `exec resume`~~ Đã đối chiếu ở Phase 2 (container dùng một lần, không xác thực): `sandbox_mode="danger-full-access"` và `approval_policy="never"` được `exec` và `exec resume` nhận (`approval_policy` nhận `untrusted|on-failure|on-request|granular|never`, giá trị sai báo lỗi rõ); `--ignore-rules` cũng được nhận ở cả hai; `-c 'skills.config=[{path=…,enabled=false}]'` được nhận. Không có chúng, `exec` in cảnh báo «thread configured to ask a human for approval». `features.skip_host_skill_discovery=true` in thêm một sự kiện `error` «Under-development features enabled»: guide đã coi đó là cảnh báo. Còn lại cho smoke test có xác thực: xác nhận `sandbox_mode` có hiệu lực và catalog sạch.

## Phát hiện ở Phase 0 (2026-12-09)

Chỉ đọc tên file, không đọc nội dung xác thực. Chạy thử trong container dùng một lần, không mount, không xác thực.

1. **Auth của Codex là một file:** `~/.codex/auth.json` (mode `0600`). Danh sách cho phép chỉ gồm file này. Không copy các file còn lại cùng thư mục: `AGENTS.md`, `config.toml`, `hooks.json`, `rules/`, `.env`, `history.jsonl`, `RTK.md`, `.claude/` là file chỉ dẫn hoặc dữ liệu cá nhân, đi ngược guide mục 2.
2. **Auth của agy trên máy này không phải file trong `~/.gemini`** (thông tin cho lần thêm agy sau; ngoài phạm vi bước này). Theo dõi `agy models` bằng `strace` (chỉ xem đường dẫn): nó kết nối D-Bus (`/run/user/1000/bus`, tức Secret Service/keyring; máy có `~/.local/share/keyrings/login.keyring`) và mở `~/.config/antigravity/credential-user-scope` (17 byte, nằm ngoài `~/.gemini`). Không có file nào tên `*oauth*`/`*token*`/`*cred*` dưới `~/.gemini`. Hệ quả: **D3 («copy file xác thực của host») không áp dụng được cho agy.** Lấy token từ keyring bị loại (đọc bí mật, R4). Người duy trì chọn bỏ agy khỏi bước này (2026-12-09). Khi thêm lại, hướng đã nêu: đăng nhập một lần trong container cô lập bằng `capture` của aicli vào `SessionDir` riêng.
3. **Bản mới nhất:** Codex `0.175.0` (host `0.173.0`), agy `1.5.27` (host `1.5.26`). Codex cài được bằng `npm --ignore-scripts`; binary `codex` và `codex-code-mode-host` nằm cạnh nhau trong `@openai/codex-linux-x64/vendor/x86_64-unknown-linux-musl/bin/`. agy tải từ manifest, SHA-512 khớp.
4. **Cờ đã đối chiếu (bản mới nhất, trong container).** Codex: `exec` có `--json`, `-m`, `-s`, `-c`, `-C`, `--skip-git-repo-check`, `--ephemeral`; `exec resume [SESSION_ID] [PROMPT]` có `--json`, `-m`, `-c`, `--skip-git-repo-check` nhưng **không có `-s`**, nên sandbox của lượt resume phải đặt bằng `-c` (Phase 2 xác định khóa cấu hình). Chạy `exec` chưa đăng nhập in cảnh báo «thread configured to ask human for approval»: Phase 2 phải đặt chính sách duyệt rõ ràng. agy: `--model`, `--effort` (`none|low|medium|high|xhigh|max`), `--conversation` (bí danh `-r`, `--resume`), `--output-format` (`text|json|stream-json`), `--dangerously-skip-permissions`, `--sandbox`, `--print-timeout`, `--disable-slash-commands`.
5. **Skill tích hợp sẵn.** Codex tạo `~/.codex/skills/.system` ngay ở lần `exec` đầu, kể cả chưa đăng nhập, ít nhất `openai-docs`, `imagegen`, `create-statusline`, `skill-creator` (host còn `review-agent`, `skill-installer`): `skill-creator` làm nhánh đối chứng của `skill-creator` không sạch (guide §A.1). agy giải nén khoảng 20 skill vào `~/.gemini/antigravity-cli/builtin/skills` (ví dụ `automation`, `native_swarm`, `permissioned-github`, `plugin`, `run-workflow`); host agy còn đọc `~/.agents/skills` lúc khởi động, nên container phải có HOME sạch. **Chưa biết agy đưa các skill tích hợp vào catalog của model không:** chỉ xác minh được bằng một lượt có xác thực, thuộc smoke test do người duy trì chạy.


## Câu hỏi mở (Phase 5)

1. **Vị trí thư mục phiên theo quy ước.** Đề xuất: `<thư mục chạy>/session` cạnh `out`, ví dụ `$host_run_dir/session`; smoke dùng `$out/session`. Không bắt buộc về mặt kỹ thuật.
2. **Kiểm trước khi gọi `aicli-run`** rằng thư mục phiên có phiên mang `thread_id` (tránh tốn một container cho lỗi `no rollout found`)? Cần biết tên file của Codex trong `~/.codex/sessions`; chưa kiểm. Đề xuất: không làm ở Phase 5; xem tên file sau lần smoke `--live` mới, rồi quyết định.
3. **Có xóa thư mục phiên tự động** khi lượt cuối xong không? Đề xuất: không; `run-turn.sh` không biết đâu là lượt cuối. Guide dặn người duy trì xóa.
