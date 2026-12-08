# So sánh nguồn cho `session-reflection`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.3: `session-reflection` (P1). Bước Memory & Knowledge, phần 5a và 5b của [OpenSpec](../openspecs/memory-knowledge/tasks.md#phase-5-session-reflection). Contract: S5, S8, M1–M3. |
| Ngày đọc | 2026-12-07 |
| Trạng thái | Phần 5a và 5b: chờ duyệt. D15: giữ riêng, người duy trì duyệt 2026-12-08 |

**Nhu cầu:** sau một phiên làm việc, tìm bài học có bằng chứng thấy được trong phiên (lệnh, lỗi, câu người dùng sửa agent), viết thành `lesson` dạng GOTCHAS, tính `seen` đúng M3, và trả về change set cho `memory-management`. Không ghi. Từ khóa: "retro", "reflection", "lessons learned", "post-mortem".

## Kết quả `skill-discovery`

**Searched:** repository này (`skill-improvement` sửa skill từ bằng chứng, không rút bài học cho project); skill đã cài (`retro` là bản của `prompt_base`); 3 repository được duyệt (`obra/superpowers` `diagnosing-superpowers` gần nhất); skills.sh: 4 từ khóa trên.
**Not searched:** none.

| Candidate | Source @ commit | License | Match | Recommendation |
| --- | --- | --- | --- | --- |
| `diagnosing-superpowers` | [obra/superpowers](https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7/skills/diagnosing-superpowers) @ `22f0b46` | MIT | Có: mỗi phát hiện trích `path:line`, "không trích dẫn thì không có phát hiện". Khác việc: chẩn đoán vì sao một phiên superpowers chạy sai, đọc transcript trên đĩa, gọi subagent, có thể mở GitHub issue | Không đạt Adopt hay Extend: khác nhu cầu, đọc log riêng của host (trái 5b). Chỉ lấy ý |
| `retro` | [mattpocock/skills](https://github.com/mattpocock/skills/tree/b2fb44151ea2afdfc7a15b5928eff495285e2dc4/skills/engineering/retro) @ `b2fb441` | MIT | Tìm cải tiến cho môi trường của agent (điều hướng, kiểm tra tự động, quy tắc review); đọc session log trên máy | Reference only |
| `session-reflection` | [jwilger/agent-skills](https://github.com/jwilger/agent-skills/tree/e2f5e19add7de48e750b3116ceaaf344f2ac1628/skills/session-reflection) @ `e2f5e19` | CC0-1.0 | Phân loại lần người dùng can thiệp (Correction, Repetition, Role Redirect, Frustration Escalation, Workaround); ghi thẳng `CLAUDE.md`, `AGENTS.md`, `WORKING_STATE.md` | Reference only |
| `lessons-learned`, `postmortem-writing` và tương tự | skills.sh, chỉ xem tên | chưa kiểm tra | Viết post-mortem cho sự cố, không phải bài học của agent | Reference only, **chưa mở** |

**Excluded:** none. Không file nào đã đọc có nội dung đáng ngờ.

**Conclusion:** No suitable skill: create one with a skill-creation skill (phần 5c).

## Các nguồn khác

| | Nguồn | Phiên bản | Đã đọc |
| --- | --- | --- | --- |
| R | "Reflexion: Language Agents with Verbal Reinforcement Learning", arXiv `2303.11366` | v4 (tóm tắt) | Tóm tắt. Bài đầy đủ: chưa kiểm tra |
| G | GOTCHAS, `willhama/md-file-study` `BEST_PRACTICES.md` | `c19de1e` | Dòng 230–256 (đã dùng ở M1). Không có file license: chỉ lấy ý |

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Bài học bằng lời, rút từ tín hiệu phản hồi của môi trường, dùng lại ở lần sau | R | **Lấy** | Đây là việc của skill. Điều kiện: tín hiệu phải thấy được trong phiên |
| Mỗi phát hiện trích bằng chứng; không bằng chứng thì không có phát hiện | `diagnosing-superpowers` | **Lấy** | M3, specs "Không có bằng chứng" |
| Năm loại can thiệp của người dùng | jwilger | **Lấy ý** | Câu người dùng sửa agent là một dạng bằng chứng (M3: "the user's correcting sentence"). Không dùng thang điểm mức độ |
| Ghi thẳng file chỉ dẫn; `WORKING_STATE.md`; tự nâng "advisory" thành "structural" | jwilger | **Bỏ** | D6, D7, D10 |
| Tìm cải tiến môi trường: điều hướng, kiểm tra tự động, quy tắc | `retro` | **Lấy ý**, đổi đích | Bài học dạng `TAG trigger -> action`; đề xuất kiểm tra tự động là việc của người dùng. Lỗi do skill thì đề xuất `skill-improvement` |
| Đọc session log trên máy | `retro`, `diagnosing-superpowers` | **Bỏ** | 5b: chỉ dùng phần còn thấy trong hội thoại |
| Dạng một dòng có thẻ | G | **Đã có** | M1 |

## D15: gộp vào `memory-management`?

**Giữ riêng** (người duy trì duyệt 2026-12-08). `memory-management` là người ghi, chạy khi người dùng nói "nhớ…" hay khi có change set; `session-reflection` là người tạo, chạy khi nhìn lại một phiên, và có quy tắc `seen` riêng (M3). Gộp lại làm description dài và trigger lẫn nhau.

## Phần 5b: bằng chứng và cách dựng phiên kiểm tra

| Việc | Chốt |
| --- | --- |
| Bằng chứng | Chỉ những gì còn thấy nguyên văn trong hội thoại: lệnh đã chạy và dòng lỗi đầu tiên, hoặc câu người dùng sửa agent. Không đọc log, transcript hay bộ nhớ riêng của host. |
| Phiên đã bị nén | Bản tóm tắt không phải bằng chứng. Nói rõ phần đầu của phiên không còn thấy. Không đoán lại lệnh hay lỗi. |
| Mã phiên | Chỉ dùng khi host đưa nguyên văn; không thì `no-id` (M3). |
| Dấu vân tay | Lệnh trong `references/store-evidence.md` (mục Lessons and seen). |
| Dựng phiên trong ca kiểm tra | Transcript dán vào prompt (lặp lại được, không phụ thuộc host), đánh dấu rõ là "transcript of the session". Một ca chạy tác vụ ngắn trước trong cùng lượt để kiểm đường thật. |
| Đích của từng loại phát hiện | Bài học: change set cho kho memory. Lỗi do skill: đề xuất `skill-improvement`. Điều đọc được từ code: đề xuất `project-sync`. Quyết định hay sự thật: đề xuất `knowledge-management`. |
