# Proposal: Shared capability packs (`packs/general/`, `packs/engineering/`)

| | |
| --- | --- |
| Phục vụ | [ROADMAP](../../ROADMAP.md) chặng F (published skills và packs). [VISION](../../VISION.md) mục 2 (Layer 2: Shared Capabilities: software engineering, research, planning, debugging, documentation, UI/UX), mục 3 (`packs/`), mục 4 (Adopt → Adapt → Build; "Một nguồn cho mỗi loại tài liệu"), mục 5 (Core Objective "Ưu tiên tái sử dụng các published skills"; Success Criteria 3), mục 6 (vòng đời, dùng để xếp nhóm). |
| Đầu vào | [prompt-base-audit.md](../../research/prompt-base-audit.md); [foundational-catalog-assessment.md](../../research/foundational-catalog-assessment.md); [replacement-matrix.md](../../research/replacement-matrix.md); đề xuất hai nhóm người dùng của người duy trì (2026-12-09). |
| Liên quan | [published-skills](../published-skills/proposal.md) (D2 ghim commit, D3 cập nhật, D4 vị trí ca kiểm tra trong pack, D5 pack chỉ tạo khi có skill thật, D6 tách cá nhân hóa); [extensions](../extensions/proposal.md) và [design §4](../extensions/design.md) (profile chỉ là danh sách). |
| Bộ tài liệu | `proposal.md` (tệp này: vì sao, phạm vi, quyết định); [specs.md](specs.md) (hành vi mong đợi của từng skill và từng pack); [design.md](design.md) (bố cục, ranh giới giữa skill, cách tạo, cách đánh giá); [tasks.md](tasks.md) (việc cần làm và tiến độ). |
| Quy mô | Large. |
| Trạng thái | Bản đầu (`docs/openspecs/starter-profile/spec.md`) **đã duyệt** (người duy trì, 2026-12-09: 5 câu hỏi mục "Câu hỏi", mục 20, 21 và dòng 6). **Bản sửa lần 2 (2026-12-09) và bản tách 4 tệp (2026-12-10): đã duyệt** (người duy trì, 2026-12-10, gồm các đề xuất ở câu hỏi 9, 10 và 12). Bản sửa ghi lại các quyết định người duy trì nêu ngày 2026-12-09: ưu tiên hai nhóm người dùng; nhóm 1 ở `packs/general/` (D1); quy trình viết toàn bộ, rồi đánh giá toàn bộ, rồi cải tiến (D2); duyệt bộ tài liệu này nghĩa là bắt đầu giai đoạn A cho toàn bộ danh sách. Sửa theo review (2026-12-10): `ux-ui-pro-max` theo D3, cách ghim ở A0, kịch bản ca xuyên suốt, `licenses/`, ca ngoài phần mềm, tên báo cáo. Sửa theo review lần 2 (2026-12-10): metadata của bản Adopt (D4), ca nghiệm thu chuyển pack (D10), nghiệm thu theo danh sách tên, phiên bản được đánh giá, kịch bản ca xuyên suốt, ca tích hợp D7, ranh giới với `skill-creator`. Sửa theo review lần 3 (2026-12-10): tiêu chí giữ bản sửa cục bộ và điểm bắt đầu của ca chuyển pack, một nguồn duy nhất cho nguồn gốc bản Adopt, xử lý `INCOMPLETE`, kiểm lại sau thay đổi cuối ở C, ca cài cùng Base. Phase A đã tạo 14 skill mới (2026-12-10), chưa đánh giá. |
| Lịch sử tên | Trước 2026-12-10 là `docs/openspecs/starter-profile/spec.md` (một tệp). Người duy trì yêu cầu đổi tên và tách thành 4 tệp (2026-12-10). Báo cáo và nhật ký cũ giữ đường dẫn cũ. |

## Problem

Base đã có đủ meta-skill (Skill Engineering, Project Intelligence, Memory & Knowledge), nhưng Layer 2 của VISION mới có ba skill trong `packs/engineering/`. Người dùng không viết code (nghiên cứu, lập kế hoạch, viết tài liệu, bàn giao) gần như chưa có gì để dùng ngay. Lập trình viên còn thiếu các việc chung như debug, TDD, review, viết spec. Danh sách cũ (`starter-profile`) đặt mọi thứ trong một pack "engineering" và làm từng skill một, dừng chờ duyệt sau mỗi skill, nên chậm và không so được các skill với nhau.

