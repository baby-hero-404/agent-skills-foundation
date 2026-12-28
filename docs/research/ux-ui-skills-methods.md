# Research: Phương pháp suy luận và tự kiểm tra của 10 published UX/UI skill

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4 (Adapt, `packs/engineering/`, 4 phương thức mở rộng) và mục 5 (Research & Review Requirements; Core vs Extension Boundary) |
| Đầu vào | [skill-standard.md](../../core/standards/skill-standard.md) (B1–B10), [sources.md](../../skills/skill-discovery/references/sources.md), [SKILL.md](../../packs/engineering/ux-ui-design-review/SKILL.md) (0.6.1), [spec.md](../openspecs/ux-ui-design-review-platforms/spec.md) (D1–D10), [ux-ui-platforms.md](ux-ui-platforms.md) mục 3 (không lặp lại bảng đó) |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-28) |
| Ngày kiểm nguồn | `2026-12-28` |
| Phạm vi đọc | 5 skill bắt buộc + 5 skill chuyên biệt (design critique, UX heuristics, IA). Nguồn ngoài `sources.md` chỉ dùng **tham khảo phương pháp**, không phải để Adopt. **Chỉ đọc** qua GitHub API/raw; không cài, không chạy script. |

> **An toàn:** Quét từ khóa red-flag trên toàn bộ 26 file đã tải (không phát hiện prompt injection hay lệnh đánh cắp dữ liệu; chỉ có tham chiếu `API key` tài liệu ở `ui-ux-pro-max` và biến môi trường `.env` trong script eval của `impeccable`). Số lượt cài/sao từ `docs/research/notes/` **không** được dùng làm bằng chứng chất lượng.

---

## 1. Kết luận

**Điểm đáng chú ý nhất:** Trong 10 skill đã đọc, **chỉ 2 bộ (`wondelai/skills` và `plugin87/ux-ui-agent-skills`) có bằng chứng eval thực chất đo chất lượng đầu ra**; `impeccable` có eval đo khả năng *trigger/routing*; `ui-ux-pro-max-skill` chỉ đo độ liên quan truy vấn CSV (`NDCG/MRR`), **không** đo chất lượng UI đầu ra. 6 skill còn lại **không có bằng chứng eval**.

**Cơ chế làm agent suy luận và tự kiểm tốt hơn thật sự:** Không nằm ở thêm lời dặn dài mà ở (1) **cấu trúc bắt buộc đặt ngay đầu file** (`plugin87` đo được 1/3 lượt bỏ qua khi bị chôn sau 29 dòng nền), (2) **tách ngữ cảnh người tạo khỏi người phê bình** (`context: fork` ở `plugin87/critique`), (3) **phân chế độ bề mặt** (*Persuade/Operate/Read/Experience* ở `impeccable`), (4) **kiểm thử phản chứng chống mặc định** (*two-pass + counterfactual* ở `frontend-design`), và (5) **fallback trung thực `"not verified"`** khi thiếu công cụ kiểm (`plugin87/design-review`).

**Cập nhật mới so với `ux-ui-platforms.md` (`2026-12-17`):** Tại commit `18e8440f8e`, `vercel-labs/web-design-guidelines` (v1.1.0) **đã ngừng tải rule qua mạng**, chuyển sang đóng gói tĩnh `references/command.md` ghim SHA + `SHA-256` (*"Do not fetch rules from the network"*).

---

## 2. Phương pháp đáng học (`M1`–`M12`) và phương pháp không nên học

### 2.1. Phương pháp đáng học (trung lập về style)

