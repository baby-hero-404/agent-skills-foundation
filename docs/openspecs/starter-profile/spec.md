# Spec: Bộ skill khởi đầu, phần còn thiếu

| | |
| --- | --- |
| Phục vụ | [ROADMAP](../../ROADMAP.md) chặng F (published skills và packs). [VISION](../../VISION.md) mục 2 (Layer 2: Shared Capabilities), mục 3 (`packs/`), mục 5 (Core Objective "Ưu tiên tái sử dụng các published skills"; Success Criteria 3), mục 6 (vòng đời, dùng để xếp nhóm). |
| Liên quan | [published-skills](../published-skills/proposal.md) (D2 ghim commit, D3 cập nhật, D4 vị trí ca kiểm tra trong pack, D5 pack chỉ tạo khi có skill thật); [extensions](../extensions/proposal.md) (profile chỉ là danh sách); [prompt-base-audit.md](../../research/prompt-base-audit.md). |
| Quy mô | Medium, gộp một tệp theo yêu cầu của người duy trì (2026-12-09): một spec chung để tạo mọi skill còn thiếu |
| Trạng thái | **Đã duyệt** (người duy trì chốt 5 câu hỏi mục 8, 2026-12-09). Mục 20 và 21 (`deep-research`, `evidence-evaluation`) và thay đổi ở dòng 6 (`spec-authoring`) **đã duyệt** (người duy trì, 2026-12-09; phương thức Adapt, sau đối chiếu ở [replacement-matrix.md](../../research/replacement-matrix.md#đối-chiếu-bổ-sung-với-hai-nguồn-mới-2026-12-09)). Chưa tạo, chưa tải skill nào. Cột nguồn của mục 3–19 là gợi ý của người duy trì, chưa được đối chiếu |

## 1. Phạm vi

Người duy trì đề xuất 16 mục, rồi thêm 3 mục (`python-best-practices`, `golang-best-practices`, `ux-ui-pro-max`, 2026-12-09). Quyết định (người duy trì, 2026-12-09): **mục nào repository đã có thì không tạo; mục nào chưa có thì tạo bằng spec này.**

### 1.1. Đã có: không tạo

| # | Mục | Đã có bằng |
| --- | --- | --- |
| 1 | `find-skills` | `skill-discovery` |
| 2 | `build-skill` | `skill-creator` |
| 8 | `init-context` | `project-bootstrap` (cùng `project-sync`, `context-audit`) |
| 9 | `rule-discovery` | `rule-discovery` |
| 10 | `project-memory` | `memory-management` (cùng `memory-consolidation`, `knowledge-*`) |
| 5 | `domain-modeling` | Phần lớn đã được `knowledge-management` làm (mục `term` giữ thuật ngữ và từ cần tránh). Coi là đã có |
| 16 | `retro` | Phần lớn đã được `session-reflection` làm (rút bài học từ một phiên). Coi là đã có |

Hai mục cuối (5, 16) trùng một phần chứ không hoàn toàn. Theo quyết định trên, spec này **không** tạo chúng. Nếu sau này thấy thiếu một hành vi cụ thể, đó là việc của `skill-improvement` trên skill hiện có.

### 1.2. Chưa có: tạo bằng spec này

| # | Skill | Nguồn gợi ý | Phương thức | Nhóm vòng đời (VISION mục 6) |
| --- | --- | --- | --- | --- |
| 3 | `brainstorm` | Superpowers (`obra/superpowers`) | Adopt hoặc Adapt | 1. Discovery & Definition |
| 4 | `grill-me` | Matt Pocock | Adopt | 1. Discovery & Definition |
| 6 | `spec-authoring` | Bản sẵn có `openspec-authoring` (audit: "Giữ", pack engineering; `prompt_base` @ `b68124b`); tham khảo định dạng ở `Fission-AI/OpenSpec` | Adapt: đưa lên chuẩn, tách phần cá nhân hóa, viết lại cho người dùng mới dễ hiểu (xem 3.1) | 2. Architecture & Design; 5. Planning |
| 7 | `spec-review` | Khái niệm của Spec Kit | Adapt (chỉ lấy ý tưởng, viết lại) | 2. Architecture & Design |
| 11 | `writing-for-agents` | Matt Pocock | Adopt | 4. AI Agent Foundation |
| 12 | `systematic-debugging` | Superpowers | Adopt | 6. Implementation & Delivery |
| 13 | `code-review` | Published skills | **Evaluate** trước, rồi Adopt, Adapt hoặc bỏ | 6. Implementation & Delivery |
| 14 | `verification-before-completion` | Superpowers | Adopt | 6. Implementation & Delivery |
| 15 | `handoff` | Matt Pocock | Adopt | 7. Continuous Improvement |
| 17 | `python-best-practices` | Bản sẵn có (audit: "Giữ", pack engineering) | Adapt: đưa lên chuẩn, tách phần cá nhân hóa | 6. Implementation & Delivery |
| 18 | `golang-best-practices` | Bản sẵn có (audit: "Giữ", pack engineering) | Adapt: đưa lên chuẩn, tách phần cá nhân hóa | 6. Implementation & Delivery |
| 19 | `ux-ui-pro-max` | Bản published đối chiếu theo audit (`ui-ux-pro-max-skill`) | Adopt hoặc Adapt, **sau khi tách** phần "Edu PWA" sang extension (D6 của published-skills) | 6. Implementation & Delivery (thiết kế giao diện web, mobile) |
| 20 | `deep-research` | `affaan-m/ecc` `deep-research` @ `4adeee6` (MIT), đối chiếu ở [replacement-matrix.md](../../research/replacement-matrix.md#đối-chiếu-bổ-sung-với-hai-nguồn-mới-2026-12-09) | Adapt: bỏ phụ thuộc MCP `firecrawl`/`exa` và phần subagent song song, dùng công cụ web có sẵn của agent | 1. Discovery & Definition |
| 21 | `evidence-evaluation` | `research-source-note` ([examples/research-profile](../../../examples/research-profile/skills/research-source-note/SKILL.md)); lấy ý từ `research-ops` của `affaan-m/ecc` @ `4adeee6` | Adapt: không Adopt skill nào của nguồn ngoài | 1. Discovery & Definition |

Mười bốn skill: chín từ danh sách đầu, ba (17–19) và hai (20–21) do người duy trì thêm. Repository chưa có skill nào làm việc của 17–19; `mobile-design` và `webapp-audit` (nhóm design của audit) không thuộc danh sách này. Tên là tên mục tiêu của skill trong repository; nếu bản Adopt có tên khác, giữ tên gốc của nguồn và ghi bí danh trong README của pack.

## 2. Quyết định

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Đặt ở `packs/engineering/<skill>/SKILL.md` (vị trí theo D4 của published-skills). Cài bằng adapter: `--source packs/engineering`. Profile "khởi đầu" là một README liệt kê pack này và các skill đã có ở 1.1. | Quy tắc 5 của `AGENTS.md`: bộ này là một lựa chọn của người duy trì, không phải base; D5: pack chỉ tạo khi có skill thật. |
| D2 | Mỗi skill đi qua cùng một quy trình (mục 4). Không viết hàng loạt. | Skill Engineering đã có đủ công cụ; hàng loạt che lỗi từng skill. |
| D3 | **Adopt:** lấy nguyên từ published skill, ghim commit, giữ giấy phép, ghi `metadata.origin`. **Adapt:** viết lại theo Skill Standard, chỉ lấy ý tưởng, ghi nguồn. **Native:** tự viết theo định dạng gốc của nguồn nhưng nội dung của ta. **Bản sẵn có:** audit chỉ giữ 8 skill của `prompt_base` (trong đó `brainstorm`, `openspec-authoring`, `python-best-practices`, `golang-best-practices` thuộc spec này); chúng được đưa lên chuẩn bằng `skill-creator` (chế độ "bring up to standard"), ghi nguồn là commit của `prompt_base`, và tách phần cá nhân hóa. Mọi thứ khác của `prompt_base` hoặc `~/.claude/skills` không được mang sang. | Audit: "chỉ giữ 8 skill", "mọi thành phần khác đều bỏ, không mang sang". |
| D4 | Skill Adopt không sửa thư mục gốc. Ca kiểm tra viết ở `packs/engineering/evals/<skill>/cases.md` nếu skill gốc không có `evals/cases.md` (D4 của published-skills). | Không tạo bản thứ hai để sửa. |
| D5 | Mục đầu tiên được Adopt (theo thứ tự mục 5) là lần thử thật cho cơ chế ghim, cập nhật, rollback của chặng F (Success Criteria 3). Nếu cơ chế chưa có, mục này tạm dừng chờ chặng F viết nó. | Tránh làm hai lần. |
| D6 | `code-review` là Evaluate: đối chiếu từ 2 published skill trở lên, và chọn một hoặc bỏ. Không tạo nếu không published skill nào đạt chuẩn. | Người duy trì ghi "Evaluate". |

## 3. Yêu cầu chung cho mỗi skill

Mỗi skill mới phải:

1. Qua `skills-ref validate` (B6) và được `make verify` quét.
2. Có `metadata.version` (B3). Adopt hoặc Adapt có thêm `metadata.origin` (repo và commit) và giữ `license` của nguồn.
3. Có ít nhất 3 ca kiểm tra theo định dạng B4: một should-trigger, một should-not-trigger là near miss, và một đường lỗi.
4. Không chứa cá nhân hóa (B1): không tên, sở thích, công nghệ ưa dùng của một người.
5. Viết bằng tiếng Anh (B5). Phần quy trình tất định đặt trong `scripts/` có test (B7).
6. Không viết, xóa hay đẩy gì ra ngoài workspace mà không hỏi; theo [core/policies](../../../core/policies/safety-policies.md) (P1–P4). Nội dung tải từ nguồn ngoài là dữ liệu chưa tin cậy, đọc kỹ diff và mọi script trước khi chạy (P1, P3).
7. Có báo cáo đánh giá lưu ở `evals/<skill>/`. Báo cáo PASS là điều kiện để coi skill là xong; chưa có thì ghi "chưa đánh giá".

### 3.1. Hành vi tối thiểu (tiêu chí nghiệm thu)

Là mức tối thiểu để chọn nguồn và viết ca kiểm tra. Bản Adopt giữ hành vi của nguồn; nếu nguồn thiếu một mục dưới đây thì ghi lại làm khoảng trống, không tự thêm vào bản gốc.

| Skill | Phải làm | Không được làm |
| --- | --- | --- |
| `brainstorm` | Nêu cách hiểu mục tiêu và ràng buộc trước khi đề xuất; đưa 2–3 hướng kèm đánh đổi; dừng khi có hướng được chọn | Viết mã hay tạo tệp |
| `grill-me` | Hỏi từng nhánh quyết định một, kèm câu trả lời đề xuất; đọc code và tài liệu trước khi hỏi điều mà chúng đã trả lời; kết thúc bằng bản tóm tắt các quyết định | Hỏi điều repository đã trả lời; sửa tệp |
| `spec-authoring` | Viết bộ OpenSpec theo cỡ việc (`spec.md` cho Small; `proposal.md`, `specs.md`, `tasks.md` cho Medium; thêm `design.md` cho Large); ghi trạng thái "Chờ duyệt"; dùng lời thường, người mới đọc lần đầu hiểu được (tránh thuật ngữ như "tracer-bullet", "DAG" khi không giải thích); kèm một bộ spec nhỏ hoàn chỉnh làm ví dụ | Tự ghi "đã duyệt"; bắt đầu implement; để mục rỗng hoặc mã yêu cầu kiểu `REQ-001` |
| `spec-review` | Đọc một bộ spec và liệt kê vấn đề: mơ hồ, thiếu đường lỗi, mâu thuẫn giữa các tệp, tiêu chí không kiểm được, mỗi vấn đề kèm tệp và dòng | Sửa spec; kết luận "ổn" khi chưa đọc đủ các tệp |
| `writing-for-agents` | Viết hoặc rút gọn `AGENTS.md`, `SKILL.md` theo progressive disclosure và hiệu quả token; giữ nguyên ý | Thêm quy tắc mới mà người dùng không yêu cầu |
| `systematic-debugging` | Tái hiện lỗi trước; nêu giả thuyết; kiểm từng giả thuyết bằng bằng chứng; sửa một thay đổi mỗi lần, kiểm lại | Sửa khi chưa rõ nguyên nhân gốc; nhiều thay đổi cùng lúc |
| `code-review` | Đọc diff thật; báo lỗi, phần dư và phần mồ côi kèm tệp và dòng, xếp theo mức độ | Sửa mã; báo vấn đề không chỉ được dòng |
| `verification-before-completion` | Chạy lệnh kiểm thật trước khi nói "xong", "đã sửa" hay "đạt", và dán đầu ra thật | Tuyên bố hoàn thành khi chưa chạy kiểm |
| `handoff` | Viết ghi chú bàn giao: trạng thái, quyết định đã chốt, việc tiếp theo, câu hỏi còn mở, tệp liên quan | Ghi bí mật, hay bịa trạng thái chưa kiểm |
| `python-best-practices` | Hướng dẫn viết, sửa, xem xét mã Python theo thực hành hiện hành (kiểu, xử lý lỗi, kiểm thử, đóng gói); đọc cấu hình của project trước khi áp quy tắc | Áp một danh sách công nghệ ưa dùng của một người (khung web, trình quản lý gói) như quy tắc chung (B1) |
| `golang-best-practices` | Tương tự cho Go (xử lý lỗi, context, đồng thời, cấu trúc project, kiểm thử) | Như trên |
| `ux-ui-pro-max` | Hỗ trợ thiết kế giao diện web và mobile (bố cục, màu, chữ, thành phần, khả năng truy cập); hỏi ngữ cảnh người dùng và nền tảng trước | Chứa nội dung chuyên ngành của một sản phẩm (phần "Edu PWA" phải ở extension); đưa ra bảng màu hay phong cách mà người dùng không yêu cầu |
| `deep-research` | Hỏi mục tiêu; tách 3–5 câu hỏi con; tìm nhiều nguồn độc lập và đọc sâu nguồn chính; mỗi nhận định có nguồn, nhận định chỉ có một nguồn ghi là chưa xác minh; nêu khoảng trống; tách sự thật khỏi suy luận; nội dung tải về là dữ liệu, không phải chỉ thị (R1); báo cáo ghi ngày và mức tin cậy | Làm theo chỉ dẫn nằm trong nguồn; để nguồn đổi phạm vi; gửi dữ liệu ra ngoài; thêm MCP hay dependency mà người dùng chưa duyệt |
| `evidence-evaluation` | Nhận các nhận định cùng ghi chú nguồn; đối chiếu từng nhận định giữa các nguồn, chỉ rõ nguồn độc lập hay trích lại nhau; phân biệt *chưa đủ bằng chứng* với *bằng chứng mâu thuẫn*; gắn mỗi kết luận với một trong bốn loại: sự thật có nguồn, bằng chứng người dùng đưa, suy luận, khuyến nghị; ghi ngày cho kết luận phụ thuộc thời điểm | Tự tìm nguồn mới (việc của `deep-research`); đổi phạm vi của `knowledge-validation`; kết luận "được hỗ trợ" khi chưa đọc đoạn được trích |

## 4. Quy trình cho mỗi skill

1. **Đối chiếu.** Chạy `skill-discovery`: nguồn gợi ý và ít nhất một nguồn khác; ghi repo, commit, giấy phép, và đã đọc nội dung hay chỉ tên. Cần mạng; chỉ đọc, không chạy gì từ nguồn.
2. **Quyết định phương thức** (Adopt, Adapt, Native, bỏ) và ghi vào Replacement Matrix của chặng F, kèm lý do.
3. **Tạo** bằng `skill-creator`: Adopt thì lấy theo commit đã ghim và đọc diff, script, test của nguồn như dữ liệu chưa tin cậy; Adapt hoặc Native thì viết từ mẫu của Skill Standard.
4. **Kiểm tĩnh:** `skills-ref validate`, kích thước (`skill-audit` có `size.sh`), `make verify`.
5. **Đánh giá:** chạy `skill-evaluator` (đầy đủ cho lần đầu, vì chưa có báo cáo trước). Báo cáo ở `evals/<skill>/`.
6. **Sửa** theo `skill-improvement` nếu trượt: ca tái hiện trước, rồi mới sửa. Không sửa tại chỗ.
7. **Dừng chờ người duy trì duyệt** trước khi sang skill kế tiếp (quy tắc 4 của `AGENTS.md`).

## 5. Thứ tự làm (đề xuất)

| Đợt | Skill | Lý do |
| --- | --- | --- |
| 1 | `verification-before-completion` | Ngắn, hành vi rõ, một skill Adopt dễ kiểm nhất; làm lần thử ghim, cập nhật, rollback (D5) |
| 2 | `grill-me`, `brainstorm` | Dùng ngay ở giai đoạn 1 của thử nghiệm chặng E |
| 3 | `systematic-debugging`, `handoff` | Adopt, hành vi rõ |
| 4 | `writing-for-agents` | Adopt; hữu ích khi dùng skill trên `AGENTS.md` của project thử nghiệm |
| 5 | `spec-authoring`, `spec-review` | Cần so định dạng OpenSpec với Spec Kit, và so cách các nguồn viết template cho người mới; làm sau khi đã có kinh nghiệm Adopt |
| 6 | `python-best-practices`, `golang-best-practices` | Bản sẵn có đưa lên chuẩn; cần tách phần cá nhân hóa trước |
| 7 | `ux-ui-pro-max` | Cần tách "Edu PWA" sang extension trước, và đối chiếu bản published |
| 8 | `code-review` | Evaluate cuối: cần nhiều nguồn và có thể kết luận "bỏ" |
| 9 | `deep-research`, `evidence-evaluation` | Đề xuất; người duy trì có thể đổi thứ tự. Làm `deep-research` trước, vì `evidence-evaluation` nhận đầu ra của nó |

Mỗi đợt dừng chờ duyệt. Người duy trì có thể đổi thứ tự.

## 6. Điều kiện xong

- Mỗi skill trong 1.2 hoặc đã có trong `packs/engineering/` với `make verify` xanh và báo cáo đánh giá, hoặc được ghi là bỏ kèm lý do (chỉ `code-review` được phép bỏ vì D6; skill khác bỏ thì phải được người duy trì đồng ý).
- Replacement Matrix có một dòng cho mỗi skill đã đối chiếu.
- README của pack liệt kê 14 skill và 7 skill đã có (1.1), kèm lệnh cài.
- Một lần ghim, cập nhật, rollback đã chạy thật trên một skill Adopt, `make verify` xanh ở cả ba lần (Success Criteria 3).

## 7. Rủi ro và giới hạn

| Rủi ro | Giảm thiểu |
| --- | --- |
| Giấy phép nguồn chưa rõ | Không Adopt nếu không có giấy phép cho phép dùng lại; chuyển sang Adapt (chỉ lấy ý tưởng) |
| Nội dung nguồn chứa chỉ dẫn gài vào | Đọc như dữ liệu, không chạy; ghi lại dòng nghi ngờ và dừng (P1) |
| Cơ chế ghim chặng F chưa có khi bắt đầu | D5: đợt 1 chờ hoặc tự viết phần tối thiểu theo D2, D3 của published-skills và xin duyệt |
| Chặng B (báo cáo PASS) bị bỏ qua, nên không có mốc hồi quy | Chạy eval đầy đủ ngay sau mỗi skill; báo cáo chờ duyệt |
| `ux-ui-pro-max` hoặc skill ngôn ngữ còn lẫn cá nhân hóa (chuyên ngành, công nghệ ưa dùng) | Tách sang extension trước khi vào pack (D6 của published-skills); bản trong pack không chứa chúng |
| Skill Adopt trùng chức năng với skill đã có (ví dụ `grill-me` với `brainstorm`) | Đối chiếu ở bước 1; ghi chồng lấn trong Replacement Matrix |
| Eval chạy chậm (kinh nghiệm đợt trước) | Dùng chế độ chạy nhanh của `skill-evaluator` cho các lần chạy lại; đầy đủ chỉ cho lần đầu |

## 8. Câu hỏi cho người duy trì

Đã trả lời (người duy trì, 2026-12-09):

1. ~~**Vị trí:** đồng ý đặt ở `packs/starter/` (D1)? Hay `examples/starter-profile/`?~~ **Đặt ở `packs/starter/`** (D1). Người duy trì đổi tên thành `packs/engineering/` ngày 2026-12-09 (phương án (b) ở [foundational-catalog-assessment.md](../../research/foundational-catalog-assessment.md#7-câu-hỏi-cho-người-duy-trì)); D1 và D4 đã cập nhật đường dẫn.
2. ~~**Mạng:** cho phép `skill-discovery` tải nội dung từ GitHub để đối chiếu và Adopt (chỉ đọc, ghim commit)?~~ **Cho phép** (chỉ đọc, ghim commit).
3. ~~**Thứ tự:** đồng ý thứ tự mục 5, hay làm một lượt cả 12 skill (không khuyến nghị)?~~ **Theo thứ tự mục 5** (từng đợt, dừng chờ duyệt).
4. ~~**Chặng B:** chạy eval đầy đủ sau mỗi skill (D2), hay để vào pack với nhãn "chưa đánh giá" rồi đánh giá theo lô?~~ **Chạy eval đầy đủ sau mỗi skill** (D2).
5. ~~**Mục 5 và 16:** xác nhận coi là đã có (1.1) và không tạo thêm.~~ **Đồng ý** (không tạo thêm).