## Goal

Một người ở bất kỳ lĩnh vực nào cài `packs/general/` là có ngay các skill để nghiên cứu, chọn hướng, lập kế hoạch, viết tài liệu và bàn giao. Một lập trình viên cài thêm `packs/engineering/` là có các skill viết, sửa, kiểm và review code. Mọi skill qua cùng một tiêu chuẩn, có báo cáo đánh giá, và được cải tiến dựa trên kết quả đó.

## Nhóm người dùng

Thứ tự ưu tiên (người duy trì, 2026-12-09):

1. **Nhóm 1: người dùng ở mọi lĩnh vực.** Skill dùng được cả khi không có repository hay không viết code. Đặt ở `packs/general/`.
2. **Nhóm 2: lập trình viên và kỹ sư.** Skill phục vụ viết, sửa, kiểm và review code. Ưu tiên việc xuất hiện ở mọi ngôn ngữ và codebase trước, rồi mới đến từng ngôn ngữ hay giao diện. Đặt ở `packs/engineering/`.

## Phạm vi

### Đã có: không tạo

Quyết định (người duy trì, 2026-12-09): **mục nào repository đã có thì không tạo.**

| # | Mục | Đã có bằng |
| --- | --- | --- |
| 1 | `find-skills` | `skill-discovery` |
| 2 | `build-skill` | `skill-creator` |
| 8 | `init-context` | `project-bootstrap` (cùng `project-sync`, `context-audit`) |
| 9 | `rule-discovery` | `rule-discovery` |
| 10 | `project-memory` | `memory-management` (cùng `memory-consolidation`, `knowledge-*`) |
| 5 | `domain-modeling` | Phần lớn đã được `knowledge-management` làm (mục `term` giữ thuật ngữ và từ cần tránh). Coi là đã có |
| 16 | `retro` | Phần lớn đã được `session-reflection` làm (rút bài học từ một phiên). Coi là đã có |

Hai mục cuối (5, 16) trùng một phần. Nếu sau này thấy thiếu một hành vi cụ thể, đó là việc của `skill-improvement` trên skill hiện có.

Profile khởi đầu còn trỏ tới các skill Base sau, không tạo bản mới trong pack:

| Nhóm | Skill Base | Dùng cho |
| --- | --- | --- |
| 1 | `knowledge-extraction`, `knowledge-management` | Rút kiến thức có nguồn từ biên bản, tài liệu nghiệp vụ và tổ chức để tra lại |
| 1 | `session-reflection`, `memory-management` | Rút bài học từ một phiên và lưu cho phiên sau. `handoff` là điểm bắt đầu đơn giản hơn để tiếp tục ngay phiên kế tiếp |
| 2 | `project-bootstrap`, `project-analysis`, `architecture-review` | Tạo context ban đầu, hiểu module, tìm phạm vi ảnh hưởng của thay đổi. Thay cho `codebase-onboarding`, không tạo trùng |

### Danh sách skill