| ID | Phương pháp & vấn đề giải quyết | Skill nguồn | Cách áp dụng trung lập style | Chi phí token | Rủi ro | Cách kiểm chứng |
| --- | --- | --- | --- | --- | --- | --- |
| **M1** | **Tách *critic* khỏi ngữ cảnh người tạo** (`context: fork`): chống thiên vị tự khen lập luận của chính mình | `plugin87/critique` | Cho phép gọi subagent chỉ nhận *artifact + yêu cầu*, không gửi chuỗi lập luận lúc thiết kế | Cao (~2× token cho lượt review) | Phụ thuộc harness hỗ trợ subagent/fork; vẫn có *evaluator effect* | Chạy cùng đầu vào: in-session vs fresh-context, đếm lỗi thật bắt thêm |
| **M2** | **Đưa block quyết định bắt buộc lên đầu file** (*position matters*): tránh bỏ sót bước đầu | `plugin87/design-screen` | Đặt khối `For / Mode / Constraints` ngay sau mô tả ngắn, trước phần giải thích nền | Rất thấp (~0) | Ép viết sớm khi thiếu thông tin (giữ ngoại lệ hỏi ở `SKILL.md:16`) | So tỷ lệ hoàn thành mục `For:` ở 3+ lượt eval (trace) |
| **M3** | **Fallback trung thực khi thiếu tool/kit** (`not verified`, liệt kê phần bỏ qua): chống bịa số đo | `plugin87/design-review` | Chuẩn hóa câu khai báo *"không chạy được X → mục Y chưa xác minh"* (mở rộng `SKILL.md:70`) | Rất thấp | Nếu diễn đạt quá rụt rè, agent bỏ qua kiểm tra tĩnh có thể làm | Ca eval không có browser: bắt lỗi bịa tương phản/reflow runtime |
| **M4** | **4 chế độ bề mặt** (*Persuade / Operate / Read / Experience*) + *"refinement preserves; redesign replaces"* | `impeccable` | Dùng chế độ làm điều kiện ưu tiên (VD *Operate* ưu tiên quét nhanh/nhất quán thay vì táo bạo) | Thấp (+~80 token) | **Chú ý D7/B1:** không để *Persuade* kéo agent sang tự chọn palette/font | Ca *Operate* (dashboard) vs *Read* (docs): kiểm khác biệt đề xuất |
| **M5** | **Two-pass + phép kiểm phản chứng** (*similar prompt test*): tránh thiết kế mặc định máy móc | `frontend-design` | Sau bản phác `Flow`, tự hỏi *"một đề bài khác cùng loại có ra đúng bản y hệt không?"*, sửa nếu có | Thấp (+~150 token) | Dễ làm quá đà khi user muốn bám chặt mẫu chuẩn | Eval bài toán mở + bài toán có design system có sẵn |
| **M6** | **Tách *đã thấy* vs *suy đoán* + đếm người *sai nhưng tự tin*** (*wrong-but-sure*) | `wondelai/ux-heuristics` | Mọi phát hiện ghi rõ quan sát vs suy luận (`SKILL.md:70`); xếp hạng lỗi *âm thầm không ai sửa* cao hơn lỗi dễ thấy | Thấp (+~100 token) | Không áp con số phạt điểm trừ 10→0 chưa có cơ sở | Ca lỗi im lặng (VD xóa không undo/giá ẩn) vs lỗi chữ nhỏ |
| **M7** | **Giải quyết xung đột heuristic** (4 cặp: Simplicity vs Flexibility, Consistency vs Context, Efficiency vs Error Prevention, Discoverability vs Minimalism) | `wondelai/ux-heuristics` | Khi 2 quy tắc kéo ngược nhau, ghi rõ lựa chọn & lý do (hợp `K22`) | Thấp | Kể tên lý thuyết suông nếu không gắn hệ quả người dùng | Ca eval có 2 nguyên tắc đối nghịch (VD ca 7: an toàn vs ít chạm) |
| **M8** | **Phép kiểm *Dark Patterns* công bằng:** *"Người dùng có rời màn hình với niềm tin sai về chuyện gì xảy ra/phải trả không?"* | `wondelai/ux-heuristics` | Thêm 1 câu kiểm trong Review cho luồng hủy/thanh toán/đồng ý | Rất thấp | Không suy diễn pháp lý (giữ ranh giới `SKILL.md:41`) | Ca eval hủy gói (mở rộng `case-16`) |
| **M9** | **Walkthrough đa vai trò** (người mới → người quen → từng task flow) | `Owl-Listener/heuristic-evaluation` | Lặp nhanh 2 góc nhìn trên luồng chính trước khi xếp hạng | Thấp–Vừa | Tăng độ dài báo cáo nếu mọi lỗi đều lặp 2 lần | Eval tính năng dùng hằng ngày vs onboarding |
| **M10** | **Ghim rule tĩnh + SHA-256** (thay vì tải mạng) & **phỏng vấn IA có câu trả lời đề xuất** | `web-design-guidelines` v1.1.0; `julianoczkowski/IA` | Bám sát **B8** (tự chứa); khi hỏi thiếu thông tin thiết yếu, kèm *phương án khuyến nghị* để user chốt nhanh | Thấp | Đề xuất sẵn có thể dẫn hướng câu trả lời người dùng | Kiểm 0 lời gọi mạng + số lượt hỏi giảm trong eval |
| **M11** | **Rubric eval *Must contain / Must not* + holdout `unseen/` + đo `activation`** | `Owl-Listener` (`EVALS.md`); `wondelai` (`compare/unseen`); `impeccable` (`activation.eval.mjs`) | Học cho quy trình `evals/` và `skill-evaluator` của repository (không đưa vào runtime skill) | 0 ở runtime | Chi phí API chạy nhiều model/mẫu | So điểm tuned vs unseen (`wondelai`: 4.1 → 1.7 điểm) |
| **M12** | **Tự động hóa bước tất định bằng script/gate** (và **chỉ ra** phần script không kiểm được) | `plugin87` (`accuracy_report.mjs`, `gate.mjs`); `taste-skill` (`look.mjs`) | Khớp **B7/B10**; *hiện skill chưa có script*, chỉ nên dùng cho `webapp-audit` hoặc tương lai có browser | 0 ở Markdown | Sai dương tính nếu gate đo sai mốc thời gian (xem lỗi 450 ms ở `plugin87`!) | Replay fixture tốt/xấu (`good/` pass, `bad/` fail) |

### 2.2. Phương pháp không nên học (và lý do)

