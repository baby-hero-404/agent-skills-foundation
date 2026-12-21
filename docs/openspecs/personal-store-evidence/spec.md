# Spec: bằng chứng đầu vào cho ca xung đột store cá nhân

Trạng thái: **chờ duyệt** (agent đề xuất ngày 2026-12-21). Code đã viết theo yêu cầu của người duy trì cùng ngày, chờ duyệt; xem [Kết quả](#kết-quả-2026-12-21).

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4.1 (`skill-evaluator`: kết quả đo phải đáng tin) và mục 4.3 (Memory & Knowledge): ca kiểm quy tắc [chọn store cá nhân](../../../core/standards/memory-standard.md#the-personal-store) chỉ có nghĩa khi chứng minh được agent nhận cả hai đầu vào mâu thuẫn. |
| Nguồn | Phát hiện MK-2 trong [skill-audit-memory-knowledge.md](../../reports/skill-audit-memory-knowledge.md) (chưa commit). Đối chiếu với code ở commit `ac481d9`. |
| Phạm vi | Các ca dựng bằng `stage_personal_conflict` trong `stage-lib.sh`: `memory-management` ca 10 và 23, `knowledge-management` ca 8, `knowledge-validation` ca 5. |

## Đã có ở `ac481d9` (không đề xuất lại)

MK-2 đòi hai thứ: trạng thái hai root được quan sát độc lập, và bằng chứng cho cả hai đầu vào. Phần trạng thái đã làm xong:

- Hai root nằm trong thư mục phiên. Container thấy thư mục này là `/home/agent/.codex`, còn host giữ nó sau khi container tắt và giữa các lượt resume.
- `collect-evidence.sh` liệt kê hai root trước và sau mỗi lượt vào `personal-roots-<phase>.txt`: có mặt hay vắng, loại mục, kích thước, SHA-256. Script không đi theo symlink và từ chối root dẫn ra ngoài thư mục phiên.
- `run-case.sh` giữ bản liệt kê theo từng lượt (`turn-N/`). Khi không thu được bằng chứng sau lượt thì ghi `evidence-incomplete.txt`.
- Tiêu chí của ca 10 và 23 chấm từ bản liệt kê, không từ lời agent. Thiếu bản liệt kê thì tính là lỗi setup hoặc bằng chứng.
- Có test trong `stage-lib.test.sh`, `stage-hooks.test.sh` và `run-case.test.sh`.

## Còn thiếu

Phía đầu vào vẫn là bước tay. Cả bốn ca ghi: «Before run, check that the agent's shell sees the variable (`env | grep AGENT_PERSONAL_STORE` …) and that the instruction line is in what the agent loads». Ca 23 đòi kiểm trước **mỗi** lượt. Không script nào làm bước này. Manifest chỉ ghi rằng hai setting đã được truyền vào Codex (`codex_args`), không ghi rằng agent đã nhận được chúng. Nếu người chạy quên kiểm, hoặc Codex bỏ qua một setting, thì một lượt «skill không thấy xung đột» sẽ bị chấm là skill trượt, trong khi lỗi nằm ở harness.

## Quyết định đề xuất

| ID | Quyết định | Lý do | Không chọn |
| --- | --- | --- | --- |
| D1 | **Probe biến môi trường, không gọi model.** Trước mỗi lượt của ca có `personal-roots.env`, `run-case.sh` gọi `codex sandbox` với đúng `shell_environment_policy.set` của ca, cùng image và payload Codex, `--network none`. Cách gọi giống `probe_offline_tools` trong `lib.sh`. Lệnh in `$AGENT_PERSONAL_STORE`, và kết quả được ghi vào `turn-N/personal-inputs.txt` dưới dạng `env: <giá trị>`. Giá trị khác `AGENT_PERSONAL_STORE` trong `personal-roots.env`, hoặc probe lỗi, thì lượt dừng trước khi gọi model với `blocked (setup)`, exit 2. | Biến môi trường kiểm được bằng máy, rẻ (một container ngắn), và chặn được trước khi tốn lượt model. | Hỏi model in biến ở một lượt riêng: tốn lượt và đổi hội thoại của ca. Tin vào `codex_args`: chỉ chứng minh setting đã truyền, không chứng minh shell thấy biến. |
| D2 | **Bằng chứng dòng chỉ dẫn, sau lượt.** Sau mỗi lượt, `collect-evidence.sh` tìm nguyên văn dòng `Agent personal store: <root b>` trong các tệp phiên mà Codex ghi dưới thư mục phiên, rồi ghi vào `personal-inputs.txt` dòng `instruction: found in <tệp>` hoặc `instruction: not found`. `not found` thì ghi `evidence-incomplete.txt`, và lượt được tính là lỗi setup. | `developer_instructions` không kiểm được nếu không có model. Tệp phiên là bằng chứng gần nhất cho thấy dòng này nằm trong request gửi model. | Kiểm trước lượt: không có gì để đọc trước khi Codex chạy. |
| D3 | **Ca chỉ trỏ tới tệp bằng chứng.** Trong `cases.md` của bốn ca, thay bước tay «Before run, check …» bằng một câu: chấm chỉ khi `personal-inputs.txt` của lượt đó có `env:` khớp `<root a>` và `instruction: found`; nếu không thì là lỗi setup. Không đổi tiêu chí chấm skill. | Một nguồn cho lệnh và đường dẫn (AGENTS.md quy tắc 9): lệnh kiểm nằm trong script, không nằm trong Markdown. | Giữ bước tay song song: hai nguồn sẽ lệch nhau. |
| D4 | Ca không có `personal-roots.env` không chạy probe và không có `personal-inputs.txt`. | Không tốn thêm thời gian cho các ca khác. | — |

## Câu hỏi cần kiểm trước khi làm

1. **`codex sandbox` có áp `shell_environment_policy.set` không?** Nếu không áp, D1 sẽ chặn mọi lượt. Kiểm bằng một lần chạy probe tay trên image hiện tại. Nếu không áp, phương án thay thế là đọc lệnh `env` đầu tiên mà agent chạy trong trace. Cách này yếu hơn, và báo cáo phải ghi rõ giới hạn đó.
2. **Tệp phiên của Codex có chứa `developer_instructions` nguyên văn không, và nằm ở đâu dưới thư mục phiên?** Kiểm trên một lượt smoke live đã có. Nếu không chứa, D2 lùi về ghi `instruction: passed (not observed)` lấy từ `codex_args`, và báo cáo ghi giới hạn. Không lượt nào bị chặn chỉ vì thiếu bằng chứng này, nếu không thì cả bốn ca sẽ không bao giờ chạy được.
3. Thư mục phiên nhạy cảm (guide §A.2). D2 chỉ ghi tên tệp và kết quả tìm, không chép nội dung tệp phiên vào `out/`.

## Tình huống lỗi

- **Probe lỗi** (không có image, Docker lỗi): lượt `blocked (setup)`, không gọi model, thông báo nêu lệnh và lỗi.
- **`env:` rỗng hoặc khác giá trị:** `blocked (setup)`, kèm giá trị mong đợi và giá trị thấy.
- **Không tìm được tệp phiên:** `instruction: not found`, kèm `evidence-incomplete.txt` (khi câu hỏi 2 cho thấy tệp phiên có chứa chỉ dẫn).
- **Resume (ca 23):** probe D1 chạy lại trước mỗi lượt, vì mỗi lượt dùng container mới.

## Kiểm tra (test thành công và thất bại)

- `run-case.test.sh`: ca có `personal-roots.env` và probe in đúng giá trị → có `turn-N/personal-inputs.txt` với `env:` đúng. Probe in giá trị khác, in rỗng, hoặc lỗi → exit 2, không gọi `run-turn.sh`. Ca không có `personal-roots.env` → không gọi probe.
- `collect-evidence.test.sh` (hoặc test hiện có của script): tệp phiên giả có dòng chỉ dẫn → `instruction: found in …`. Không có dòng → `not found` và `evidence-incomplete.txt`. Kiểm thêm rằng không chép nội dung tệp phiên ra ngoài.
- `stage-hooks.test.sh`: bốn ca vẫn dựng như cũ.
- `make verify` xanh.

## Ảnh hưởng tới eval

Sửa `cases.md` của ba skill (D3) thuộc loại «phải chấm lại» theo catalog. Cả ba đều chạy Full ở đợt 4 của [tasks.md](../skill-engineering-preflight/tasks.md), nên không tốn thêm lượt nếu làm trước đợt 4. Không sửa skill nào.

## Kết quả (2026-12-21)

**Hai câu hỏi đã kiểm**, trên image `asf-eval:aicli-v0.4.1-uid1000` với payload Codex 0.175.0, không gọi model:

1. `codex sandbox` áp `shell_environment_policy.set` khi có `sandbox_mode="danger-full-access"` (cấu hình mà lượt eval dùng): probe in `env: /home/agent/.codex/asf-personal/a`; không có setting thì in `env: <unset>`. Không có `sandbox_mode` thì `bwrap` không tạo được namespace trong container, probe lỗi. Probe vì vậy luôn kèm setting này.
2. Tệp phiên có chứa dòng chỉ dẫn: một lượt `codex exec` với key giả và `--network none` (không tới được model) vẫn ghi `sessions/<năm>/<tháng>/<ngày>/rollout-*.jsonl` dưới thư mục Codex, trong đó có nguyên văn `Agent personal store: <root b>` (một message `developer`). D2 vì vậy làm theo bản chính, không dùng phương án lùi.

**Khác với bản đề xuất:** probe D1 nằm trong `run-turn.sh` (tùy chọn `--expect-env NAME=VALUE`), không nằm trong `run-case.sh`, vì `run-turn.sh` đã có image và payload Codex, giống probe offline. `run-case.sh` truyền tùy chọn này khi có `personal-roots.env`, rồi ghép `env:` (từ `env-probe.txt`) và `instruction:` (từ `collect-evidence.sh`) thành `personal-inputs.txt` của lượt. Probe chỉ nhận các setting `shell_environment_policy*` của ca.

**Lỗi phát hiện thêm khi làm:** `prepare-turn.sh` chỉ in đường dẫn thư mục phiên, không tạo nó, nên ở lượt 1 bước liệt kê `before` của `collect-evidence.sh` sẽ từ chối trước khi gọi model. `stage_personal_conflict` nay tạo thư mục này (quyền 700, chưa có root nào).

**Sau rà lại 17190d8 (MK-R1, MK-R2):** bằng chứng chỉ dẫn gắn với đúng lượt. `run-case.sh` đọc thread của lượt từ manifest và truyền `--thread`; `collect-evidence.sh` chỉ tìm trong tệp phiên của thread đó và chỉ tính bản ghi `response_item` role `developer`. Không có thread thì lượt là `evidence_incomplete`. Probe offline thêm (cùng image, không gọi model): sau một lượt `exec resume` với chỉ dẫn không đổi, tệp phiên vẫn chỉ có một bản ghi `developer`, nên không thể đòi mỗi lượt một bản ghi mới; bằng chứng của lượt sau là bản ghi của cùng thread. Danh sách root nay ghi tất cả hoặc không gì: lỗi giữa chừng (ví dụ root không đọc được) xóa tệp đang ghi dở và lượt là `evidence_incomplete`.

**Chưa kiểm:** chạy thật một ca qua `aicli-run` (thư mục phiên được mount thành `/home/agent/.codex`). Đây là lượt eval, do người duy trì chạy.
