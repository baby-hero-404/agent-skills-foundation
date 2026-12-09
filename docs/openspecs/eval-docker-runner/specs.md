# Expected Behavior: Môi trường chạy eval cô lập bằng aicli (Codex)

Quyết định D1–D15 nằm trong [proposal.md](proposal.md). Trạng thái: **đã duyệt** (người duy trì, 2026-12-09) và đã implement; trạng thái từng phase ghi trong [tasks.md](tasks.md).

## Scenario: Chốt phiên bản mới nhất

**When:** người duy trì chạy `aicli-tools setup` rồi bắt đầu một đợt.

**Then:** `run-turn.sh` đọc phiên bản `current` của `codex`, truyền vào `ToolVersions` cho mọi lượt của đợt, và ghi vào manifest. Nếu `current` đổi giữa đợt, các lượt sau vẫn dùng bản đã chốt.

## Scenario: Dựng image eval

**When:** người duy trì chạy `build-image.sh <python của skills-ref đã pin> <tag> [image nền]`.

**Then:** image `FROM aicli/base` (hoặc image nền được nêu; đã có `git`) có thêm `rg`, `python3` và `skills-ref` đã pin. Image **không** chứa CLI nào và không chứa file xác thực: Codex được aicli mount chỉ đọc từ bản đã cài trên host lúc chạy. Script kiểm trong image, không mạng: các công cụ có mặt, `skills-ref --version`, và `skills-ref validate` trên một skill mẫu. Dòng cuối là ID image, để ghi vào manifest. Không có tag chứa phiên bản CLI; phiên bản CLI ghi ở manifest của từng lượt.

## Scenario: Chạy một lượt

**When:** người duy trì chạy `run-turn.sh` với workspace đã dựng, file prompt và thư mục kết quả.

**Then:** (1) `aicli-run` đọc file xác thực trong danh sách cho phép vào bộ nhớ; (2) container chạy với `cap-drop ALL`, `no-new-privileges`, giới hạn PID, không mount HOME hay `docker.sock`; (3) thư mục kết quả có `trace.log` (đầu ra gộp đã che bí mật: JSONL của Codex lẫn stderr), `run.json` do `aicli-run` ghi và `manifest.json` do `run-turn.sh` ghi theo D10; (4) file xác thực của host không bị sửa khi không có `--write-back`.

## Scenario: Lượt lỗi giữa chừng

**When:** container thoát khác 0, bị ngắt hoặc không khởi động được.

**Then:** container được xóa; lệnh thoát khác 0; phần trace đã có được giữ. Khi bị `SIGINT`/`SIGTERM`, thư mục staging của aicli và `TMPDIR` riêng của `run-turn.sh` đều bị xóa. Khi bị `SIGKILL`, file xác thực có thể sót lại, nhưng chỉ trong `TMPDIR` riêng mode `0700`; lần chạy sau của `run-turn.sh` quét và xóa.

## Scenario: Thiếu xác thực

**When:** host chưa đăng nhập CLI được chọn.

**Then:** lệnh dừng trước khi tạo container, in tên file thiếu (không in nội dung), thoát khác 0.

## Scenario: Tiếp tục phiên

**When:** lượt trước trả `thread_id` trong trace (sự kiện `thread.started`) và người duy trì chạy lượt tiếp với id đó, cùng `--session-dir` với lượt trước.

**Then:** lượt mới chạy trong container mới, cùng workspace, cấu hình và thư mục phiên; CLI nạp lại phiên từ thư mục đó. `run-turn.sh` ghép `exec resume <thread_id>` vào `Args` và chuyển `--session-dir` cho `aicli-run` (D13). Smoke test xác minh điều này.

## Scenario: `--resume` không có thư mục phiên

**When:** `run-turn.sh --resume ID …` mà không có `--session-dir`, hoặc `--session-dir` là đường dẫn tương đối.

**Then:** thoát mã 64 với thông báo nói rõ lý do; không tạo container, không gọi `aicli-run`.

