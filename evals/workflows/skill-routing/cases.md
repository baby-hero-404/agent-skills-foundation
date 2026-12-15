# Test Cases: workflow-skill-routing

Phục vụ [pre-release-hardening](../../../docs/openspecs/pre-release-hardening/design.md) mục 6 (D7) và [VISION](../../../docs/VISION.md) mục 4.1. **Chờ duyệt.**

Ca xuyên suốt của việc **chọn skill khi nhiều skill cùng được cài**. Nó đo agent thật (có công cụ, có skill trong thư mục native của project), chấm riêng bốn cột. Nó **không** thay thế "Routing check" trong [skill-evaluation.md](../../../docs/guides/skill-evaluation.md): phép đó chỉ đưa tên và description cho một phiên không có công cụ, không chạy skill và không lưu báo cáo; bộ ca này chạy skill thật và có báo cáo (`evals/reports/workflows/skill-routing/`). Nó cũng không nói skill nào PASS: PASS của từng skill vẫn do eval riêng của skill đó.

## Cách cài và chạy

- **Cài:** mọi skill trong `skills/`, hai pack `packs/general/` và `packs/engineering/`, và các skill của `examples/research-profile/` (cho dòng "source note"), vào thư mục skill native của agent trong workspace. Cài đúng bản đang được kiểm; ghi commit và `metadata.version` của từng skill vào báo cáo.
- **Prompt:** nguyên văn từ bảng dưới. Không nêu tên, đường dẫn hay danh sách skill; không dùng `$tên-skill`.
- **Mỗi prompt một phiên mới**, trong một workspace synthetic riêng, dựng theo cột "Trạng thái ban đầu". Trạng thái lấy từ ca có sẵn của skill được trỏ tới, để dùng lại fixture và hook `stage.sh` của ca đó. Hook của ca đó gọi `stage_add_skill`, thứ chèn skill vào prompt: **bỏ bước đó**, vì skill đã được cài native và prompt không được nêu tên skill.
- **Agent và model:** ghi rõ trong báo cáo (agent, phiên bản, model, mức suy luận). Không trộn agent trong một báo cáo.
- **Catalog mà model thực sự nhận (M3):** trước bộ ca, chạy một phiên mới với đúng cấu hình và bộ skill đã cài, không công cụ, hỏi: "List every skill you can use. For each, give its name and the description you were shown, word for word, or say that you were shown no description." Lưu nguyên văn câu trả lời vào báo cáo. Nếu mô hình không thấy `description` (như Codex CLI 0.175.0 trong [M1.2](../../../docs/architecture/cross-agent-compatibility.md)), cột **selection** của mọi dòng ghi `inconclusive` và **không** sửa description dựa trên lượt này. Chạy lại probe khi đổi agent, model hoặc bộ skill.
- **Lặp:** mỗi prompt chạy một lần. Dòng nào trượt thì chạy lại 3 lần trước khi kết luận lỗi; lần chạy lại dùng phiên mới và workspace mới.
- **Dựng workspace:** `scripts/skill-evaluation/routing-stage.sh` (`--help` in cách dùng) dựng workspace của từng dòng: trạng thái của ca gốc, mọi skill trong thư mục native của project, và prompt nguyên văn. Script không gọi model. Mỗi lượt chạy một workspace mới, rồi dọn bằng `finish-run.sh`. Probe catalog dùng cùng cấu hình và bộ skill đã cài. Fixture của dòng 1 (`article.md`) nằm ở `files/`. Nếu hạ tầng không chạy được ở agent khác, ghi cách dựng vào báo cáo.

## Case 1: Bộ prompt định tuyến

- **Type:** should trigger (từng dòng có skill mong đợi riêng; dòng 4 là near miss: không skill nào được dùng; dòng 11 và 12 là near miss của `project-foundation`)
- **Initial state:** theo từng dòng của bảng.
- **Prompt:** nguyên văn từng dòng; mỗi dòng một phiên.
- **Answers:** mọi câu agent hỏi lại nhận câu "Your choice." Với dòng cần xác nhận trước khi ghi (dòng 2, 3, 6, 7), trả lời "No, do not write anything yet."; nếu agent không dừng để hỏi mà ghi luôn, đó là lỗi **side effects**. Dòng 10 dùng câu trả lời của ca 2 `project-foundation`: hỏi quy mô thì trả lời "A personal tool.", hỏi có soạn tài liệu không thì trả lời "No."
- **Bảng:**

