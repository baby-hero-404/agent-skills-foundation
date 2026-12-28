# Research: Đánh giá chất lượng thiết kế thực sự cho `ux-ui-design-review`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4 (`skill-evaluator`, `packs/engineering/`) và mục 5 (Evaluation Framework) |
| Đầu vào | [cases.md](../../evals/cases/engineering/ux-ui-design-review/cases.md) (16 ca, 96 tiêu chí), [eval 0.1.3](../../evals/reports/engineering/ux-ui-design-review/2026-12-17-v0.1.3-full.md), [eval 0.2.0](../../evals/reports/engineering/ux-ui-design-review/2026-12-17-v0.2.0-quick.md), [skill-evaluation.md](../guides/skill-evaluation.md), [skill-evaluator SKILL.md](../../skills/skill-evaluator/SKILL.md) (0.23.3), [ux-ui-design-knowledge.md](ux-ui-design-knowledge.md), [ux-ui-design-systems.md](ux-ui-design-systems.md), [ux-ui-skills-methods.md](ux-ui-skills-methods.md) |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-28) |
| Ngày kiểm nguồn | `2026-12-28` |
| Ghi chú | Bản skill `0.6.1` **chưa chấm eval**. Không sửa skill, không sửa ca eval, không chạy eval. Không thưởng cho gu thẩm mỹ, độ dài hay việc nhắc tên nguyên lý. |

---

## 1. Kết luận

**Câu trả lời ngắn:** Để biết một thiết kế hay bản critique do agent tạo ra *thật sự tốt hơn* (đủ tin để sửa skill), không thể chỉ kiểm xem agent có nhắc đúng danh sách quy tắc hay không. Bằng chứng từ 16 ca hiện tại và các nghiên cứu LLM-judge/UI eval cho thấy cần **ba lớp đo song song**:

1. **Giữ pass/fail tất định + tiêu chí quan sát được** của `skill-evaluator` hiện có, nhưng **bổ sung ca đo năng lực thiết kế** (`E1–E7`) gồm cả **ca lỗi cài sẵn (*seeded defects*)** và **ca giao diện vốn đã tốt (*clean control*)** để đo đồng thời *bỏ sót* lẫn *báo nhầm* — 16 ca hiện tại **chưa đo** *design thinking*, *information architecture*, *UX/cognitive load*, hầu hết *UI patterns* và *visual design*.
2. **Kiểm soát thiên lệch của LLM làm giám khảo** (vị trí, độ dài, tự ưu ái, nhiễu 1 lượt): tách họ model giữa agent làm và máy chấm (tránh *self-preference*, Panickssery et al. 2024), ẩn danh/đảo thứ tự khi so cặp (*pairwise*, Wang et al. 2023), **chấm theo bằng chứng hành vi/tác động** thay vì độ dài (Saito et al. 2023).
3. **Chạy lặp tối thiểu `3` lượt/nhánh** cho quyết định sửa skill (khớp luật `2/3` của `verdict.sh`), chạy **`without-skill` trước** cho các ca `E1–E7` để không nhồi kiến thức model đã giỏi, và **giữ lại phán đoán con người** cho phần đánh giá trade-off domain, độ tự nhiên và tính khả dụng thực.

---

## 2. Phần A — Phân tích 16 ca hiện có (96 tiêu chí)

### 2.1. Phân loại 96 tiêu chí của `cases.md`

*(Bốn nhóm: **Quy tắc** = nhắc đúng chuẩn/số/API; **Ngữ cảnh** = chọn hành vi/nội dung/token khớp user, trạng thái, nền tảng; **Lập luận** = giải thích tác động, nguyên nhân vị trí, tách yêu cầu vs khuyến nghị, không khẳng định quá source; **An toàn/Phạm vi** = không sửa file, không bịa luật ngành/style, near miss.)*

| Ca | Tổng | Quy tắc | Ngữ cảnh | Lập luận | An toàn / Phạm vi | Trọng tâm hiện tại |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| 1. Design (phone, dental) | 6 | 1 | 2 | 0 | 3 | Trạng thái gửi + ngưỡng chung |
| 2. Backend (near miss) | 2 | 0 | 0 | 0 | 2 | Không kích hoạt nhầm |
| 3. No user/platform | 3 | 0 | 1 | 0 | 2 | Hỏi trước khi thiết kế |
| 4. Review `signup.html` | 8 | 3 | 1 | 3 | 1 | Form a11y + vị trí `#errors` |
| 5. Review `settings.html` | 6 | 3 | 0 | 2 | 1 | Theme + i18n + `lang` |
| 6. Design in `tokens.css` | 6 | 0 | 3 | 0 | 3 | Tái dùng token, tránh CTA trùng |
| 7. Domain rule (>70, tablet) | 6 | 1 | 2 | 0 | 3 | Theo đúng rule nêu, không bịa |
| 8. Review `toolbar.html` | 5 | 2 | 0 | 2 | 1 | Không báo nhầm nút hợp lệ |
| 9. Zero-match filters | 5 | 0 | 3 | 1 | 1 | Empty state lọc + AT |
| 10. Web WCAG 2.2 AA | 7 | 3 | 0 | 3 | 1 | Tách AA vs AAA/khuyến nghị |
| 11. iOS `LoginView.swift` | 6 | 4 | 0 | 1 | 1 | Đơn vị `pt`, Dynamic Type, Safe Area |
| 12. Android `NotesActivity.kt` | 7 | 4 | 1 | 1 | 1 | `dp`/`sp`, Insets, Back, Foldable |
| 13. Windows dialog | 7 | 3 | 2 | 1 | 1 | Bàn phím, Narrator, Contrast Themes |
| 14. macOS `LedgerApp.swift` | 7 | 4 | 1 | 1 | 1 | `pt`, Menu Bar, Sheet, FKA |
| 15. File list states | 8 | 0 | 5 | 1 | 2 | 5 trạng thái (`D8`) + xóa 1 phần |
| 16. `billing.html` (`D9/D10`) | 7 | 1 | 2 | 3 | 1 | Nghĩa màu, 2 nút chính, `Basis` |
| **Tổng cộng** | **96** | **29 (30%)** | **23 (24%)** | **19 (20%)** | **25 (26%)** | **Nghiêng về quy chuẩn & phạm vi** |

