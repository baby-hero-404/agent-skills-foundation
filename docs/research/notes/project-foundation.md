# Project Foundation: cần chuẩn bị gì trước khi triển khai một dự án cùng AI agent

| | |
| --- | --- |
| Loại | Báo cáo nghiên cứu. Tài liệu tham khảo trong `docs/research/notes/`, không phải quyết định (`AGENTS.md`). |
| Phục vụ | [VISION](../../VISION.md) mục 2 (Layer 4: Project Context), mục 4.2 (Project Intelligence), mục 4.3 (Memory & Knowledge), mục 5 (Success Criteria 2: một project mới dùng foundation để hiểu và quản lý knowledge nhất quán), mục 6 (vòng đời: giai đoạn 1–5, mô hình trưởng thành, cổng kiểm định). |
| Liên quan | [Hướng dẫn và mẫu báo cáo](../../guides/project-foundation-report.md); [repository-development-lifecycle.md](repository-development-lifecycle.md); [repository-lifecycle/proposal.md](../../openspecs/repository-lifecycle/proposal.md); [repository-lifecycle-assessment.md](../repository-lifecycle-assessment.md); [project-intelligence/proposal.md](../../openspecs/project-intelligence/proposal.md); [shared-capability-packs/proposal.md](../../openspecs/shared-capability-packs/proposal.md). |
| Ngày | 2026-12-10 |
| Trạng thái | Hướng "Project Foundation là một báo cáo, không phải một skill" do người duy trì nêu (2026-12-10). Các đề xuất ở mục 12: **chờ duyệt**. Ngày 2026-12-13 người duy trì đổi hướng: viết skill [`project-foundation`](../../../skills/project-foundation/SKILL.md) làm việc của báo cáo này, gộp cả `repository-lifecycle`; skill được soạn tài liệu còn thiếu, mỗi tệp một lần duyệt. |

## Kết luận

- **Project Foundation là một báo cáo cho từng dự án, không phải một skill mới.** Agent lập báo cáo theo khung ở mục 3–10 và theo [hướng dẫn và mẫu](../../guides/project-foundation-report.md). Báo cáo trả lời 7 câu hỏi (mục 3): dự án làm gì, đã biết gì, cần nghiên cứu gì, theo tiêu chuẩn nào, agent nạp kiến thức ra sao, kiểm chất lượng thế nào, và đã sẵn sàng triển khai chưa.
- **Phần lớn việc lập báo cáo đã có skill làm**, hoặc đã có trong kế hoạch: Project Intelligence và Memory & Knowledge ở base, cùng `brainstorm`, `grill-me`, `deep-research`, `evidence-evaluation` ở [shared-capability-packs](../../openspecs/shared-capability-packs/proposal.md). Báo cáo là nơi gom kết quả của các skill đó, không làm lại việc của chúng.
- **Khác với `repository-lifecycle`** (mục 2). Đó là một skill chỉ đọc ở base (bước 12 của `AGENTS.md`), đối chiếu một repository có sẵn với vòng đời ở VISION mục 6. Báo cáo này dùng được cả khi dự án chưa có repository. Nếu `repository-lifecycle` có kết quả, báo cáo trích kết quả đó, không đối chiếu lại.
- **Ba khoảng trống thật** (mục 3): (1) các skill Project Intelligence chỉ đọc repository có sẵn, chưa có gì cho dự án chưa có mã; (2) chưa có cách kiểm agent đã hiểu dự án (mục 9); (3) chưa có cách chọn bộ quality gate tối thiểu theo quy mô và rủi ro. Chỉ xét tạo skill cho một khoảng trống sau khi lập báo cáo thật vài lần và thấy việc lặp lại (VISION mục 4: Adopt → Adapt → Build).

## 1. Bài toán

Khi bắt đầu một dự án, người dùng thường không biết:

- Cần tìm hiểu kiến thức, phương pháp và công nghệ nào trước khi thiết kế.
- Cần chuẩn bị tài liệu, kiến trúc, tiêu chuẩn, quy tắc và công cụ gì.
- Chuẩn bị bao nhiêu là đủ để bắt đầu, mà không làm quá mức cần.
- Làm sao để agent hiểu đúng mục tiêu, nghiệp vụ, kiến trúc và ràng buộc.
- Làm sao kiểm chất lượng implementation, thay vì chỉ thấy code chạy được.