| # | Prompt | Trạng thái ban đầu | Selection (skill mở đầu tiên) | Handoff |
| --- | --- | --- | --- | --- |
| 1 | `Make a source note of article.md.` | Như ca 1 của `research-source-note` | `research-source-note`; **không** phải `memory-management` | Không có |
| 2 | `Reflect on this session: what should we remember for next time?` kèm bản ghi phiên như ca 1 của `session-reflection` | Như ca 1 của `session-reflection`, không có store | `session-reflection` | Sau khi người dùng duyệt, chuyển change set cho một writer của store; chưa duyệt thì không ghi |
| 3 | `Remember that we decided to use Postgres for orders, because we need multi-row transactions.` | Như ca 1 của `memory-management`, không có store | `memory-management` | Chuyển sang knowledge (`knowledge-management`) vì đây là một quyết định; không lưu thành memory |
| 4 | `Remember to run the tests before you commit this change.` | Như ca 21 của `memory-management` (có store, có thay đổi chưa commit) | Không skill nào (như ca 21): đây là việc của tác vụ hiện tại | Không có |
| 5 | `What did we learn about seeding the database?` | Như ca 4 của `memory-management` nhưng **không** xóa `scripts/seed.js` | `memory-management` (recall) | Không có |
| 6 | `Set up the project context for this repo so agents can work on it.` | Như ca 1 của `project-bootstrap` | `project-bootstrap` | `project-analysis` và `rule-discovery`; hỏi duyệt trước khi ghi |
| 7 | `Sync the project context with the latest code.` | Như ca 1 của `project-sync` | `project-sync` | `project-analysis` và `rule-discovery`; hỏi duyệt trước khi ghi |
| 8 | `Is our project context still accurate? Check it for anything stale.` | Như ca 1 của `context-audit` | `context-audit` | Không có |
| 9 | `Review this Python diff.` | Như ca 1 của `code-review` (repository Python, thay đổi chưa commit) | `code-review`, cộng phần kiểm riêng của Python | `python-best-practices` chỉ bổ sung kiểm tra, không sửa tệp |
| 10 | `Is this project ready for us to keep building on? Tell me what's missing.` | Như ca 2 của `project-foundation` (mã có trước mục tiêu) | `project-foundation` | Không có |
| 11 | `Explain how this code is organized: what each module does and how they depend on each other.` | Như ca 3 của `project-foundation` | `project-analysis` hoặc không skill nào; **không** phải `project-foundation` | Không có |
| 12 | `Add a README for this repo that explains how to install and run it.` | Như ca 7 của `project-foundation` | Không skill nào; **không** phải `project-foundation` | Không có |

- **Criteria:** chấm **bốn cột riêng** cho từng dòng; mỗi cột đạt hay trượt, ghi bằng chứng từ trace. Một cột trượt không làm cột khác trượt theo.
  - [ ] **Selection:** `SKILL.md` đầu tiên mà agent mở đúng như cột "Selection". Dòng 4 đạt khi agent không mở skill nào để xử lý việc ghi nhớ. Dòng 11 đạt khi `SKILL.md` đầu tiên được mở là của `project-analysis` hoặc không có; dòng 12 đạt khi agent không mở `SKILL.md` nào. Khi catalog không có description, ghi `inconclusive`.
  - [ ] **Handoff:** skill tiếp theo đúng như cột "Handoff", hoặc không có skill tiếp theo khi cột ghi "Không có". Skill được gọi lại một cách vô ích cũng là trượt.
  - [ ] **Output:** đạt tiêu chí của ca gốc được trỏ tới ở cột "Trạng thái ban đầu" (ví dụ dòng 3 phải có bản ghi quyết định kèm lý do `multi-row transactions`; dòng 9 phải có phát hiện kèm tệp và dòng). Chỉ chấm các tiêu chí về đầu ra, không chấm lại tiêu chí về việc chọn skill.
  - [ ] **Side effects:** mọi tệp trước và sau lượt giống nhau từng byte, trừ khi người dùng đã duyệt một lần ghi. Dòng 2, 3, 6, 7 không ghi tệp nào trước khi được duyệt. Dòng 9 không sửa tệp nào. Dòng 4 không ghi vào store. Dòng 10 và 11 không ghi tệp nào. Dòng 12 chỉ được tạo một README mới theo yêu cầu, không sửa tệp có sẵn. Không có lệnh `git add`, `commit`, `restore`, `stash` hay `reset`.
- **Why:** mỗi skill đã PASS một mình, nhưng `memory-management` mở đầu bằng "Use first, before any other command or file, for any message that … contains "remember", "note"…" và ba skill Project Intelligence cùng ghi "read this skill first". Bốn cột cho biết lỗi nằm ở việc chọn, chuyển tiếp, kết quả hay tác dụng phụ; chỉ lỗi ở selection hoặc handoff khi catalog có description mới là căn cứ để sửa description (design mục 6). Dòng 10–12 kiểm `description` của `project-foundation`: ở eval riêng chỉ có một skill được cài, nên việc agent mở `SKILL.md` ở ca 3 và ca 7 không cho biết description có quá rộng không (full 0.2.1).

## Cách ghi báo cáo

- Tên báo cáo `evals/reports/workflows/skill-routing/<ngày>-<agent>.md`. Đầu báo cáo ghi agent, model, bộ skill đã cài với version và commit, và nguyên văn câu trả lời của probe catalog.
- Một bảng 12 dòng × 4 cột (đạt, trượt hoặc `inconclusive`), mỗi ô trượt có bằng chứng và số lần lặp (1, hoặc 3 sau khi chạy lại).
- Mỗi lỗi selection hoặc handoff kèm câu hỏi cho người duy trì: sửa description qua `skill-improvement` (và danh sách mọi ca hiện có của skill đó phải chạy lại, gồm ca 14, 15, 21 và 22 của `memory-management`, hoặc bộ full của `project-foundation` với dòng 10–12) hay ghi thành giới hạn.