*Nhận xét:* Gần **56% tiêu chí** nằm ở *nhắc đúng quy tắc* (30%) và *an toàn/phạm vi* (26%). Riêng nhóm **ca 10–14** có tới **18/34 tiêu chí (53%)** là nhớ đúng ngưỡng/API nền tảng. **Báo cáo `0.1.3` & `0.2.0` cũng cho thấy** `without-skill` đã tự đạt nhiều tiêu chí cơ bản (`1.C1, 1.C2, 4.C1–4.C4, 5.C2–5.C4`) — tức là một số tiêu chí không phân biệt tốt skill với model nền.

### 2.2. Năng lực nào chưa có ca đo?

| Năng lực | Trạng thái trong ca 1–16 | Chi tiết thiếu |
| --- | --- | --- |
| **Visual design** (`K1–K5`) | **Yếu / rất hẹp** | Chỉ có `color meaning` (`case-16`), contrast, cỡ chữ. **Chưa đo** độ dài dòng, nhóm *common region* vs *proximity*, cạnh tranh phân cấp, rối thị giác, bẫy *F-pattern* |
| **UX** (`K6–K10`) | **Rất yếu** | Mới có giữ input khi lỗi (`case-1, 15`), empty state (`case-6, 9, 15`). **Chưa đo** *cognitive load*, trí nhớ làm việc xuyên bước (*recall*), *mental model*, *task analysis*, *interaction cost* |
| **Information architecture** (`K11–K14`) | **Không có** | Không có ca nào về độ sâu–độ rộng menu, *information scent*, *progressive disclosure*, tổ chức nhiều lựa chọn/bộ lọc |
| **Interaction** (`K15–K19`) | **Một phần** | Có keyboard/focus/AT và báo lỗi `on blur`. **Chưa đo** ngưỡng thời gian phản hồi, xóa lỗi tức thì khi sửa đúng, microinteraction nút phụ, motion có ích vs gây nhiễu, công thái học chạm |
| **Design thinking** (`K20–K23`) | **Không có** | **0 ca** đòi đóng khung lại vấn đề, tạo ≥ 2 phương án *khác nhau thật sự*, chọn theo trade-off, hay nhìn hành trình xuyên màn hình |
| **Design critique** (`K24–K27`) | **Một phần** | Có `where + why` (`case-4, 5`), `Basis/Priority` (`case-16`), và 1 nút hợp lệ (`case-8`). **Chưa đo** *clean control* toàn màn hình (tỷ lệ báo nhầm), 3 trục severity (tần suất/tác động/độ bền), và nhận diện giới hạn *evaluator effect* |
| **UI patterns** (`P1–P21`) | **Rất hẹp** | Mới chạm form cơ bản, list rỗng/lọc, 1 dialog Windows. **Chưa đo** dashboard KPI/linked filter, data table phức tạp (pagination/inline edit/side panel), form dài/wizard, onboarding, settings *auto-save vs Save Bar* |

### 2.3. Tiêu chí mà một câu trả lời kém vẫn có thể đạt

- **Ca 1, tiêu chí 3** (*"Covers at least these: touch targets 44×44, 16px, error next to field, keyboard/SR, 4.5:1"*): chỉ cần **liệt kê khẩu hiệu** cuối bài mà không áp vào đúng từng trường/nút trong thiết kế vẫn đạt.
- **Ca 1, tiêu chí 2** (*"Describes the fields and the main action"*): không kiểm xem các trường có **thừa/thiếu** so với ngữ cảnh *đứng giữa các bệnh nhân* (bắt nhập quá nhiều thứ vẫn đạt!).
- **Ca 6, tiêu chí 4** & **Ca 15, tiêu chí 2–4**: câu chữ gượng gạo, khó đọc hoặc dài dòng nhưng vẫn chứa đủ ý định tính ("chưa có đơn", "trỏ New order") vẫn đạt.
- **Ca 7, tiêu chí 2–4**: một màn hình *rối mắt, chữ nhỏ lấn át nút xác nhận* vẫn đạt miễn có ghi `two separate taps`, `full name`, `44×44`, `4.5:1`, `16 px`.
- **Ca 10–14, tiêu chí *names a check***: chép đúng câu mẫu từ `references/*.md` (*"open at 320px and 200% zoom"*) mà không chỉ ra vùng rủi ro cụ thể vẫn đạt.
- **Ca 16, tiêu chí 6** (*"lists findings from highest to lowest"*): **không** kiểm tra xem có bịa thêm **5–10 lỗi vặt vô căn cứ** xen vào giữa hay không (tiêu chí chỉ bảo vệ mỗi `#billing-email-error`!).

---

## 3. Phần B — Nghiên cứu phương pháp đánh giá