Danh sách gồm ba skill đã có và mười bốn skill mới. Phương thức trong hai bảng dưới đây theo [đối chiếu Phase A](../../research/replacement-matrix.md#pack-general); phần ma trận đó và bộ tài liệu này đã được người duy trì duyệt (2026-12-10). Số `#` giữ theo danh sách gốc. Hành vi của từng skill ở [specs.md](specs.md).

**`packs/general/` (nhóm 1)**

| # | Skill | Nguồn gợi ý | Phương thức | Nhóm vòng đời (VISION mục 6) | Hiện trạng |
| --- | --- | --- | --- | --- | --- |
| 15 | `handoff` | Matt Pocock @ `1fffdf0` | Adapt cho bàn giao giữa người và agent | 7. Continuous Improvement | Đã tạo (0.1.0, Phase A) |
| 20 | `deep-research` | `affaan-m/ecc` `deep-research` @ `4adeee6` (MIT), [đối chiếu](../../research/replacement-matrix.md#đối-chiếu-bổ-sung-với-hai-nguồn-mới-2026-12-09) | Adapt: bỏ MCP `firecrawl`/`exa` và subagent song song, dùng công cụ web có sẵn của agent | 1. Discovery & Definition | Đã tạo (0.1.0, Phase A) |
| 21 | `evidence-evaluation` | `research-source-note` ([examples/research-profile](../../../examples/research-profile/skills/research-source-note/SKILL.md)); lấy ý từ `research-ops` của `affaan-m/ecc` @ `4adeee6` | Adapt, không Adopt skill nào của nguồn ngoài | 1. Discovery & Definition | Đã tạo (0.1.0, Phase A) |
| 3 | `brainstorm` | `obra/superpowers` `brainstorming` @ `22f0b46` và bản `prompt_base` | Adapt | 1. Discovery & Definition | Đã chuyển sang `packs/general/` (A0) |
| 4 | `grill-me` | `prompt_base` @ `b68124b` | Adapt | 1. Discovery & Definition | Đã chuyển sang `packs/general/` (A0) |
| 23 | `work-planning` | Superpowers, ECC, Matt Pocock và Anthropic (xem ma trận) | Build | 5. Planning | Đã tạo (0.1.0, Phase A) |
| 24 | `writing-for-readers` | ECC `article-writing` @ `4adeee6`, tham khảo `doc-coauthoring` | Adapt (D9) | Mọi giai đoạn | Đã tạo (0.1.0, Phase A) |
| 11 | `writing-for-agents` | Matt Pocock @ `1fffdf0` | Adapt cho biên tập tài liệu agent | 4. AI Agent Foundation | Đã tạo (0.1.0, Phase A) |

**`packs/engineering/` (nhóm 2)**

| # | Skill | Nguồn gợi ý | Phương thức | Nhóm vòng đời (VISION mục 6) | Hiện trạng |
| --- | --- | --- | --- | --- | --- |
| 14 | `verification-before-completion` | `obra/superpowers` @ `22f0b46` | Adopt | 6. Implementation & Delivery | Đã có, đã ghim |
| 12 | `systematic-debugging` | `obra/superpowers` @ `22f0b46` (matrix #6) | Adapt (chuyển từ Adopt, 2026-12-10, D7) | 6. Implementation & Delivery | Đã tạo (0.1.0, Phase A) |
| 22 | `test-driven-development` | `obra/superpowers` @ `22f0b46` (matrix #1) | Adapt (chuyển từ Adopt, 2026-12-10, D7) | 6. Implementation & Delivery | Đã tạo (0.1.0, Phase A) |
| 6 | `spec-authoring` | Bản sẵn có `openspec-authoring` (`prompt_base` @ `b68124b`); tham khảo `Fission-AI/OpenSpec` | Adapt: đưa lên chuẩn, tách cá nhân hóa, viết lại cho người mới | 2. Architecture & Design; 5. Planning | Đã tạo (0.1.0, Phase A) |
| 7 | `spec-review` | Khái niệm của Spec Kit | Adapt (chỉ lấy ý tưởng) | 2. Architecture & Design | Đã tạo (0.1.0, Phase A) |
| 13 | `code-review` | Reviewer của Superpowers, so với Matt Pocock trên cùng diff | Evaluate → Adapt (D6) | 6. Implementation & Delivery | Đã tạo (0.1.0, Phase A) |
| 17 | `python-best-practices` | Bản sẵn có (audit: "Giữ") | Adapt: đưa lên chuẩn, tách cá nhân hóa | 6. Implementation & Delivery | Đã tạo (0.1.0, Phase A) |
| 18 | `golang-best-practices` | Bản sẵn có (audit: "Giữ") | Adapt: đưa lên chuẩn, tách cá nhân hóa | 6. Implementation & Delivery | Đã tạo (0.1.0, Phase A) |
| 19 | `ux-ui-pro-max` | `nextlevelbuilder/ui-ux-pro-max-skill` @ `9ea32ac` | Adapt từ bản published, bỏ phần chuyên ngành (D3) | 6. Implementation & Delivery | Đã tạo (0.1.0, Phase A) |

Theo ma trận Phase A đã duyệt, sáu skill mới của `general` gồm năm Adapt và một Build. Hai skill Adopt mới của `engineering` dùng lại nguồn `obra/superpowers` @ `22f0b46` và giấy phép đã có của `verification-before-completion`. Xem [bố cục và vị trí ca kiểm tra](design.md#1-bố-cục-thư-mục).

### Non-goals

Giữ trong catalog, chỉ mở khi thử nghiệm thực tế phát sinh nhu cầu (D5 của published-skills). Mỗi mục cần một OpenSpec mới hoặc một lần sửa bộ tài liệu này.

| Theo nhu cầu | Skill | Ghi chú |
| --- | --- | --- |
| Foundation | `rule-enforcement` | Đã quyết giữ cho Rule framework (audit). Chọn một quy tắc hay bị vi phạm làm ca đầu tiên |
| Cộng tác code | `receiving-code-review`, `git-worktree` | `receiving-code-review`: Adopt (matrix #4). `git-worktree`: Adapt để bỏ tự commit `.gitignore` và tự cài dependency |
| Kiến trúc | `technical-comparison`, phần còn thiếu của `dependency-analysis` (package, phiên bản, giấy phép) | `architecture-review` đã phủ phụ thuộc nội bộ |
| Web và design | `webapp-testing`, `webapp-audit`, `mobile-design` | Mở khi có sản phẩm và ca thử cụ thể |
| Đầu ra nghiên cứu | `pdf-report-writing`, `jupyter-notebooks` | Khi đó mới tạo `packs/research/` nếu cần (D1) |
| Stack của team | `api-patterns`, `architecture`, `database-design`, `deployment-procedures`, `nodejs-best-practices`, `react-nextjs-best-practices`, `flutter-best-practices`, `testing-patterns`, `test-hygiene`, `lint-and-validate`, `cleanup`, `vulnerability-scanner`, `app-builder`, `enhance`, `coding-standards` | Chọn từng skill từ vướng mắc ghi lại trong thử nghiệm |
| Base, OpenSpec riêng | `repository-lifecycle` | Bước 12 của `AGENTS.md`; còn câu hỏi mở ở [proposal](../repository-lifecycle/proposal.md) |
| Đã quyết bỏ | `writing-plans`, `subagent-development` | Matrix #7 và #2 |

## Success

- **Giai đoạn A (viết):** danh sách skill giữ lại được chốt trong [tasks.md](tasks.md) (tên, pack, phương thức, phiên bản hoặc commit ghim). Mỗi tên trong danh sách có mặt đúng một lần trong pack của mình, với ít nhất 3 ca kiểm tra. Mỗi tên trong 17 tên ban đầu không còn trong danh sách đều có lý do bỏ (chỉ `code-review` được tự bỏ vì D6; skill khác bỏ phải được người duy trì đồng ý). `make verify` xanh. Replacement Matrix có một dòng cho mỗi skill đã đối chiếu. README của hai pack và README profile đầy đủ.
- **Giai đoạn B (đánh giá):** mỗi tên trong danh sách chốt có báo cáo ở `evals/<skill>/` cho phiên bản chốt ở cuối giai đoạn A, với verdict PASS, FAIL hoặc INCOMPLETE; ca xuyên suốt nhóm 1 và ca tích hợp D7 đã chạy. INCOMPLETE không tính là đã kiểm chứng: hoặc chạy lại đủ điều kiện, hoặc README ghi "chưa kiểm chứng" kèm điều kiện còn thiếu.
- **Giai đoạn C (cải tiến):** mỗi skill FAIL có ca tái hiện, bản sửa và báo cáo chạy lại, hoặc được người duy trì quyết giữ nguyên hay bỏ. Sau thay đổi cuối cùng, mỗi skill bị đổi có báo cáo cho đúng phiên bản cuối, ca tích hợp D7 chạy lại nếu `systematic-debugging` hay `test-driven-development` bị đổi, và README trỏ tới báo cáo của phiên bản cuối. `make verify` xanh.
- Success Criteria 3 của VISION mục 5 đã đạt (D5).

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | **Hai pack** (người duy trì, 2026-12-09). Nhóm 1 ở `packs/general/`, gồm cả `deep-research`, `evidence-evaluation` và `writing-for-agents`; nhóm 2 ở `packs/engineering/`. Profile "khởi đầu" là một README liệt kê hai pack và các skill Base (bố cục ở [design.md §1–2](design.md#1-bố-cục-thư-mục)). Không tạo `packs/research/` lúc này; chỉ tạo khi có skill nghiên cứu chuyên dụng. `packs/general/` phục vụ VISION mục 2 (Layer 2: research, planning, documentation) và mục 3 (`packs/`: "Các nhóm năng lực tùy chọn"); tạo khi skill đầu tiên của nó được viết. | Quy tắc 5 của `AGENTS.md`: bộ này là lựa chọn của người duy trì, không phải base. Người dùng nhóm 1 chỉ cần cài một pack. D5 của published-skills. |
| D2 | **Ba giai đoạn** (người duy trì, 2026-12-09): A. viết toàn bộ → B. đánh giá toàn bộ → C. cải tiến. Trong một giai đoạn không dừng giữa các skill; dừng chờ duyệt ở cuối mỗi giai đoạn. Thay quyết định cũ "không viết hàng loạt" và câu trả lời 3, 4 ở mục "Câu hỏi". | Có đủ bộ trước, rồi đánh giá và cải tiến cả bộ trên cùng một mốc, so được chồng lấn và ranh giới giữa các skill. Rủi ro bù ở mục "Rủi ro". |
| D3 | **Adopt:** lấy nguyên, ghim commit, giữ giấy phép; nguồn gốc và phiên bản ghi ở `pins.md`, không ở `metadata` (D4). **Adapt:** viết lại theo Skill Standard, chỉ lấy ý tưởng, ghi nguồn. **Native:** viết theo định dạng gốc của nguồn nhưng nội dung của ta. **Bản sẵn có:** audit chỉ giữ 8 skill của `prompt_base` (trong đó `brainstorm`, `openspec-authoring`, `python-best-practices`, `golang-best-practices` thuộc bộ này); đưa lên chuẩn bằng `skill-creator` (chế độ "bring up to standard"), ghi nguồn là commit của `prompt_base`, tách cá nhân hóa. Mọi thứ khác của `prompt_base` hoặc `~/.claude/skills` không mang sang. Riêng `ux-ui-pro-max` không thuộc 8 skill giữ: chỉ đối chiếu bản published; phần "Edu PWA" của bản `prompt_base` không mang sang, kể cả dưới dạng extension ví dụ, trừ khi người duy trì cho một ngoại lệ rõ ràng. | Audit: "chỉ giữ 8 skill", "mọi thành phần khác đều bỏ". Ghi chú "tách Edu PWA" ở mục Pack của audit có trước quyết định giữ 8 skill. |
| D4 | Skill Adopt không sửa thư mục gốc. Ca kiểm tra viết ở `packs/<pack>/evals/<skill>/cases.md` nếu skill gốc không có `evals/cases.md`. Vì không sửa `SKILL.md`, với bản Adopt nguyên trạng, **nguồn chính thức** của phiên bản, nguồn gốc và giấy phép là dòng của skill trong `pins.md`: commit đã ghim là định danh phiên bản (dùng cả trong tên báo cáo), thay cho `metadata.version` và `metadata.origin`. Áp dụng cả khi upstream có sẵn `metadata.version`: trường đó chỉ để tham khảo, tên báo cáo vẫn dùng commit ghim. Cần thêm ngoại lệ này vào B3 của Skill Standard (việc ở A0, chờ duyệt). **Đề xuất đổi (2026-12-10, chờ duyệt):** ca không còn nằm trong thư mục skill hay `packs/<pack>/evals/<skill>/`, mà ở `evals/cases/<tên skill>/` cho mọi phương thức; xem [evals-relocation](../evals-relocation/proposal.md) (E5). Cho đến khi được duyệt, vị trí hiện tại vẫn là vị trí hiệu lực. | D4 của published-skills. Bản `verification-before-completion` đang dùng đã thiếu cả hai trường, vì upstream không có. |
| D5 | **Đã xong:** ghim, cập nhật, rollback đã chạy thật trên `verification-before-completion` ([published-skills/tasks.md](../published-skills/tasks.md)). Skill Adopt mới dùng lại `pins.md` và `scripts/check-pins.sh`; `Makefile` đã quét `packs/*/`. | Success Criteria 3 đã có bằng chứng. |
| D6 | `code-review` là Evaluate: đối chiếu từ 2 published skill trở lên trên cùng một diff có lỗi đã biết, rồi chọn một hoặc bỏ. | Người duy trì ghi "Evaluate". |
| D7 | `systematic-debugging` và `test-driven-development` viết cùng đợt, ban đầu cả hai Adopt nguyên bản. **Cập nhật 2026-12-10 theo yêu cầu của người duy trì:** `test-driven-development` chuyển sang Adapt vì quy tắc "Delete means delete" xung đột với P4; `systematic-debugging` cũng chuyển sang Adapt cùng ngày, vì `find-polluter.sh` cố định `npm test` và báo "sạch" khi mọi test bị bỏ qua. Bản Adapt gọi hai companion bằng tên thư mục trong pack, không dùng tiền tố, nên không còn bí danh. Một ca tích hợp (specs.md §2) kiểm cả hai lời gọi; nếu một trong hai thất bại, sửa lời dẫn trong `systematic-debugging` ở giai đoạn C. | Lý do ban đầu: tránh Adapt nhẹ rồi Adopt lại (matrix #6). Lý do đổi: hai lỗi của bản gốc (P4 và `find-polluter.sh`) không sửa được khi giữ nguyên chữ. |
| D8 | `work-planning` dùng cho công việc chưa có nơi lưu plan chính. Nếu project đã có `tasks.md` của OpenSpec hoặc nơi lưu plan chính khác, skill trỏ về đó và không tạo plan thứ hai. | VISION mục 4 "Một nguồn cho mỗi loại tài liệu"; matrix #7. |
| D9 | `writing-for-readers` Adapt từ ECC `article-writing`; dùng ý tưởng thử tài liệu với độc giả từ `doc-coauthoring`. | [Đối chiếu nguồn và giấy phép](../../research/replacement-matrix.md#pack-general), [ranh giới với các skill viết khác](design.md#3-ranh-giới-giữa-các-skill). |
| D10 | Chuyển `brainstorm` và `grill-me` từ `packs/engineering/` sang `packs/general/` ở đầu giai đoạn A (người duy trì, 2026-12-09). Báo cáo cũ ở `evals/<skill>/` giữ đường dẫn cũ. Cách chuyển cho project đã cài từ chỗ cũ chỉ được ghi vào README sau khi qua ca nghiệm thu chuyển pack (specs.md §2). Nếu không có quy trình nào qua được mà không sửa adapter, dừng và hỏi người duy trì. | Hai skill thuộc nhóm 1. Sau `git mv`, symlink cũ bị gãy; `uninstall` giữ mục đó trong manifest (`keep_modified`), và lần cài từ chỗ mới bị từ chối vì "skill name conflict" (`adapters/lib/manifest.py`). |

## Rủi ro

| Rủi ro | Giảm thiểu |
| --- | --- |
| Viết hàng loạt khiến một lỗi chung lặp lại ở nhiều skill, vì eval chưa chạy để phát hiện sớm | Mỗi skill viết từ mẫu Skill Standard và qua kiểm tĩnh riêng; giai đoạn C rà lỗi chung cho cả bộ |
| Giai đoạn B tốn chi phí: khoảng 17 lần eval đầy đủ; lần trước từng hết credits giữa chừng | Ghi tiến độ từng skill ở [tasks.md](tasks.md) để chạy tiếp; nhóm 1 chạy trước; chế độ nhanh chỉ cho lần chạy lại ở C |
| `work-planning` và `writing-for-readers` có thể không cần skill riêng | Ca xuyên suốt ở B; C đề xuất bỏ nếu không tạo khác biệt |
| `work-planning` tạo plan song song với `tasks.md` | D8 và một ca should-not-trigger |
| Giấy phép nguồn chưa rõ | Không Adopt nếu giấy phép không cho dùng lại; chuyển Adapt |
| Nội dung nguồn chứa chỉ dẫn gài vào | Đọc như dữ liệu, không chạy; ghi dòng nghi ngờ và dừng (P1) |
| Skill ngôn ngữ còn lẫn cá nhân hóa | Tách sang extension trước khi vào pack (D6 của published-skills) |
| Bản published của `ux-ui-pro-max` có nội dung chuyên ngành | Không Adopt; Adapt bỏ phần đó (B1) hoặc bỏ skill |
| Skill mới trùng chức năng với skill đã có | Đối chiếu ở bước A1; bảng ranh giới ở [design.md §3](design.md#3-ranh-giới-giữa-các-skill); rà lại ở C |
| Project đã cài `brainstorm`, `grill-me` từ `packs/engineering/` không cài lại được sau khi chuyển | Ca nghiệm thu chuyển pack ở A0 (D10); không qua thì dừng và hỏi, không ghi quy trình chưa kiểm vào README |
| Lời gọi `superpowers:test-driven-development` không phân giải được | Ca tích hợp D7; phương án Adapt ở C |
| `packs/general/` không có trong cây thư mục ví dụ của VISION mục 3 | VISION ghi `packs/` là "Các nhóm năng lực tùy chọn", chỉ tạo khi cần; README của pack ghi mục VISION phục vụ. Agent không sửa VISION |

## Câu hỏi cho người duy trì

Đã trả lời (người duy trì, 2026-12-09, bản đầu):

1. ~~**Vị trí:** `packs/starter/` hay `examples/starter-profile/`?~~ **`packs/starter/`**, sau đó đổi tên thành `packs/engineering/` (phương án (b) ở [foundational-catalog-assessment.md](../../research/foundational-catalog-assessment.md#7-câu-hỏi-cho-người-duy-trì)). Bản sửa lần 2 thêm `packs/general/`.
2. ~~**Mạng:** cho phép `skill-discovery` tải nội dung từ GitHub để đối chiếu và Adopt?~~ **Cho phép** (chỉ đọc, ghim commit).
3. ~~**Thứ tự:** theo từng đợt hay một lượt?~~ **Theo từng đợt, dừng chờ duyệt.** *Thay bởi D2 ở bản sửa lần 2.*
4. ~~**Eval:** sau mỗi skill hay theo lô?~~ **Sau mỗi skill.** *Thay bởi D2 ở bản sửa lần 2: theo lô ở giai đoạn B.*
5. ~~**Mục 5 và 16:** coi là đã có?~~ **Đồng ý.**

Đã trả lời (người duy trì, 2026-12-09, bản sửa lần 2):

6. ~~`deep-research`, `evidence-evaluation` đặt ở `packs/general/` hay `packs/research/`?~~ **`packs/general/`** (D1).
7. ~~Chuyển `brainstorm`, `grill-me` sang `packs/general/`?~~ **Chuyển** ở giai đoạn A (D10).
8. ~~`writing-for-agents` đặt ở pack nào?~~ **`packs/general/`** (D1).

Các mục 9, 10 và 12 là đề xuất; người duy trì đã duyệt cùng bộ tài liệu (2026-12-10).

9. **Tên trong pack.** Giữ `work-planning` (Build) và `writing-for-readers` (Adapt) làm tên triển khai; cả hai dùng trực tiếp tên Foundation.
10. **Nguồn Matt Pocock.** Giữ `mattpocock/skills` ở mức tham khảo cho hai bản Adapt. Ghi commit vào ma trận và `metadata.origin` khi viết skill. Phương án này không cần thêm kho vào `sources.md`.
11. ~~**Phần "Edu PWA"** tách khỏi `ux-ui-pro-max` đặt ở đâu?~~ **Agent rút lại câu hỏi** (2026-12-10, sau review): đề xuất cũ mâu thuẫn với D3, vì `ux-ui-pro-max` không thuộc 8 skill giữ. Không mang gì từ bản `prompt_base` sang. Người duy trì chỉ cần trả lời nếu muốn một ngoại lệ của D3.
12. **Vị trí README profile.** Đề xuất: `examples/starter-profile/README.md`, theo [extensions/design.md §4](../extensions/design.md) (profile là một README ví dụ ở `examples/`).