- **Hardcode palette/font/style theo ngành hoặc cấm tuyệt đối 1 nhóm font** (`frontend-design`, `taste-skill`, `ui-ux-pro-max`): vi phạm **B1** & **D7** (cá nhân hóa/thẩm mỹ thuộc extension).
- **Ép cấu trúc/số lượng cố định** (VD `taste-skill`: *"tối thiểu 8 section"* cho mọi website): biến khẩu vị thiết kế thành luật cứng, hỏng trên bài toán gọn.
- **Ép `Stop` hook / cài CLI nặng / tải asset từ mạng** (`taste-skill` hook 600s, `plugin87` bắt cài kit 2.839 file qua `npx`): vi phạm **B8** (tự chứa), **B9** (dừng hỏi khi thêm dependency), không dùng được ở chế độ read-only.
- **Chấm điểm tổng 100% có trọng số tùy ý (`20/20/20/20/10/10`) hoặc thang `10/10` trừ điểm cố định** (`plugin87/design-review`, `wondelai`): tạo ảo giác chính xác định lượng khi thực tế là phán đoán định tính (chính `plugin87/critique:91-93` cảnh báo *"judgement, not measurement"*).
- **Lệnh bắt buộc tạo/ghi file (`INFORMATION_ARCHITECTURE.md`, `MASTER.md`, ảnh chụp `.design/`)** (`julianoczkowski`, `ui-ux-pro-max --persist`): trái quy tắc *"Answer in the conversation"* (`SKILL.md:12`) của `ux-ui-design-review`.
- **Tạo ảnh qua API ngoài** (`ui-ux-pro-max/design` hướng dẫn đặt `GEMINI_API_KEY`/`MUAPI_API_KEY`...): ngoài phạm vi review tĩnh và rủi ro phụ thuộc/bí mật.
- **Dùng mô tả skill nhồi danh sách từ khóa 118 từ** (`impeccable` `previous` bị cắt budget ở Claude Code; xem mục 3.6).

---

## 3. Phân tích chi tiết từng skill (10 skill)

*(Viết tắt: **Tổ chức** = nạp luôn / nạp khi cần / độ dài; **Suy luận** = quy trình & dòng; **Scripts/Refs**; **Kiểm soát** = chặn thật vs lời nhắc; **Eval** = bằng chứng thực nghiệm.)*

### 3.1. `frontend-design` — `anthropics/skills`
- **Nguồn & license:** `719bc4d770751e89b8937629f83a2f87bcdef070` (`2026-12-22`), **Apache-2.0** (`skills/frontend-design/LICENSE.txt`). Đã đọc: `SKILL.md` (71 dòng), `LICENSE.txt`.
- **Tổ chức:** Chỉ 1 file `SKILL.md` (71 dòng, ~9.4 KB), nạp toàn bộ; không có `references/` hay `scripts/`.
- **Suy luận:** Xác định chủ đề/khán giả nếu brief thiếu (`SKILL.md:12`), sau đó **two-pass**: phác token 4–6 hex + type + layout ASCII + nguyên tắc (`:42-48`) → **tự duyệt kế hoạch bằng câu hỏi phản chứng** trước khi code (`:50`) → tự phê bình kèm screenshot nếu có, bỏ 1 chi tiết thừa (`:56`).
- **Scripts/Refs:** Không có.
- **Kiểm soát:** **Chỉ là lời nhắc** (mạnh về danh sách 5 "AI tells" `:34-40` nhưng không có check tự động).
- **Eval:** **Không có bằng chứng** (không có eval liên quan trong `anthropics/skills`).
- **Điểm yếu & gu cá nhân:** Rất nặng định hướng thẩm mỹ studio (*distinctive, opinionated, palette 4–6 hex*, `:8,44`), cảnh báo cả nền kem + đất nung `#D97757` (gu Anthropic/Claude) — **không** hợp làm chuẩn trung tính base.

### 3.2. `web-design-guidelines` — `vercel-labs/agent-skills`
- **Nguồn & license:** `18e8440f8e9eebe072fe1617bf19af957e942a97` (`2026-12-11`), **unknown license** (không có `license` trong frontmatter và không có root `LICENSE`). Đã đọc: `SKILL.md` (51 dòng), `references/command.md` (191 dòng).
- **Tổ chức:** `SKILL.md` siêu gọn (51 dòng) điều phối đọc `references/command.md` (191 dòng, nạp khi review).
- **Suy luận:** Rất tuyến tính: đọc checklist → đọc file → quét toàn bộ rule → xuất định dạng `file:line` (`SKILL.md:14-18`). Không bắt nêu vấn đề, không tạo phương án, không tự phê bình.
- **Scripts/Refs:** Chỉ 1 reference **ghim snapshot commit + `SHA-256`** (`:21-29`, *"Do not fetch rules from the network"* — **đã sửa lỗi tải mạng cũ**). Không có script.
- **Kiểm soát:** **Chỉ là lời nhắc**; định dạng gọn nhưng không phân biệt yêu cầu WCAG vs khuyến nghị.
- **Eval:** **Không có bằng chứng** trong repo cho skill này.
- **Điểm yếu & gu cá nhân:** Không mang palette/font, nhưng chứa quy tắc biên tập/hiệu năng/stack web (dấu ngoặc cong, v.v. đã phân loại ở `ux-ui-platforms.md`), thiếu tư duy thiết kế & giải thích tác động người dùng.