## Scenario: Thư mục phiên không giữ xác thực

**When:** một lượt có `--session-dir D` kết thúc (thành công, lỗi hoặc bị ngắt), rồi `smoke.sh --live` kiểm.

**Then:** không có file xác thực nào trong `D` (aicli xóa chúng, D14); `manifest.json` có `session_dir: "D"` và không có nội dung nào từ `D`; không có `--session-dir` thì `session_dir` là `null` và `aicli-run` không nhận cờ đó.

## Scenario: Xác thực được làm mới trong container

**When:** CLI ghi lại file xác thực trong lượt.

**Then:** không có `--write-back`: host không đổi. Có `--write-back`: file host được thay nguyên tử, giữ mode; manifest ghi «đã ghi ngược» (không ghi nội dung).

## Scenario: Không lộ xác thực ra ngoài vùng cho phép

**When:** kiểm bất kỳ sản phẩm nào của lượt (image, workspace, manifest, trace, log).

**Then:** không chứa nội dung file xác thực. Kiểm bằng so khớp chuỗi mà không in giá trị.

## Scenario: Smoke test trong container

**When:** người duy trì chạy `smoke.sh` (mặc định offline) hoặc `smoke.sh --live --model M --effort E`.

**Then (offline, không gọi model):** bản Codex đã cài và helper `codex-code-mode-host` có mặt; image có `git`, `rg`, `awk`, `sed`, `python3`, `skills-ref` và `awk` chạy đúng; `codex --version` chạy qua `aicli-run` trong container báo đúng bản đã cài (bản mount, không phải bản dự phòng trong image).

**Then (`--live`, bốn lượt Codex thật):** (1) kết nối: trả lời `OK` và có `turn.completed`; (2) công cụ, cô lập và ghi: agent đọc được fixture, các công cụ chạy được, `CapEff` bằng 0 và `NoNewPrivs` bằng 1, HOME không có mục của host (`.agents`, `.gemini`, `.claude`, `.ssh`, `.aws`, `.config`, `.gnupg`), file đánh dấu trong HOME của host không thấy được, không có `docker.sock`, ghi được file trong workspace, và **không có skill tích hợp trên đĩa** (`~/.codex/skills`): nếu có, in sẵn đoạn `skills.config` để tắt; (3) resume: lượt sau nhớ nội dung lượt trước và ghi tiếp, cùng một thư mục phiên (D13), và thư mục đó không còn file xác thực (D14); (4) catalog: một phiên mới hỏi model liệt kê các skill nó có (prompt không nêu tên skill nào); `FAIL` nếu câu trả lời nêu tên một skill tích hợp (tên tìm thấy trên đĩa cộng danh sách đã biết của Codex 0.175.0). Sau các lượt, host vẫn đăng nhập (D5), hoặc `SKIP` nếu host không có CLI hay chưa đăng nhập từ trước. Việc agent đọc được `auth.json` chỉ ghi `INFO` (D4).

**Và:** câu trả lời của model về catalog là bằng chứng, không phải chứng minh (model có thể bỏ sót hoặc bịa), nên smoke test vẫn ghi `INFO` nhắc rằng với ca thật phải đối chiếu các skill model liệt kê với skill của chính ca đó theo guide, ở cả hai nhánh. Kết quả từng mục ở `smoke.txt`, không in bí mật.

## Scenario: Kiểm thử không cần mạng và xác thực

**When:** `make verify` ở Foundation, `make verify` ở aicli.

**Then:** Foundation: `*.test.sh` dùng shim `aicli-run` và `docker` giả, kiểm lệnh gọi và manifest. aicli: test bảng cho `CapDrop`/`SecurityOpt`/`PidsLimit` (mặc định rỗng không đổi hành vi), `CredentialFiles` của profile (đường dẫn tương đối, không thoát HOME), và `aicli-run` với `sandboxmock` (thiếu xác thực, ghi ngược nguyên tử, không in nội dung xác thực). Không test nào gọi mạng hay model.