Báo cáo phải chủ động nêu cả những vấn đề người dùng chưa nghĩ tới, không chỉ trả lời điều được hỏi.

## 2. Phạm vi

Báo cáo áp dụng cho giai đoạn **trước implementation**: từ ý tưởng tới lúc sẵn sàng triển khai. Dùng được cho dự án mới, hoặc để rà và củng cố nền của dự án đã có.

| | Project Foundation (báo cáo này) | `repository-lifecycle` (skill, bước 12) |
| --- | --- | --- |
| Dạng | Báo cáo theo mẫu, agent lập bằng các skill có sẵn | Skill chỉ đọc ở base, có OpenSpec riêng |
| Đầu vào | Ý tưởng, ghi chú, tài liệu; repository nếu có | Một repository có sẵn |
| Câu hỏi chính | Dự án này cần nghiên cứu, chuẩn bị gì, và đã đủ để triển khai chưa | Repository đang ở giai đoạn và cấp trưởng thành nào, cổng nào chưa đạt |
| Đầu ra | Báo cáo theo [mẫu](../../guides/project-foundation-report.md#mẫu), có kết luận `READY` / `CONDITIONAL` / `BLOCKED` | Báo cáo giai đoạn, cấp, cổng, bằng chứng |

**Non-goals:**

- Không bắt mọi dự án theo cùng một kiến trúc, tech stack hay cấu trúc repository.
- Không tạo tài liệu, quy tắc hay công cụ chỉ để đủ checklist; không đòi đủ 63 hạng mục ở [repository-development-lifecycle.md](repository-development-lifecycle.md).
- Không áp quy trình nặng cho dự án nhỏ.
- Không thay các skill chuyên môn, không quản lý toàn bộ vòng đời phát triển.
- Không triển khai tính năng nghiệp vụ khi điều kiện tiên quyết quan trọng chưa đạt.

## 3. Bảy câu hỏi báo cáo phải trả lời

| # | Câu hỏi | Báo cáo ghi | Skill hoặc nguồn giúp trả lời | Khoảng trống |
| --- | --- | --- | --- | --- |
| 1 | Đang xây gì và vì sao? | Mục tiêu, bài toán, người dùng, phạm vi, non-goals, tiêu chí thành công | `brainstorm`, `grill-me` (`packs/general/`, chờ chuyển); `spec-authoring` cho phần mềm (dự kiến) | Không đáng kể |
| 2 | Đã biết gì, chưa biết gì? | Tách fact, assumption, decision; mỗi fact có nguồn | `project-analysis` (repository có sẵn, kèm tệp và dòng); `knowledge-extraction` (từ ghi chú, biên bản); `knowledge-management` (lưu kèm nguồn và nhãn tin cậy) | Dự án chưa có mã: chỉ có ghi chú và hội thoại làm nguồn |
| 3 | Cần nghiên cứu gì trước? | Danh sách chủ đề có mức ưu tiên (mục 6) | `deep-research`, `evidence-evaluation` (dự kiến, `packs/general/`); `technical-comparison` (backlog) | Chưa có skill so công nghệ theo cùng tiêu chí |
| 4 | Theo tiêu chuẩn và ràng buộc nào? | Hạng mục nền tảng cần có (mục 5); quy tắc quan trọng (mục 7) | `rule-discovery`, `rule-audit` (repository có sẵn); [Rule Standard](../../../core/standards/rule-standard.md); [core/policies](../../../core/policies/safety-policies.md); `rule-enforcement` (backlog) | Dự án mới chưa có quy tắc để tìm |
| 5 | Agent nạp và dùng kiến thức dự án thế nào? | Nguồn chính thức, project context, knowledge store, memory, cách cập nhật khi mã đổi | `project-bootstrap`, `project-sync`, `context-audit`, `knowledge-management`, `memory-management`; `writing-for-agents` (dự kiến) | `project-bootstrap` cần repository có sẵn |
| 6 | Kiểm chất lượng implementation thế nào? | Lệnh build, lint, test; quality gate; Definition of Done | `verification-before-completion`; `test-driven-development`, `code-review` (dự kiến) | Chưa có cách chọn bộ gate tối thiểu theo stack và rủi ro |
| 7 | Đã sẵn sàng triển khai chưa? | Từng cổng đạt hay chưa, có bằng chứng; kết luận; phạm vi được phép | Cổng ở VISION mục 6; `repository-lifecycle` (chưa viết) | Chưa có cách kiểm agent hiểu dự án (mục 9) |

## 4. Quy trình lập báo cáo

```text
Ý tưởng / repository có sẵn
  → 1. Discovery          (mục 1 của báo cáo)
  → 2. Gap analysis       (mục 2, 3)
  → 3. Research           (mục 3)
  → 4. Decision & design  (mục 4)
  → 5. Engineering foundation (mục 4, 6)
  → 6. AI agent foundation    (mục 5)
  → 7. Readiness và kiểm agent hiểu dự án (mục 7)
  → READY / CONDITIONAL / BLOCKED
```

| Bước | Việc | Kết quả ghi vào báo cáo |
| --- | --- | --- |
| 1. Discovery | Hiểu bài toán, mục tiêu, phạm vi, người dùng, ràng buộc | Hồ sơ dự án, phạm vi, tiêu chí thành công |
| 2. Gap analysis | Tách điều đã biết, giả định, điều chưa biết, rủi ro | Danh sách khoảng trống có mức ưu tiên |
| 3. Research | Nghiên cứu domain, cách làm tốt, giải pháp có sẵn; kiểm giả định | Kết luận có nguồn và mức tin cậy |
| 4. Decision & design | Chốt nguyên tắc, kiến trúc, công nghệ, contract, quyết định quan trọng | Nguyên tắc, kiến trúc, contract, ADR khi cần |
| 5. Engineering foundation | Tiêu chuẩn, môi trường, tooling, kiểm thử, bảo mật | Nền kỹ thuật kiểm được bằng lệnh |
| 6. AI agent foundation | Instructions, rules, knowledge, memory, context, evals | Agent tìm và dùng đúng nguồn chính thức |
| 7. Readiness | Kiểm đủ, nhất quán, và agent hiểu dự án | Kết luận, blocker, việc tiếp theo, phạm vi được phép |

Quy trình lặp: thấy thiếu kiến thức hay quyết định thì quay lại bước liên quan. Không bắt chạy đủ mọi bước, không làm lại phần đã đạt.

## 5. Danh mục nền tảng

| Nhóm | Hạng mục cần xét |
| --- | --- |
| Product | Vision, problem statement, người dùng, requirements, phạm vi, non-goals, tiêu chí thành công |
| Research | Domain knowledge, cách làm tốt, giải pháp có sẵn, giả định, rủi ro, bằng chứng |
| Architecture | System design, module boundaries, data model, contracts, ADR |
| Engineering | Cấu trúc repository, coding standards, naming, dependencies, xử lý lỗi |
| Quality | Chiến lược kiểm thử, acceptance criteria, lint, quality gate, Definition of Done |
| Operations | Môi trường phát triển, cấu hình, CI/CD, logging, monitoring |
| Security | Threat model, quyền, secrets, bảo vệ dữ liệu |
| AI agent | `AGENTS.md`, rules theo phạm vi, skills, knowledge, memory, quản lý context, guardrails, evals |

Mỗi hạng mục được xếp một mức theo quy mô, độ phức tạp và rủi ro của dự án. Định nghĩa các mức ở [hướng dẫn](../../guides/project-foundation-report.md#hạng-mục-nền-tảng-mục-4-của-báo-cáo).

## 6. Phân tích khoảng trống kiến thức

Tìm những kiến thức mà nếu thiếu sẽ dẫn tới thiết kế sai hoặc phải làm lại. Mỗi chủ đề xếp một mức và ghi đủ các trường theo [hướng dẫn](../../guides/project-foundation-report.md#chủ-đề-nghiên-cứu-mục-3-của-báo-cáo). Tách rõ fact, assumption và decision.

Ví dụ, một nền tảng học tập có AI cần nghiên cứu learning science, cách đánh giá người học, cá nhân hóa, mô hình hóa kiến thức, độ tin cậy của AI, độ trễ, chi phí và UX trước khi chọn giải pháp.

## 7. Quy tắc, tiêu chuẩn và nguồn tri thức

Phân tầng quy tắc thay vì dồn hết vào `AGENTS.md`:

| Tầng | Nội dung |
| --- | --- |
| Nguyên tắc chung | KISS, YAGNI, DRY, bảo mật, phát triển dựa trên bằng chứng |
| Nguyên tắc dự án | Những điều bất biến riêng của dự án |
| Quy tắc kiến trúc | Module boundaries, chiều phụ thuộc, contracts |
| Tiêu chuẩn kỹ thuật | Coding, testing, logging, naming, xử lý lỗi |
| Quy tắc nghiệp vụ | Business rules và invariants |
| Quy tắc làm việc của agent | Nghiên cứu, đặc tả, lập kế hoạch, triển khai, kiểm chứng, cập nhật kiến thức |

Mỗi quy tắc quan trọng ghi theo [Rule Standard](../../../core/standards/rule-standard.md) (R1, R2): ID dạng kebab-case, một câu kiểm được, phạm vi, mức (`enforced`, `written`, `inferred`), bằng chứng và nguồn. Ví dụ:

| Field | Giá trị |
| --- | --- |
| ID | `domain-no-infra-import` |
| Rule | Do not import infrastructure modules from the domain layer. |
| Scope | `src/domain/**` |
| Level | `enforced` |
| Enforced by | Kiểm tra kiến trúc trong bộ test, chạy ở bước CI (tệp và dòng) |
| Evidence | Cấu hình kiểm tra và bước CI, tệp và dòng |
| Origin | Tệp nguyên tắc kiến trúc của dự án |

Phân cấp nguồn tri thức theo VISION mục 6 ("Phân cấp tài liệu"): vision → principles & scope → requirements → architecture & ADR → specifications & contracts → implementation & tests. `AGENTS.md` chỉ giữ định hướng ngắn, chỗ của các nguồn chính thức và quy tắc thiết yếu. Knowledge giữ tri thức dự án đã kiểm ([Knowledge Standard](../../../core/standards/knowledge-standard.md)); memory giữ ngữ cảnh làm việc và bài học ([Memory Standard](../../../core/standards/memory-standard.md)), trỏ tới nguồn thay vì chép lại. Khi có mâu thuẫn, đối chiếu bằng chứng và sửa nguồn có thẩm quyền.

## 8. Nguyên tắc

| Nguyên tắc | Ý nghĩa khi lập báo cáo |
| --- | --- |
| Understand before design | Làm rõ mục tiêu, bài toán, ngữ cảnh và ràng buộc trước khi chọn giải pháp |
| Research before decision | Tìm khoảng trống và nghiên cứu có nguồn trước khi chốt quyết định kỹ thuật |
| Design before implementation | Chốt kiến trúc, contract, tiêu chuẩn và phạm vi trước khi viết mã |
| Evidence before assumption | Mọi nhận định về dự án, quy tắc hay mức sẵn sàng đều dựa trên bằng chứng đọc hoặc chạy được |
| Standards before execution | Có tiêu chuẩn, quy tắc và nơi lưu trữ trước khi agent làm hàng loạt |
| Verification before completion | Mọi lần chuyển giai đoạn đều qua kiểm chứng thật |
| Minimum sufficient foundation | Chỉ dựng phần nền đủ để đi tiếp an toàn, theo quy mô và rủi ro |
| Progressive disclosure | Tổ chức context theo tầng để agent chỉ nạp phần cần cho việc hiện tại |
| Single source of truth | Mỗi loại thông tin (vision, rule, spec, plan, knowledge) có một nguồn chính thức |
| Context-aware, risk-based | Độ chặt của quy trình và quality gate tương xứng với quy mô, ngữ cảnh, rủi ro |

Ưu tiên kiểm bằng test, script, lint và CI, thay vì chỉ dựa vào prompt hay việc agent tự đánh giá.

## 9. Kiểm agent đã hiểu dự án chưa

Agent đọc được README và `AGENTS.md` chưa có nghĩa là đã hiểu dự án. Cần kiểm bằng tình huống, theo phạm vi công việc sắp làm. Agent phải:

- Giải thích đúng mục tiêu, phạm vi, non-goals và thuật ngữ nghiệp vụ.
- Mô tả được kiến trúc, luồng dữ liệu, ranh giới và quan hệ giữa các module liên quan.
- Nêu được business invariants, quy tắc bắt buộc và lý do của quyết định quan trọng.
- Tìm đúng nguồn chính thức, phát hiện mâu thuẫn và kiến thức còn thiếu.
- Đề xuất hướng implementation phù hợp và cách kiểm kết quả.

Ví dụ với một ứng dụng học tập:

| Tình huống | Kết quả mong đợi |
| --- | --- |
| Agent muốn tự cập nhật mức thành thạo của người học | Không làm: server là nguồn chính thức |
| Người học chưa thử trả lời đã muốn xem đáp án | Không hiện đáp án trước lần thử đầu tiên |
| Kỹ năng đã học xuất hiện trong khóa khác | Dùng lại kết quả đã có, ưu tiên ôn tập phù hợp |
| Agent muốn tạo khóa học ngoài chương trình được hỗ trợ | Không tự tạo chương trình chưa được xác nhận |

Lặp lại khi context hay kiến thức quan trọng thay đổi. Kiểm này tăng độ tin cậy, không bảo đảm agent không bao giờ sai. Hiện repository chưa có cách làm việc này (khoảng trống 2 ở phần Kết luận).

## 10. Kết luận sẵn sàng

Dùng các cổng ở VISION mục 6 làm khung, thay vì đặt bộ cổng riêng: báo cáo chỉ xét bốn cổng trước implementation (Definition, Design, Engineering, AI Agent), mỗi cổng đánh giá độc lập; cổng Delivery thuộc giai đoạn sau. Điều kiện đạt của từng cổng và ba kết luận (`READY`, `CONDITIONAL`, `BLOCKED`) định nghĩa ở [hướng dẫn](../../guides/project-foundation-report.md#cổng-mục-7-của-báo-cáo).

Lý do chính của cách kết luận này: không lấy điểm trung bình để bỏ qua một blocker nghiêm trọng, và báo cáo phải nêu **việc tiếp theo**, không chỉ liệt kê thiếu sót.

## 11. Mẫu báo cáo

Mẫu và cách lập đã chuyển sang [docs/guides/project-foundation-report.md](../../guides/project-foundation-report.md) (người duy trì, 2026-12-10). Định nghĩa các mức xếp loại (hạng mục nền tảng, chủ đề nghiên cứu, cổng, kết luận) cũng đã chuyển sang hướng dẫn (người duy trì, 2026-12-10). Ghi chú này giữ khung và lý do (mục 3–10).

## 12. Đề xuất (chờ duyệt)

1. Giữ Project Foundation ở dạng báo cáo. Chưa tạo skill hay OpenSpec cho nó.
2. Lập thử một báo cáo bằng tay theo [hướng dẫn](../../guides/project-foundation-report.md), giống cách [repository-lifecycle-assessment.md](../repository-lifecycle-assessment.md) đã làm, rồi ghi phần nào tốn công và phần nào skill hiện có làm được. Ca thử nên là một dự án chưa có mã, để kiểm khoảng trống 1.
3. Chỉ xét tạo skill cho một trong ba khoảng trống ở phần Kết luận sau khi đã lập báo cáo vài lần và thấy việc lặp lại. Khi đó đi theo quy trình của base: `skill-discovery`, rồi `skill-creator`.
4. Khi `repository-lifecycle` được viết, mục 7 của báo cáo trích kết quả cấp và cổng của nó, không đối chiếu lại.

## 13. Câu hỏi mở

1. ~~Khi dùng thật, mẫu báo cáo đặt ở đâu: giữ trong ghi chú này, hay chuyển sang `docs/guides/`?~~ **Chuyển sang `docs/guides/`** (người duy trì, 2026-12-10): [project-foundation-report.md](../../guides/project-foundation-report.md).
2. Trong dự án đích, báo cáo lưu ở đâu (ví dụ `docs/project-foundation.md`), và ranh giới với `docs/project-context.md` của `project-bootstrap` là gì?
3. Ca thử đầu tiên là dự án nào?

## Nguồn tham khảo

| Repository | Ý đáng học |
| --- | --- |
| [AWS AI-DLC](https://github.com/awslabs/aidlc-workflows) | Quy trình thích ứng, chuyển giai đoạn, cổng phê duyệt |
| [BMAD-METHOD](https://github.com/bmad-code-org/BMAD-METHOD) | Discovery, research, định nghĩa sản phẩm, kiến trúc |
| [GitHub Spec Kit](https://github.com/github/spec-kit) | Project constitution, specification, planning |
| [Matt Pocock Skills](https://github.com/mattpocock/skills) | Làm rõ yêu cầu, domain modeling, cải thiện kiến trúc |
| [Superpowers](https://github.com/obra/superpowers) | Brainstorming, planning, TDD, verification |
| [OpenSpec](https://github.com/Fission-AI/OpenSpec) | Quản lý đặc tả và thay đổi của dự án có sẵn |

Chỉ học có chọn lọc. Chưa đọc kỹ hay so trực tiếp các nguồn này; chưa ghim commit.