### 3.3. `taste-skill` (`design-taste-frontend` 2.6) — `Leonxlnx/taste-skill`
- **Nguồn & license:** `033b4aa63209158a6a8dd90c8a20bc2e782efbca` (`2026-12-25`), **MIT** (root). Đã đọc: `skills/taste-skill/SKILL.md` (68 dòng), `subskills/space/SKILL.md` (12), `subskills/type/SKILL.md` (18), `README.md` (đọc chọn lọc).
- **Tổ chức:** `SKILL.md` gọn (68 dòng) + **15 subskills** (`subskills/*/SKILL.md`, vi phạm độ sâu 1 cấp A4 của Skill Standard) + thư viện 3.821 file HTML/scripts/assets.
- **Suy luận:** Học 3 trang đối chiếu (`SKILL.md:20`) → chạy `style.mjs` rút hướng bố cục, giữ 5 phù hợp rồi chạy lại 1 lần (`:24-30`), hỗ trợ `--count 3 --sheet` cho phương án thay thế (`:32`) → build → chạy `look.mjs` chụp ảnh & soi bản thu nhỏ 1/4 (`:56-62`).
- **Scripts/Refs:** Cốt lõi phụ thuộc Node 22+ (`style.mjs`, `button.mjs`, `sign.mjs`, `rates.mjs`, `look.mjs`, `gate.mjs`).
- **Kiểm soát:** **Chặn thật một phần** qua `hooks.Stop` chạy `scripts/gate.mjs --hook claude` (`SKILL.md:7-12`, timeout 600s) + kiểm ảnh local.
- **Eval:** **Không có bằng chứng** so sánh có/không có skill trong repo (chỉ có 1 file HTML demo tên `sec-comparison-benchmark-bars.html`).
- **Điểm yếu & gu cá nhân:** Rất nặng khẩu vị (*"ít nhất 8 section"*, cấm serif mặc định, cấm card trio/badge/glow, bắt chọn màu từ chất liệu `:38,50-54`), repo quá lớn, phụ thuộc `Stop` hook đặc thù Claude Code.

### 3.4. `ui-ux-pro-max-skill` — `nextlevelbuilder/ui-ux-pro-max-skill`
- **Nguồn & license:** `336a501bafa5d34c3d91f39b45d35636d410252b` (`2026-12-27`), **MIT** (root). Đã đọc: `.claude/skills/ui-ux-pro-max/SKILL.md` (245 dòng), `.claude/skills/design/SKILL.md` (358 dòng), `scripts/evaluate-relevance.py` (90 dòng đầu).
- **Tổ chức:** `SKILL.md` 245 dòng (10 ưu tiên + workflow dài) + `references/` + CSV lớn + 22/23 stack (repo 823 file, 7 skill trong `.claude/skills/`, bản sao trong `cli/assets/`).
- **Suy luận:** Trích product/audience/style/stack (không đoán stack `:72`) → Query Contract 1 ý chính (`:45-58`), kiểm `--rtl` (`:62`), **0-result không bịa** (`:192-197`) → `--design-system` + 3 dials (`--variance/--motion/--density`, `:129-144`) → pre-delivery checklist (`:243-245`). Không có bước tạo phương án đối lập hay tự phê bình độc lập.
- **Scripts/Refs:** `scripts/search.py` (Python stdlib, tìm CSV) + xuất DTCG/CSS tokens (`:108-126`).
- **Kiểm soát:** **Chỉ là lời nhắc** (trừ logic truy xuất CSV). `design/SKILL.md:314-324` hướng dẫn gọi API tạo ảnh bên ngoài.
- **Eval:** Có `scripts/evaluate-relevance.py` (257 dòng) nhưng **chỉ đo độ liên quan truy xuất CSV** (`ndcg_at_k`, `precision_at_k`, `reciprocal_rank`), **không có bằng chứng** agent tạo/review UI tốt hơn khi có skill.
- **Điểm yếu & gu cá nhân:** Mang 80 style, 194 bảng màu ngành, 74 font pairing, dials thẩm mỹ, 23 stack, và cơ chế `--persist MASTER.md` ghi file vào repo.

### 3.5. `ux-ui-agent-skills` — `plugin87/ux-ui-agent-skills`
- **Nguồn & license:** `615d3196cb8d69641df11424bf77111712619dfb` (`2026-12-24`), **MIT** (root). Đã đọc: `.claude/skills/{critique,design-review,design-screen,gate}/SKILL.md` (40–167 dòng), `evals/RESULTS.md` (180 dòng đầu), kiểm sự tồn tại `evals/HARNESS.md`.
- **Tổ chức:** 27 `SKILL.md` chuyên biệt trong hệ sinh thái 2.839 file (`tokens/`, `scripts/`, `.claude/agents/design-critic.md`); các skill **trỏ ra ngoài thư mục skill** (`${CLAUDE_SKILL_DIR}/../../../...`, vi phạm **B8** của Foundation).
- **Suy luận:**
  - `design-screen`: đặt **Brief Inference bắt buộc ngay đầu file** kèm *stop condition* (`:10-32`) + bảng handoff sang `data-dashboard`/`redesign`/`brandkit` (`:55-63`) → build → gate → adversarial critic.
  - `critique`: **`context: fork`** (`:8-11`), không xem lập luận người tạo, cấm critique mù từ source (`:46-51`), chạy script trước rồi viết phán quyết không làm mềm (`:53-77`).
  - `design-review`: chấm 6 chiều có trọng số (`20/20/20/20/10/10`) + Nielsen 10 heuristics (`:29-39`).