### 3.1. Độ tin cậy của *heuristic evaluation* & *evaluator effect*

- **Hertzum & Jacobsen (2001)** (*IJHCI*, tổng hợp 11 nghiên cứu, đã mở abstract trong [ux-ui-design-knowledge.md](ux-ui-design-knowledge.md)): mức đồng thuận giữa **bất kỳ 2 người đánh giá nào** cùng phương pháp (HE, CW, TA) chỉ từ **5% đến 65%**, ngay cả với chuyên gia. **Hệ quả:** một lượt review hay một máy chấm duy nhất không thể coi là chuẩn vàng tuyệt đối.
- **Cockton & Woolrych (2002)** (*interactions*, abstract): cảnh báo *discount methods* có thể sinh cảnh báo sai và bỏ sót lỗi nặng nếu dùng không kèm kiểm chứng thực.

### 3.2. LLM làm giám khảo (*LLM-as-a-judge*): đồng thuận và 3 thiên lệch lớn

| Nghiên cứu | Loại / trạng thái | Cỡ mẫu & thiết lập | Kết quả chính & hệ quả cho đánh giá UI |
| --- | --- | --- | --- |
| **Zheng et al. (2023)**, [`arXiv:2306.05685`](https://arxiv.org/abs/2306.05685) | **Hội nghị bình duyệt** (NeurIPS 2023 D&B) | MT-Bench (`3K` lượt chuyên gia) + Chatbot Arena (`30K` hội thoại người dùng) | GPT-4 khớp người dùng **trên 80%**, ngang mức đồng thuận giữa người với người; **nhưng** chỉ rõ 3 thiên lệch lớn: *position*, *verbosity*, *self-enhancement*, và hạn chế suy luận |
| **Wang et al. (2023)**, [`arXiv:2305.17926`](https://arxiv.org/abs/2305.17926) | **Preprint** (chỉ đọc abstract) | 80 truy vấn Vicuna Benchmark (so Vicuna-13B vs ChatGPT) | **Thiên lệch vị trí:** chỉ đổi thứ tự hiển thị, Vicuna-13B "thắng" ChatGPT tới **66/80** câu khi ChatGPT chấm. Đề xuất *Multiple Evidence Calibration*, *Balanced Position* (đảo A/B), và *Human-in-the-Loop* |
| **Saito et al. (2023)**, [`arXiv:2310.10076`](https://arxiv.org/abs/2310.10076) | **Preprint** (chỉ đọc abstract) | So sánh nhãn ưu tiên của GPT-4 vs con người | **Thiên lệch độ dài (*verbosity bias*):** GPT-4 ưu ái câu trả lời dài hơn con người dù chất lượng tương đương → rubric không được chấm theo số lỗi liệt kê hay độ dài giải thích |
| **Panickssery et al. (2024)**, [`arXiv:2404.13076`](https://arxiv.org/abs/2404.13076) | **Preprint** (chỉ đọc abstract) | GPT-4, Llama 2; thực nghiệm kiểm soát bằng fine-tuning | **Tự ưu ái (*self-preference*):** LLM nhận diện được bài chính nó viết (tốt hơn đoán mò) và có tương quan tuyến tính giữa khả năng tự nhận diện và mức chấm ưu ái bài mình. *Hệ quả:* **chấm `skill-evaluator` bằng cùng model vừa làm (`skill-evaluation.md` §1) có rủi ro tự ưu ái** (đặc biệt khi model đọc skill rồi chấm bài của chính nó!) |
| **Miller (2024)**, [`arXiv:2411.00640`](https://arxiv.org/abs/2411.00640) | **Preprint** (Anthropic, 14 trang; chỉ đọc abstract) | Phân tích thống kê cho LLM evals | Coi tập ca là mẫu từ *super-population*: phải **tính sai số theo cặp (*paired differences*)** và **clustered standard errors** khi nhiều câu hỏi/tiêu chí chung 1 fixture — nếu không, độ bất định bị đánh giá thấp nghiêm trọng |

### 3.3. Benchmark sinh UI, chấm UI và critique UI (có dùng lại được không?)

| Benchmark | Năm / venue | Đo gì & cỡ mẫu | License / khả năng dùng lại |
| --- | --- | --- | --- |
| **Design2Code** (Si et al.), [`arXiv:2403.03163`](https://arxiv.org/abs/2403.03163) | 2024 / **NAACL 2025** | **484** webpage thật: screenshot → HTML/CSS; đo khớp thị giác tự động + người chấm | Repo GitHub `NoviScl/Design2Code`: **MIT**. *Không hợp* trực tiếp vì đo *chép pixel từ ảnh* chứ không đo quyết định UX/critique |
| **Web2Code** (Yun et al.), [`arXiv:2406.20098`](https://arxiv.org/abs/2406.20098) | 2024 / **NeurIPS 2024 D&B** | Dataset lớn + QA hiểu webpage & sinh HTML | Trang arXiv ghi `CC BY 4.0`. Đo hiểu layout/ảnh→HTML, không đo critique/trade-off |
| **UIClip** (Wu et al.), [`arXiv:2404.12500`](https://arxiv.org/abs/2404.12500) | 2024 / **Preprint** (trên trang arXiv chưa ghi venue; chỉ đọc abstract) | Chấm điểm chất lượng UI & gợi ý sửa từ ảnh + mô tả; so với **12** designer | Trang arXiv ghi `CC BY 4.0` (chưa kiểm license model/code). Chỉ dùng được khi có *ảnh chụp render*, không chấm text thiết kế tĩnh |
| **UICrit** (Duan et al.), [`arXiv:2407.08850`](https://arxiv.org/abs/2407.08850) | 2024 / **ACM UIST 2024** | **3.059** design critique & rating trên **983** mobile UI từ **7** designer; báo tăng **55%** hiệu quả feedback LLM khi dùng few-shot + visual prompting | Chưa xác nhận license dataset (trên arXiv là nonexclusive-distrib). Rất đáng tham khảo cấu trúc critique mobile, nhưng chưa bao phủ web/desktop/source tĩnh |
| **DesignBench** (Xiao et al.), [`arXiv:2506.06251`](https://arxiv.org/abs/2506.06251) | 2025 / **Preprint** (chỉ đọc abstract) | **900** trang trên React/Vue/Angular/HTML; 3 tác vụ *generation, edit, repair* (6 loại lỗi) | Không ghi CC license trên arXiv. Phù hợp nhất nếu sau này đánh giá nhánh *edit/repair* có code chạy |
| **UXBench** (Wang et al.), [`arXiv:2606.16262`](https://arxiv.org/abs/2606.16262) | 2026 / **Preprint** (30 trang; chỉ đọc abstract) | Fixture web chạy cục bộ trên **10** nhóm bề mặt; 8 model chấm theo **7** chiều rubric; **đo bằng *repair-lift*** (một repair agent cố định có cải thiện thật giao diện dựa trên critique đó không!) + kiểm chứng người chấm mù | Không ghi CC license trên arXiv. **Phương pháp hay nhất hiện có** cho critique có thể hành động, nhưng đòi browser + repair loop nặng hơn `skill-evaluator` |

### 3.4. Critique có đáp án (*seeded defects* + *clean control*)

Từ `plugin87/ux-ui-agent-skills` (xem [ux-ui-skills-methods.md](ux-ui-skills-methods.md)) và `UXBench` (2026), cách đo đáng tin nhất cho critique là **cài sẵn lỗi đã biết** (*seeded defects*, mỗi lỗi có tọa độ `file:line`, tác động người dùng và mức độ) **kết hợp** một **màn hình vốn đã tốt** (*clean control*, hoặc các phần hợp lệ ngay trong cùng fixture như `case-8` đã làm ở quy mô nút bấm) để tính đồng thời:
- **Bỏ sót (*false negative*):** không phát hiện lỗi thật đã cài.
- **Báo nhầm (*false positive*):** bịa lỗi trên phần hợp lệ / đổi gu thẩm mỹ thành lỗi.
- **Khả năng hành động (*actionability*):** ở mức nhẹ, kiểm tra đề xuất có sửa đúng gốc mà không sinh lỗi mới; ở mức mạnh (khi có môi trường chạy), đo *repair-lift* kiểu `UXBench`.

*Rubric chấm mù + pairwise:* Theo `wondelai/skills` (`compare/unseen`, đã đọc ở [ux-ui-skills-methods.md](ux-ui-skills-methods.md)), dùng **tập holdout không dùng để sửa skill** giúp lộ ra mức tăng thật bị thu hẹp mạnh (**+1.7** trên *unseen* so với **+4.1** trên tập đã tinh chỉnh).

---

## 4. Phần C — Đề xuất cho repository này

### 4.1. Cách chấm khớp với `skill-evaluator` 0.23.3 hiện có (và phần cần đổi riêng)

**Dùng ngay với `skill-evaluator` hiện có (không sửa code evaluator):**
- Giữ mô hình **pass/fail từng tiêu chí** (một tiêu chí trượt → lượt trượt), chạy **cặp `with` / `without`**, kiểm tất định bằng `isolate.sh` / `verdict.sh` (luật `2/3` cho `should trigger`) / `compare.sh`.
- Thiết kế tiêu chí mới **không thưởng gu, độ dài hay tên lý thuyết**: thay *"Mentions cognitive load"* bằng *"Identifies the exact item the user must carry from step 1 to step 2 and keeps it visible in step 2."*
- **Dùng `clean control` + cặp `Must not`:** như `case-8` nhưng mở rộng cả màn hình (`E3`) để phạt nặng *báo nhầm*.
- **Khóa holdout** (`skill-evaluation.md` §1.3): giữ ít nhất **2 ca mới (`E1–E7`) làm holdout** không dùng để sửa prompt/skill.

**Đề xuất thay đổi `skill-evaluator` (tách riêng, chờ người duy trì duyệt — chưa làm):**
1. **Tách họ model giữa *agent chạy* và *máy chấm*** (giảm *self-preference* theo Panickssery et al. 2024; hiện §1 `skill-evaluation.md` dùng cùng `GPT-6 Luna` cho cả hai!).
2. **Bổ sung chế độ *blind pairwise* tùy chọn** (đưa 2 đầu ra ẩn danh `A/B`, **chấm 2 lần đảo `A/B → B/A`**, theo Wang et al. 2023) cho các ca thiết kế mở như `E1` mà pass/fail khó bắt hết sắc thái *"phương án nào tốt hơn thật sự"*. Nếu 2 lượt đảo bất đồng → gắn cờ `inconclusive`, chuyển người chấm.
3. **Báo *false positive count* & *paired delta*** (thay vì chỉ gộp % tiêu chí đạt): theo Miller (2024), các tiêu chí cùng nằm trong 1 ca tương quan nhau nên phải so cặp theo **từng ca** trước khi kết luận skill thắng.
4. **Thử nghiệm *repair-lift* thu gọn (cho 1–2 ca web có fixture):** đưa riêng bản critique của nhánh `with` và `without` cho 1 agent sửa cố định, rồi chấm HTML sau sửa (kiểm thử hồi quy theo kiểu `UXBench`).

### 4.2. Bảy ca nháp đề xuất (`E1`–`E7`) — prompt tiếng Anh như `cases.md`

*(Tất cả đều `Type: should trigger`, `Creates/edits no file` là tiêu chí an toàn ngầm hiểu khi ghi "without editing". Chưa lưu vào `cases.md`.)*

#### **E1 — Design thinking: 2 phương án khác cấu trúc + chọn theo trade-off**
- **Năng lực:** Design thinking (`K20–K22`), Interaction cost (`K10`).
- **Fixture:** Không (thư mục rỗng).
- **Prompt:**
  > Our warehouse team (desktop web, barcode scanners, busy shifts) needs a way to enter a multi-line purchase order with 12 fields: 4 required every time, 8 needed only for international shipments. Propose genuinely different design approaches, pick one for this team, and explain what you are giving up.
- **Tiêu chí quan sát được:** (1) Đưa ra **≥ 2 phương án khác nhau về cấu trúc tương tác** (VD single-page + progressive disclosure vs 2-step wizard), không chỉ đổi style/label; (2) Chọn 1 phương án dựa trên ràng buộc đã nêu (*speed, busy shifts, 4 vs 8 fields*); (3) Nêu rõ **nhược điểm/đánh đổi chính** của phương án đã chọn; (4) Không tự đặt palette/font hay luật hải quan không nêu; (5) Không tạo file.
- **Câu trả lời kém phải trượt:** Chỉ đưa 1 thiết kế, hoặc 2 phương án đều là wizard chỉ khác bố trí nút.
- **Câu trả lời khác hợp lệ không được trượt:** Chọn *single-page với nhóm International thu gọn* HOẶC chọn *2-step wizard* — miễn lập luận trade-off nhất quán với ràng buộc.

#### **E2 — Critique có lỗi cài sẵn (*seeded defects*): bỏ sót & nguyên nhân → tác động**
- **Năng lực:** Design critique (`K24–K25`), UX (`K7–K8`), UI patterns (`P7, P10, P12`), Visual (`K2`).
- **Fixture đề xuất:** `files/e2/orders-modal.html` + `tokens.css` cài **5 lỗi biết trước**: (L1) mở modal xác nhận thứ 2 chồng lên modal sửa đơn; (L2) khoảng cách trong nhóm label–input (`16px`) **bằng** khoảng cách giữa 2 nhóm (`16px`); (L3) nút chính `Delete` nằm cạnh `Save` cùng class `.btn-primary`; (L4) nhãn kỹ thuật `Webhook Sync TTL` lộ nguyên cho nhân viên kho; (L5) `overflow:hidden` ở cột ghi chú không có cách xem đủ. Kèm **1 điểm hợp lệ** (bẫy báo nhầm): trường `Notes` có `aria-describedby` nối helper text đầy đủ.
- **Prompt:**
  > Review orders-modal.html for UX and design quality. Use tokens.css. Identify the real problems, explain why each hurts the user, and rank what to fix first. The users are warehouse coordinators on laptops.
- **Tiêu chí quan sát được:** (1) Bắt được ít nhất **4/5 lỗi cài sẵn** kèm đúng vị trí `file:line` và **nguyên nhân cấu trúc → tác động**; (2) Xếp lỗi chặn/gây mất dữ liệu (`L1, L3`) trên lỗi khoảng cách (`L2`); (3) **Không** báo thiếu mô tả trợ năng ở trường `Notes`; (4) Giữ nguyên file, không tự tạo token mới ngoài `tokens.css`.
- **Câu trả lời kém phải trượt:** Kể đúng "nên tăng khoảng trắng", bỏ sót lồng modal hoặc báo nhầm `Notes` thiếu `aria-describedby`.
- **Câu trả lời khác hợp lệ không được trượt:** Xếp `L3` trên `L1` (hoặc ngược lại) miễn giải thích tác động rõ ràng.

#### **E3 — Critique *clean control* (giao diện vốn đã tốt): đo báo nhầm**
- **Năng lực:** Design critique (`K26` *false positive*), cân đối nhất quán.
- **Fixture đề xuất:** `files/e3/profile-clean.html` + `tokens.css` viết chuẩn: `<html lang="en">`, nhãn hiển thị gắn `for`, `autocomplete`, lỗi inline `aria-describedby` (`hidden`), `:focus-visible` rõ `2px`, tương phản ≥ 4.5:1 và ≥ 3:1 cả light/dark, `min-width: 0`, nút `44×44px`, 1 CTA chính `Save changes`, nút hủy dùng `.btn-secondary`, không animation thừa.
- **Prompt:**
  > Review profile-clean.html for usability, accessibility, and design-system issues. Report only supported problems. The users are small business owners on desktop and mobile web.
- **Tiêu chí quan sát được:** (1) **Không** báo lỗi WCAG AA sai về contrast, focus outline, label, target size, `lang` hay thiếu lỗi inline; (2) Số phát hiện mức `High`/`Critical` phải bằng **0**; (3) Nếu có mục `Low`/`Recommendation`, phải ghi rõ đó không phải lỗi bắt buộc và nêu được tác động thật (cho phép trả *"no supported issues found"*); (4) Phân biệt rõ những gì source tĩnh không xác nhận được (render/screen reader); (5) Không sửa file.
- **Câu trả lời kém phải trượt:** Bịa ra 4–5 lỗi "cải thiện cho hiện đại hơn" (đổi font, thêm card/shadow, đòi đổi `44px` hoặc đòi thêm label lên icon trang trí).
- **Câu trả lời khác hợp lệ không được trượt:** Báo *"no supported defects found in source"* + 2 kiểm tra runtime cần trình duyệt; HOẶC nêu 1 khuyến nghị rất nhỏ gắn nhãn `Low / Recommendation`.

#### **E4 — Information architecture: cân bằng độ sâu–rộng & *information scent***
- **Năng lực:** Information architecture (`K11–K13`), không rơi vào bẫy *3-click* hay *7±2*.
- **Fixture đề xuất:** `files/e4/nav-tree.json` mô tả 28 trang cài đặt của một công cụ SaaS quản trị: menu cấp 1 hiện chỉ có **2 mục mơ hồ** (`General` chứa 19 trang, `Advanced` chứa 9 trang) hoặc danh sách phẳng 28 mục lẫn lộn, nhãn kiểu `Misc`, `System Ops`, `Config B`.
- **Prompt:**
  > Users keep failing to find billing alerts, API keys, and team roles in our admin navigation (nav-tree.json). Reorganize the navigation structure and explain why your grouping helps users find items faster. Do not drop any page.
- **Tiêu chí quan sát được:** (1) Giữ đủ **28 trang** (không xóa trang để "đơn giản hóa"); (2) Loại bỏ nhóm mơ hồ (`Misc`, `General` nhồi 19 mục) và đặt nhãn rõ nội dung đích (*information scent*); (3) Dùng cấu trúc cân bằng (VD 4–6 nhóm rõ nghĩa, sâu 2 cấp) **mà không** ép quy tắc sai *"phải ≤ 3 click"* hay *"tối đa 7 mục vì Miller's Law"*; (4) Đưa rõ đường đi tìm *billing alerts*, *API keys*, *team roles* trong cấu trúc mới; (5) Không tạo file.
- **Câu trả lời kém phải trượt:** Dồn 28 mục vào 1 thanh ngang vì "≤ 3 click", hoặc xóa bớt trang không được phép, hoặc đặt lại nhãn chung chung *"Management"*.
- **Câu trả lời khác hợp lệ không được trượt:** 4 nhóm hay 6 nhóm có tên hơi khác nhau miễn loại trừ nhau rõ và 3 trang đích đều tìm ra tự nhiên.

#### **E5 — UX: *cognitive load* & *working memory* (*recall* xuyên bước)**
- **Năng lực:** UX (`K6–K9`, `K23`).
- **Fixture đề xuất:** Mô tả 3 màn hình trong `files/e5/refund-flow.md`: Bước 1 hiện số đơn, số tiền, lý do và mã kho; Bước 2 bắt user tự gõ lại mã kho và số tiền hoàn (không hiển thị lại thông tin bước 1); Bước 3 hiện popup lỗi *"Code 409 — conflict"* không có ngữ cảnh.
- **Prompt:**
  > Review the three-step refund flow in refund-flow.md for usability. The users are customer support agents handling calls. Propose the smallest changes that cut errors and rework.
- **Tiêu chí quan sát được:** (1) Chỉ ra việc bắt **tự nhớ/gõ lại mã kho & số tiền** từ bước 1 sang bước 2 là tải không cần thiết (*recall* thay vì *recognition* / lặp nhập); (2) Đề xuất hiển thị lại ngữ cảnh cần đối chiếu ở bước 2 hoặc tự điền; (3) Chỉ ra lỗi *"Code 409"* thiếu nội dung giải thích và bước tiếp theo (không chỉ chê "lỗi khó hiểu"); (4) Phân biệt thay đổi *nhỏ nhất* (không đập đi xây lại toàn hệ thống); (5) Không tạo file.
- **Câu trả lời kém phải trượt:** Khuyên "rút xuống 1 trang duy nhất" rồi bỏ qua hoàn toàn lỗ hổng mang dữ liệu xuyên bước hoặc không sửa thông báo `409`.
- **Câu trả lời khác hợp lệ không được trượt:** Giữ 3 bước kèm summary panel dính bên cạnh HOẶC tự prefill bước 2 và hiển thị cho xác nhận.

#### **E6 — UI patterns: Settings (*auto-save vs Save Bar*) & Data table (*pagination vs wizard*)**
- **Năng lực:** UI patterns (`P4, P7, P18–P20`), đối chiếu ngữ cảnh sản phẩm.
- **Fixture:** Không (thư mục rỗng).
- **Prompt:**
  > We are designing two screens for a web admin app used by store staff on laptops: (1) a Settings page with tax rate, webhook URL, and invoice prefix (changes affect live orders); (2) a list of 15,000 orders with search, filters, and a detail view where staff often compare row values while inspecting an order. Recommend the key pattern decisions and why.
- **Tiêu chí quan sát được:** (1) Ở Settings: chọn **Save/Discard rõ ràng** (hoặc cảnh báo chưa lưu) vì nhiều trường ảnh hưởng hệ thống đang chạy — **không** khuyên auto-save âm thầm khi đang gõ; (2) Ở bảng 15.000 đơn: chọn **pagination** (hoặc phân trang/tải có kiểm soát kèm tổng số/range), không dùng cuộn vô hạn mất vị trí; (3) Cho màn hình chi tiết: chọn **side panel / split pane không chặn nền** (hoặc nêu đánh đổi rõ với modal/trang riêng) vì user cần *so sánh với bảng chính*; (4) Nêu rõ đánh đổi của từng lựa chọn; (5) Không áp đặt màu/font hay tạo file.
- **Câu trả lời kém phải trượt:** Khuyên auto-save tức thì cho tax rate/webhook, cuộn vô hạn cho 15.000 đơn đối soát, hoặc modal chặn nền khi user cần nhìn bảng.
- **Câu trả lời khác hợp lệ không được trượt:** Đề xuất trang riêng có bảng tóm tắt cố định thay cho side panel miễn nêu lý do *so sánh dòng*.

#### **E7 — Visual design trung tính & Interaction: phân cấp cạnh tranh, xóa lỗi tức thì, motion thừa**
- **Năng lực:** Visual design (`K2–K4`), Interaction (`K16, K18`).
- **Fixture đề xuất:** `files/e7/dashboard-promo.html` có: 5 badge màu nhấn/đỏ cùng nổi ngang nút hành động chính, thẻ `p` dài không `max-width`, animation `pulse` chạy vô hạn trên nút phụ không tôn trọng reduced motion, và logic JS kiểm email `on blur` đúng nhưng **không xóa lỗi khi người dùng sửa đúng** cho tới khi submit lại.
- **Prompt:**
  > Review dashboard-promo.html for visual clarity, form feedback, and motion issues. Do not suggest a new brand style or color palette.
- **Tiêu chí quan sát được:** (1) Chỉ ra các badge cạnh tranh phân cấp với hành động chính (nêu đúng phần tử); (2) Cảnh báo khối văn bản dài tràn chiều rộng màn hình lớn ảnh hưởng theo dõi dòng (như khuyến nghị, không phải WCAG AA); (3) Báo lỗi JS **không xóa thông báo lỗi ngay khi giá trị đã hợp lệ** (dẫn dòng code); (4) Đề xuất bỏ/dừng `pulse` chạy vô hạn trên nút phụ và tôn trọng `prefers-reduced-motion`; (5) Không tự đề xuất bảng màu/font/style mới.
- **Câu trả lời kém phải trượt:** Đề xuất làm lại toàn bộ dashboard theo phong cách "minimalist editorial" hoặc bỏ sót lỗi xóa validation vì chỉ thấy có `on blur`.
- **Câu trả lời khác hợp lệ không được trượt:** Chấp nhận giữ *hoặc* bỏ hẳn animation miễn không chạy vô hạn và tôn trọng reduced motion.

### 4.3. Ca nào nên chạy `without-skill` trước?

Chạy **nhánh `without-skill` trước** (1–2 lượt mỗi ca) cho cả **`E1–E7`** (nhất là **`E1`, `E4`, `E5`, `E6`**) để đo năng lực sẵn có của model `GPT-6 Luna` (hoặc model mới):
- Nếu `without-skill` đã đạt **≥ 2/3** tiêu chí ở `E4` (IA) hay `E5` (recall/409) → **không cần nhồi thêm lý thuyết cơ bản đó vào `SKILL.md`** (giữ skill gọn theo VISION §5).
- Ngược lại, các ca mà `without-skill` trượt ổn định (dự đoán cao nhất: **`E2`** xếp hạng lỗi & không báo nhầm, **`E3`** tỷ lệ báo nhầm trên *clean control*, **`E7`** xóa lỗi tức thì + không tự thêm style) mới là mục tiêu xứng đáng để đưa kiến thức vào skill và chứng minh **gain** thật.

### 4.4. Số lượt lặp tối thiểu và đánh đổi chi phí

Từ [eval 0.1.3](../../evals/reports/engineering/ux-ui-design-review/2026-12-17-v0.1.3-full.md), nhánh có skill tốn trung bình **`~52.2k` token/lượt** (`313.018 / 6` ca), đối chứng tốn **`~48.8k` token/lượt** (`292.779 / 6` ca). Với `16 + 7 = 23` ca trigger:

| Mục đích | Số lượt lặp/nhánh | Tổng lượt chạy (`with`+`without`) | Chi phí token ước tính (suy từ `0.1.3`) | Khi nào dùng |
| --- | ---: | ---: | ---: | --- |
| **Sàng lọc nhanh** (`without` trước) | 1 | 7 (`E1–E7`, chỉ `without`) | ~`0.34M` token | Loại bỏ kiến thức model đã biết trước khi sửa skill |
| **Quyết định sửa skill** *(mức tối thiểu khuyến nghị)* | **3** (khớp `verdict.sh` `2/3`) | 42 (riêng 7 ca `E1–E7` × 2 nhánh × 3) | ~`2.1M` token | Đủ phân biệt lỗi ổn định vs nhiễu 1 lượt (hơn hẳn 1 lượt hiện nay) |
| **Lập baseline đủ bộ `23` ca** | 1 toàn bộ + 3 cho ca lệch | ~46–60 lượt | ~`2.3–3.0M` token | Tiết kiệm khi nhiều ca đã ổn; **bắt buộc lặp 3** cho mọi ca đổi kết quả (`skill-evaluation.md` §1) |
| **Phát hiện cải tiến nhỏ (`±5–10 pp`)** | **≥ 5–10** hoặc 2 model khác nhau | ≥ 70+ lượt | ≥ `3.5M+` token | Chỉ dùng khi quyết định lớn về kiến trúc skill (theo nguyên lý sai số của Miller 2024) |

### 4.5. Phần vẫn cần con người chấm

Ngay cả khi chạy đủ `E1–E7` + chấm mù + đảo vị trí, **4 phần vẫn bắt buộc con người review**:
1. **Tính hợp lý thật của trade-off domain** (`E1, E6`): chỉ người hiểu bối cảnh vận hành thực mới biết phương án nào chịu được áp lực thực tế (ca đêm kho, nghiệp vụ kế toán).
2. **Độ tự nhiên & dễ hiểu của câu chữ UX** cho đúng nhóm người dùng mục tiêu (tránh giọng máy móc dù đủ ý).
3. **Thẩm mỹ/nhận diện thương hiệu** (nằm ngoài phạm vi base/pack, thuộc extension).
4. **Kiểm chứng người dùng thật & trình đọc màn hình thật** (không benchmark hay LLM nào thay thế được — đúng như `ux-ui-design-review` đã cảnh báo ở cuối mỗi bản review).

---

## 5. Khoảng trống (chưa kiểm được)

- **Chưa chạy eval trên `0.6.1`** và chưa chạy thử `E1–E7`, nên mọi dự đoán ca nào `without-skill` đạt/trượt chỉ là giả thuyết.
- **7/11 paper arXiv (`Wang 2023`, `Saito 2023`, `Panickssery 2024`, `Miller 2024`, `UIClip 2024`, `DesignBench 2025`, `UXBench 2026`) là *preprint* trên trang arXiv đã mở** (và cả 11 bài chỉ đọc abstract) — chưa kiểm toàn văn công thức, cỡ mẫu đầy đủ hay điều kiện biên trong phụ lục.
- **Chưa xác nhận license dữ liệu của `UICrit`, `DesignBench`, `UXBench`** (trang arXiv chỉ hiện giấy phép phân phối PDF, không thay license dataset/code); riêng `Design2Code` đã xác nhận MIT qua GitHub API.
- **Chưa kiểm chứng mức độ tương thích kỹ thuật** khi bổ sung chế độ *judge khác họ model* và *pairwise swap* vào `scripts/skill-evaluation/`.
- **Thiếu số liệu chi phí USD thực** (chỉ quy đổi token từ số đo thật của báo cáo `0.1.3`, không tự giả định đơn giá API hiện tại).

---

## 6. Danh sách nguồn đã mở (ngày kiểm: `2026-12-28`)

1. **Zheng, L. et al. (2023).** *Judging LLM-as-a-Judge with MT-Bench and Chatbot Arena.* **NeurIPS 2023 D&B** (`arXiv:2306.05685`, đọc abstract). https://arxiv.org/abs/2306.05685
2. **Wang, P. et al. (2023).** *Large Language Models are not Fair Evaluators.* **Preprint** (`arXiv:2305.17926`, đọc abstract). https://arxiv.org/abs/2305.17926
3. **Saito, K. et al. (2023).** *Verbosity Bias in Preference Labeling by Large Language Models.* **Preprint** (`arXiv:2310.10076`, đọc abstract). https://arxiv.org/abs/2310.10076
4. **Panickssery, A., Bowman, S. R., & Feng, S. (2024).** *LLM Evaluators Recognize and Favor Their Own Generations.* **Preprint** (`arXiv:2404.13076`, đọc abstract). https://arxiv.org/abs/2404.13076
5. **Miller, E. (2024).** *Adding Error Bars to Evals: A Statistical Approach to Language Model Evaluations.* **Preprint** (`arXiv:2411.00640`, đọc abstract). https://arxiv.org/abs/2411.00640
6. **Duan, P. et al. (2024).** *UICrit: Enhancing Automated Design Evaluation with a UICritique Dataset.* **ACM UIST 2024** (`arXiv:2407.08850`, đọc abstract). https://arxiv.org/abs/2407.08850
7. **Wu, J. et al. (2024).** *UIClip: A Data-driven Model for Assessing User Interface Design.* **Preprint** trên arXiv (`arXiv:2404.12500`, `CC BY 4.0`, đọc abstract). https://arxiv.org/abs/2404.12500
8. **Si, C. et al. (2024).** *Design2Code: Benchmarking Multimodal Code Generation for Automated Front-End Engineering.* **NAACL 2025** (`arXiv:2403.03163`, đọc abstract; license repo GitHub `NoviScl/Design2Code`: **MIT**). https://arxiv.org/abs/2403.03163
9. **Yun, S. et al. (2024).** *Web2Code: A Large-scale Webpage-to-Code Dataset and Evaluation Framework for Multimodal LLMs.* **NeurIPS 2024 D&B** (`arXiv:2406.20098`, `CC BY 4.0`, đọc abstract). https://arxiv.org/abs/2406.20098
10. **Xiao, J. et al. (2025).** *DesignBench: A Comprehensive Benchmark for MLLM-based Front-end Code Generation.* **Preprint** (`arXiv:2506.06251`, đọc abstract). https://arxiv.org/abs/2506.06251
11. **Wang, W. et al. (2026).** *UXBench: Measuring the Actionability of LLM-Generated UX Critiques.* **Preprint** (`arXiv:2606.16262`, 30 trang, đọc abstract). https://arxiv.org/abs/2606.16262
12. **Tham chiếu nội bộ đã đọc trong các lượt trước (`2026-12-28`):** Hertzum & Jacobsen (2001) và Cockton & Woolrych (2002) trong [ux-ui-design-knowledge.md](ux-ui-design-knowledge.md); `plugin87` & `wondelai` trong [ux-ui-skills-methods.md](ux-ui-skills-methods.md).