- **Scripts/Refs:** Hệ gate rất mạnh (`accuracy_report.mjs`, `verify_overflow.mjs`, `verify_responsive.mjs`, `verify_states.mjs`, `taste_audit.mjs`, `slop_tells.mjs`, `contrast.py`).
- **Kiểm soát:** **Chặn thật mạnh nhất trong 10 skill** (gate browser + all-or-nothing `N/N` ở `gate/SKILL.md:27-35`), cộng chế độ `guidance-only` trung thực khi thiếu kit (`design-review/SKILL.md:14-24`).
- **Eval:** **Có bằng chứng nghiêm túc** (`evals/RESULTS.md`): 4 brief, tách bạch *in-session (contaminated)* với **BLIND subagent** và **BLIND plugin route** (`2026-10-08`). Đáng quý: báo cáo cả **lỗi false positive của chính gate** (`verify_reduced_motion` 450 ms timer!) và ghi thẳng *không chứng minh được taste* hay chuyển giao ở các lượt đầu. **Chưa có đối chứng *without-skill***.
- **Điểm yếu & gu cá nhân:** Quá nặng (2.839 file, cần `npx init`/plugin); *taste rules* (`Mood: expensive`, danh sách cấm card đều) thiên thẩm mỹ cá nhân; `design-review` dùng điểm trọng số tùy ý.

### 3.6. `impeccable` (v4.13.21) — `pbakaus/impeccable`
- **Nguồn & license:** `4216d6b1d942f86182a098b63badabaff4019138` (`2026-12-28`), **Apache-2.0**. Đã đọc: `.claude/skills/impeccable/SKILL.md` (69 dòng), `tests/skill-behavior/activation.eval.mjs` (120 dòng đầu).
- **Tổ chức:** `SKILL.md` điều phối gọn (69 dòng, 23 lệnh con) + `reference/*.md` nạp theo lệnh + đóng gói cho ~26 agent dir (5.349 file tổng).
- **Suy luận:** Chạy `scripts/impeccable context` nạp `PRODUCT.md`/`DESIGN.md` (`:19`) → chọn **1 trong 4 Mode** (`Persuade/Operate/Read/Experience`, `:26-34`) → tách rõ *Refinement preserves; redesign replaces* (`:15`) → nạp `craft-floor.md` trước khi sửa UI (`:21`).
- **Scripts/Refs:** Có launcher/script kiểm context, `shot`, detector (63 quy tắc theo README, chưa mở mã nguồn detector).
- **Kiểm soát:** Hỗn hợp: có check context/detector + lời nhắc (tài liệu quy định *"brief wins"*, `:14`).
- **Eval:** Có **`tests/skill-behavior/activation.eval.mjs`** (54 ca × mẫu × 2 model so với 11 skill cạnh tranh!) **đo độ chính xác triggering của `description`** (dẫn baseline: Sonnet `55%`, Gemini `89%` recall). Chưa thấy bằng chứng *with-vs-without* chất lượng thiết kế trong các file đã đọc (`views-eval/` chưa đọc).
- **Điểm yếu & gu cá nhân:** Quá rộng (23 lệnh con, 5.349 file), hướng *"out-of-distribution craft"*, *"award-winning design director"* (`:10`) thiên thẩm mỹ sáng tạo, có lệnh `overdrive`/`delight`.

### 3.7. `design-critique` — `anthropics/knowledge-work-plugins`
- **Nguồn & license:** `cda82fc853026cda5cfac488ea6d931cf5c89859` (`2026-12-18`), **Apache-2.0**. Đã đọc: `design/skills/design-critique/SKILL.md` (118 dòng).
- **Tổ chức:** 1 file đơn 118 dòng, nạp toàn bộ (phụ thuộc tùy chọn Figma/feedback connectors).
- **Suy luận:** Khung 5 mục: First Impression 2s → Usability → Visual Hierarchy → Consistency → Accessibility (`:29-55`); nhắc phản hồi khớp giai đoạn (*exploration vs polish*, `:63`). Không bắt tạo phương án thay thế hay tự phản biện.
- **Scripts/Refs:** Không có.
- **Kiểm soát:** **Chỉ là lời nhắc** (mẫu bảng không có cột `Basis` hay `file:line`).
- **Eval:** **Không có bằng chứng**.
- **Điểm yếu & gu cá nhân:** Khá chung chung (trừ ý khớp giai đoạn), nhắc *"emotional reaction"*, có mục *"What Works Well"* dễ dẫn đến làm mềm phê bình (`plugin87` cố ý cấm điều này).

### 3.8. `ux-heuristics` (1.8.0) — `wondelai/skills`
- **Nguồn & license:** `5702729f134fbaeb290d59ef438f561826affcb1` (`2026-12-25`), **MIT**. Đã đọc: `ux-heuristics/SKILL.md` (259 dòng), `evals/README.md` (43 dòng). *(Chú ý: đường dẫn thực tế ở gốc repo, không phải `skills/ux-heuristics/`.)*
- **Tổ chức:** `SKILL.md` 259 dòng + references (`krug-principles.md`, `nielsen-heuristics.md`, `heuristic-conflicts.md`, `dark-patterns.md`, `wcag-checklist.md`, `cultural-ux.md`, `audit-template.md`).
- **Suy luận:** **Quy trình 9 bước rất sắc** (`:19-46`): chốt độ dài 85% trước → liệt kê mọi ràng buộc → **đếm thành công là *kết quả đúng*, tách nhóm *sai nhưng tự tin*** → **tách *seen* khỏi *inferred*** → xếp hạng theo tác hại (lỗi ẩn trên lỗi thấy) → khớp cách sửa với giới hạn → viết copy dùng được ngay → lập kế hoạch kiểm chứng (đặt ngưỡng trượt trước!). Có mục **Heuristic Conflicts** (`:222-229`) và **Dark Patterns** (`:231-235`).
- **Scripts/Refs:** Chỉ `references/` (không có script runtime).
- **Kiểm soát:** **Chỉ là lời nhắc** (có bước `Before sending, check` `:38-42`).
- **Eval:** **Bằng chứng mạnh nhất trong 10 repo** (`evals/README.md`): `154` ca routing + `67` ca task (*with-without*) + `compare/` chấm mù bởi 3 model (3 lượt/nhánh) **kèm tập holdout `compare/unseen/`**. Kết quả công bố (`2026-12-24`): trên 10 skill ngẫu nhiên ở tập `unseen`, **dẫn trung bình `1.7` điểm** (so với `4.1` điểm trên tập đã tinh chỉnh) và nhánh có skill thắng `29/40` cặp. *(Chưa kiểm riêng điểm của `ux-heuristics`.)*
- **Điểm yếu & gu cá nhân:** **Lưu ý chi tiết lỗi thời:** dòng `:150` vẫn viết *"Working memory holds ~7 items"* (mâu thuẫn `K7` Cowan 2001, dù dòng `:185` đã sửa đúng về menu!). Ngoài ra có công thức điểm `10/10` cứng (`:49`) và link Amazon affiliate ở cuối file (`:247`).

### 3.9. `information-architecture` — `julianoczkowski/designer-skills`
- **Nguồn & license:** `c259656c76d9758d7ead46b0d2f125cbe84f8665` (`2026-07-06`), **Apache-2.0**. Đã đọc: `information-architecture/SKILL.md` (111 dòng), `design-review/SKILL.md` (120 dòng đầu).
- **Tổ chức:** `SKILL.md` 111 dòng + template trong thân file (không `references/`, không `scripts/`).
- **Suy luận:** Đọc brief → **khảo sát cấu trúc route/nav/URL/data layer có sẵn** (`:21-28`, tránh bỏ qua cái đã xây) → **phỏng vấn 5 câu kèm câu trả lời khuyến nghị** (`:30-38`) → xuất `INFORMATION_ARCHITECTURE.md` (site map, nav model, hierarchy, flows, naming, content growth plan, URL strategy).
- **Scripts/Refs:** Không có.
- **Kiểm soát:** **Chỉ là lời nhắc** (anh em `design-review` ép chụp ảnh Playwright ở `:30-55` nhưng cũng chỉ bằng văn bản).
- **Eval:** **Không có bằng chứng** (0 file eval trong repo).
- **Điểm yếu & gu cá nhân:** Gắn chặt thư mục `.design/<slug>/`, giả định web router (Next/React/Vue/SvelteKit), tự ghi file vào repo.

### 3.10. `heuristic-evaluation` — `Owl-Listener/designer-skills`
- **Nguồn & license:** `42241ae6e1f74a536a731923b4ea3ec24a3a6a43` (`2026-11-30`), **MIT**. Đã đọc: `prototyping-testing/skills/heuristic-evaluation/SKILL.md` (41 dòng), `design-research/skills/qual-quant-triangulation/EVALS.md` (83 dòng).
- **Tổ chức:** 1 file rất ngắn (41 dòng) trong thư viện 111 skill.
- **Suy luận:** Walkthrough **3 lượt**: *người mới* → *người quen* → *từng task flow* (`:20-26`), ghi heuristic + location + severity `0–4`.
- **Scripts/Refs:** Không có.
- **Kiểm soát:** **Chỉ là lời nhắc**.
- **Eval:** **Không có bằng chứng** cho `heuristic-evaluation`. Điểm sáng ở skill anh em `qual-quant-triangulation/EVALS.md`: thiết kế rubric *Must contain / Must not* rất sắc để chặn câu trả lời sáo rỗng.
- **Điểm yếu & gu cá nhân:** Quá sơ sài (chỉ liệt kê 10 heuristics Nielsen), không có cách phân biệt source vs runtime hay tránh false positive.

---

## 4. Adopt / Configure / Extend / Create, tách skill hay giữ 1, và mâu thuẫn D1–D10

### 4.1. Quyết định theo năng lực (VISION mục 4)

| Năng lực | Khuyến nghị | Lý do (kèm kiểm `sources.md`) |
| --- | --- | --- |
| **Visual design** (nguyên tắc chung, không gu) | **Extend** `ux-ui-design-review` | `frontend-design`/`taste-skill` quá nặng thẩm mỹ cá nhân (vi phạm B1/D7); chỉ rút `M4`, `M5` trung tính vào skill hiện có; phần palette/font/style thuộc **extension riêng** |
| **UX** (cognitive load, mental model, working memory, wrong-but-sure) | **Extend** `ux-ui-design-review` | `wondelai/ux-heuristics` rất mạnh nhưng nằm ngoài `sources.md` (chỉ tham khảo `M6–M8`) và còn sót chi tiết `~7 items` |
| **Information architecture** | **Extend** (mức nhẹ trong `ux-ui-design-review`) hoặc **Create** ở extension nếu cần tài liệu sitemap đầy đủ | `julianoczkowski/IA` ngoài `sources.md`, ghi file và gắn router web; với `ux-ui-design-review` chỉ cần nguyên tắc `K11–K14` + `M10` |
| **Interaction** | **Extend** `ux-ui-design-review` | Đưa `K15–K19` và checklist `web-design-guidelines` đã lọc ở `ux-ui-platforms.md` |
| **Design thinking** (framing, phương án song song, trade-off) | **Extend** (gọn, tùy chọn cho đề bài mở) | Đưa `M5`, `K20–K22`; chưa thấy published skill trong `sources.md` làm riêng phần này trung tính |
| **Design critique** | **Extend** `ux-ui-design-review` (hoặc tách — xem 4.2) | `anthropics/knowledge-work-plugins/design-critique` (Apache-2.0, ngoài `sources.md`) còn chung chung; rút `M1`, `M3`, `M6`, `M9` mạnh hơn nhiều |
| **UI patterns** (`P1–P21`) | **Extend** qua `references/pattern-*.md` (xem `ux-ui-design-systems.md`) | Chưa có published skill trung tính đa nền tảng nào đáp ứng `D3/D5/B8` |
| **Kiểm soát bằng gate/script** | **Không gộp** vào `ux-ui-design-review` | Thuộc `webapp-audit` (live QA) hoặc `skill-evaluator` (học `M11` cho holdout & routing) |

*Ghi chú về `web-design-guidelines` (`vercel-labs`):* Dù nằm trong `sources.md`, skill này ở commit `18e8440f8e` **không có license** (*unknown license*), nên vẫn **không đủ điều kiện Adopt nguyên bản** (theo `ux-ui-platforms.md` mục 3.3).

### 4.2. Giữ 1 skill hay tách (ví dụ `design` vs `critique`) theo B2?

**B2** (`skill-standard.md:70`): *"Give each skill one job. Its description must be clear enough for an agent to distinguish it from other skills in the same system."*

| Lựa chọn | Đánh giá theo B2 & vận hành | Rủi ro |
| --- | --- | --- |
| **1. Giữ 1 skill `ux-ui-design-review`** (thêm chế độ *Mode* & tùy chọn *fresh-context critique*) | Một việc rộng (*"thiết kế & review màn hình tĩnh, không sửa code"*), ranh giới rõ với `webapp-audit` (chạy site thật) và backend; đã có ca routing kiểm rồi (`spec.md`) | `SKILL.md` có thể tiến gần trần 500 dòng nếu nhồi thêm mọi thứ (cần đẩy `P#` sang `references/`) |
| **2. Tách thành 2 skill (`ui-design` và `ui-critique`)** | Đúng chữ *"1 việc"* của B2 hơn nếu dùng **`context: fork`** kiểu `plugin87/critique` | **Trùng từ khóa routing rất cao** (*"review/fix/redesign my screen"*), phá `M4` (bối cảnh liền mạch giữa thiết kế & review), nhân đôi công bảo trì eval (B4) và chi phí `description` (`impeccable` đã cho thấy description tranh nhau làm tụt recall!) |

**Khuyến nghị:** **Giữ 1 skill `ux-ui-design-review` ở thời điểm hiện tại**, giữ rõ ranh giới với `webapp-audit`, dùng `references/` phẳng để tránh phình `SKILL.md`. Khi muốn chạy phản biện khách quan (**M1**), chỉ cần ghi hướng dẫn *"nếu agent hỗ trợ subagent/fork, gọi lượt critique chỉ mang artifact + tiêu chí"* — chưa cần tách thành 2 skill riêng cho tới khi eval `0.6.1+` chứng minh `SKILL.md` bị quá tải hoặc trượt routing. *Người duy trì quyết định.*

### 4.3. Mâu thuẫn với D1–D10 (không tự quyết)

| Ý tưởng học được | Mâu thuẫn | Lựa chọn |
| --- | --- | --- |
| **M1** (gọi subagent/fork cho critique) | Quy tắc repo AGENTS.md #7 (*"Một agent tại một thời điểm"* khi sửa repo; nhưng review là read-only) & tính đơn giản | (a) Ghi như tùy chọn khi runtime hỗ trợ (chỉ read-only); (b) Bỏ, chỉ dùng checklist tự bác bỏ `K26` trong cùng lượt |
| **M4** (chế độ *Persuade / Experience* khuyến khích sáng tạo mạnh) | **D7** & **B1** (không áp đặt thẩm mỹ) | (a) Giữ 4 chế độ nhưng chỉ điều khiển *ưu tiên tiêu chí* (quét nhanh vs thuyết phục), **không** tự chọn palette/font; (b) Chỉ giữ *Operate / Read / Persuade* ở mức cấu trúc |
| **M5** (*two-pass* tự sửa phương án mặc định) | **D9** (*"Nothing new"* khi đã có design system) | (a) Chỉ bật phản chứng `M5` khi **không** có design system / đề bài mở; (b) Bỏ |
| **M12** (đưa script check vào skill) | **D3/D7/B8** (skill tĩnh read-only, chưa có browser deps) | (a) Giữ `ux-ui-design-review` không script; chỉ bổ sung gate/script cho `webapp-audit` và `skill-evaluator`; (b) Thêm script kiểm CSS/HTML tĩnh thuần stdlib sau khi eval chứng minh cần (B10) |

---

## 5. Khoảng trống (chưa kiểm được)

- **Chưa đọc toàn bộ mọi file phụ** trong các repo khổng lồ: `plugin87/.claude/agents/design-critic.md`, `plugin87/evals/HARNESS.md`, `plugin87/scripts/*`, `impeccable/reference/critique.md`, `impeccable/tests/views-eval/*`, mã nguồn `taste-skill/scripts/*`, và `wondelai/skills/evals/compare/tasks/` (chỉ đọc phần tổng kết công bố, **không** chạy lại hay kiểm chứng độc lập các số liệu của `plugin87`, `impeccable`, `wondelai`).
- **Chưa kiểm điểm riêng của `ux-heuristics`** trong `wondelai/skills` (bài `evals/README.md` báo trung bình 10 skill ngẫu nhiên).
- **Chưa kiểm chéo dữ liệu người dùng thật** cho các phương pháp `M1–M10` (mới chỉ dựa tài liệu & kết quả tự công bố của 2–3 tác giả repo).
- **`vercel-labs/web-design-guidelines`** vẫn ghi *unknown license* ở cấp skill tại commit `18e8440f8e`; **cần rà lại** nếu sau này muốn Adopt.

---

## 6. Danh sách nguồn (đã đọc qua GitHub API / `raw.githubusercontent.com`, `2026-12-28`)

| # | Repository | Commit SHA (đầy đủ) | Ngày commit | License (cấp skill/repo) | `sources.md`? | File chính đã đọc |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `anthropics/skills` | `719bc4d770751e89b8937629f83a2f87bcdef070` | 2026-12-22 | Apache-2.0 (`LICENSE.txt`) | Có | `skills/frontend-design/{SKILL.md,LICENSE.txt}` |
| 2 | `vercel-labs/agent-skills` | `18e8440f8e9eebe072fe1617bf19af957e942a97` | 2026-12-11 | **unknown** (không có field/file) | Có | `skills/web-design-guidelines/{SKILL.md,references/command.md}` |
| 3 | `Leonxlnx/taste-skill` | `033b4aa63209158a6a8dd90c8a20bc2e782efbca` | 2026-12-25 | MIT (root) | Ngoài | `skills/taste-skill/SKILL.md`, `subskills/{space,type}/SKILL.md`, `README.md` |
| 4 | `nextlevelbuilder/ui-ux-pro-max-skill` | `336a501bafa5d34c3d91f39b45d35636d410252b` | 2026-12-27 | MIT (root) | Ngoài | `.claude/skills/{ui-ux-pro-max,design}/SKILL.md`, `scripts/evaluate-relevance.py` |
| 5 | `plugin87/ux-ui-agent-skills` | `615d3196cb8d69641df11424bf77111712619dfb` | 2026-12-24 | MIT (root) | Ngoài | `.claude/skills/{critique,design-review,design-screen,gate}/SKILL.md`, `evals/RESULTS.md` |
| 6 | `pbakaus/impeccable` | `4216d6b1d942f86182a098b63badabaff4019138` | 2026-12-28 | Apache-2.0 (root) | Ngoài | `.claude/skills/impeccable/SKILL.md`, `tests/skill-behavior/activation.eval.mjs` |
| 7 | `anthropics/knowledge-work-plugins` | `cda82fc853026cda5cfac488ea6d931cf5c89859` | 2026-12-18 | Apache-2.0 (root) | Ngoài | `design/skills/design-critique/SKILL.md` |
| 8 | `wondelai/skills` | `5702729f134fbaeb290d59ef438f561826affcb1` | 2026-12-25 | MIT (root) | Ngoài | `ux-heuristics/SKILL.md`, `evals/README.md` |
| 9 | `julianoczkowski/designer-skills` | `c259656c76d9758d7ead46b0d2f125cbe84f8665` | 2026-07-06 | Apache-2.0 (root) | Ngoài | `{information-architecture,design-review}/SKILL.md` |
| 10 | `Owl-Listener/designer-skills` | `42241ae6e1f74a536a731923b4ea3ec24a3a6a43` | 2026-11-30 | MIT (root) | Ngoài | `prototyping-testing/skills/heuristic-evaluation/SKILL.md`, `design-research/skills/qual-quant-triangulation/EVALS.md` |
