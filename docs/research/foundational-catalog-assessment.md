# Đánh giá: chiến lược Adopt → Adapt → Build và catalog 25 skill

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 2 (Layer 2), mục 4 (Bốn phương thức mở rộng), mục 5 (Core Objective "Ưu tiên tái sử dụng các published skills"; Expected Deliverables "Foundational Skills Catalog", "Published Skills Replacement Matrix"). [ROADMAP](../ROADMAP.md) chặng F và G. |
| Đầu vào | Đề xuất của người duy trì (2026-12-09): triết lý Adopt → Adapt → Build, 7 repository tham khảo, catalog 25 skill theo 6 nhóm. Đối chiếu với [replacement-matrix.md](replacement-matrix.md), [shared-capability-packs/proposal.md](../openspecs/shared-capability-packs/proposal.md), [sources.md](../../skills/skill-discovery/references/sources.md) và 20 skill trong `skills/`. |
| Trạng thái | **Chờ duyệt**. Người duy trì đã trả lời 4 câu hỏi ở mục 7 (2026-12-09); bản nháp mục 5 đã được chèn vào VISION mục 4. Đã kiểm [hai nguồn ở bước 3](replacement-matrix.md#hai-nguồn-tham-khảo-của-catalog) và đối chiếu [năm skill ở bước 4](replacement-matrix.md#năm-skill-còn-thiếu-trong-catalog). Chưa thêm nguồn, cài hay tạo skill trong lần đối chiếu này. |

## 1. Triết lý so với VISION

VISION mục 4 đã có bốn phương thức: Adopt, Configure, Extend, Create. Đề xuất mới khớp với chúng như sau:

| Đề xuất | VISION mục 4 | Phần mới |
| --- | --- | --- |
| Adopt | Adopt | Không |
| Adapt (lớp mỏng theo workflow) | Configure + Extend | Không |
| Build (chỉ khi tạo giá trị riêng) | Create | **Thứ tự ưu tiên** bắt buộc và **điều kiện** để được Build |
| "Catalog, không bật cả 25 skill" | Chưa có | **Mới** |
| "OpenSpec và Superpowers không cùng ép hai bộ plan" | Chỉ có ở mức nguyên tắc chung (Single Source of Truth, mục 6) | **Mới**, ở mức áp dụng cho skill |

Vậy cần bổ sung ba ý chứ không cần thay mô hình bốn phương thức. Bản nháp ở mục 5.

## 2. Đối chiếu 25 skill với repository

Ký hiệu trạng thái: **Có** (đã có skill trong repo), **Đã lên kế hoạch** (có trong [shared-capability-packs](../openspecs/shared-capability-packs/proposal.md)), **Đã quyết bỏ** (theo [replacement-matrix.md](replacement-matrix.md)), **Thiếu** (repo chưa có, chưa có kế hoạch).

| Nhóm | Skill đề xuất | Đề xuất | Trong repository | Trạng thái |
| --- | --- | --- | --- | --- |
| Engineering | `brainstorming` | Adopt | `brainstorm`, starter đợt 2 | Đã lên kế hoạch, nhưng là **Adapt**: bản gốc ép gọi `superpowers:writing-plans`, ghi vào `docs/superpowers/specs/` và kèm server trình duyệt (matrix #5) |
| Engineering | `writing-plans` | Adopt | Matrix #7 | **Đã quyết bỏ**: trùng `tasks.md` của OpenSpec. Đúng với lo ngại "hai bộ plan" trong đề xuất |
| Engineering | `systematic-debugging` | Adopt | Starter đợt 3 | Đã lên kế hoạch (Adopt) |
| Engineering | `test-driven-development` | Adopt | Matrix #1: Adopt. Thêm vào [shared-capability-packs](../openspecs/shared-capability-packs/proposal.md) ở bản sửa lần 2 (2026-12-09; bộ tài liệu đã duyệt 2026-12-10) | **Thiếu** trong kế hoạch; đề xuất đưa vào (chờ duyệt) |
| Engineering | `code-review` | Adopt | Starter đợt 8 (Evaluate); matrix #4 `receiving-code-review` là Adopt | Đã lên kế hoạch |
| Engineering | `verification-before-completion` | Adopt | `packs/engineering/`, đã ghim `22f0b46` | **Có**. Báo cáo 2026-12-09: Δ = 0 trên Antigravity, cần chạy lại trên Codex CLI sạch |
| Engineering | `git-worktree` | Adopt | Bước 4: đã đọc `superpowers:using-git-worktrees`; đề xuất Adapt, không dùng nguyên bản | **Thiếu** trong pack |
| Engineering | `subagent-development` | Adopt | Matrix #2 | **Đã quyết bỏ**: phụ thuộc cứng 3 companion skill và `.superpowers/sdd/` |
| Research | `deep-research` | Adapt | Không thấy ứng viên đa nguồn phù hợp ở ba kho đã duyệt | **Thiếu**; đề xuất hoãn Build |
| Research | `evidence-evaluation` | Adapt | Đề xuất Adapt từ ví dụ nội bộ `research-source-note`; `knowledge-validation` chỉ kiểm mục đã lưu | **Thiếu** cho nghiên cứu chung |
| Research | `technical-comparison` | Adapt | `skill-discovery` chỉ so skill; chưa thấy ứng viên so công nghệ theo cùng tiêu chí | **Thiếu**; đề xuất hoãn Build |
| Architecture | `codebase-onboarding` | Adapt | `project-bootstrap` + `project-analysis` | **Có** (Build) |
| Architecture | `architecture-analysis` | Adapt | `project-analysis` | **Có** (Build) |
| Architecture | `architecture-review` | Adapt | `architecture-review` | **Có** (Build) |
| Architecture | `dependency-analysis` | Adapt | Một phần ở `architecture-review` (chu trình import, phạm vi ảnh hưởng của diff) | **Có một phần**. Chưa có: phụ thuộc bên ngoài (package, phiên bản, giấy phép) |
| Context | `project-bootstrap` | Build | `project-bootstrap` | **Có** |
| Context | `rule-discovery` | Build | `rule-discovery` | **Có** |
| Context | `rule-audit` | Build | `rule-audit` | **Có** |
| Context | `knowledge-maintenance` | Build | `knowledge-maintenance` | **Có** |
| Memory | `memory-recall` | Build | Phần recall của `memory-management` | **Có** |
| Memory | `memory-consolidation` | Build | `memory-consolidation` | **Có** |
| Memory | `session-reflection` | Build | `session-reflection` | **Có** |
| Meta | `skill-creator` | Adopt | `skill-creator` | **Có**, nhưng là **Build**: bước 6a đã so `anthropics/skills` và chọn tự viết ([so sánh](skill-creator-comparison.md)) |
| Meta | `skill-evaluation` | Adapt | `skill-evaluator` | **Có** |
| Meta | `skill-maintenance` | Build | `skill-audit` + `skill-improvement` | **Có** |

Tổng kết:

- 15 skill đã có, trong đó `dependency-analysis` chỉ có một phần và `verification-before-completion` nằm trong `packs/engineering/`. Ba nhóm Context, Memory và Meta đã đủ.
- 3 skill đã lên kế hoạch ở starter: `brainstorming`, `systematic-debugging`, `code-review`.
- 2 skill đã quyết bỏ: `writing-plans`, `subagent-development`.
- 5 skill thiếu: `test-driven-development`, `git-worktree`, `deep-research`, `evidence-evaluation`, `technical-comparison`.
- 3 chỗ đề xuất ghi phương thức khác với quyết định đã có bằng chứng: `brainstorming` (Adapt, không Adopt), `skill-creator` (Build, không Adopt), và nhóm Architecture (Build, không Adapt). Tài liệu này giữ quyết định đã có, trừ khi người duy trì đổi.

## 3. Bảy repository tham khảo

| Repository | Trong `sources.md` | Đã đọc nội dung | Vai trò hiện tại |
| --- | --- | --- | --- |
| `obra/superpowers` | Có | Có, @ `22f0b46` ([matrix](replacement-matrix.md)) | Nguồn Adopt chính cho Engineering |
| `anthropics/skills` | Có | Có, @ `c82f95b` | Tham khảo cấu trúc; Adopt sau khi đánh giá (README nguồn ghi là minh họa) |
| `Fission-AI/OpenSpec` | Có (người duy trì duyệt 2026-12-09) | Có, @ `7413e41` | Adapt thành `spec-authoring` (starter đợt 5) |
| `affaan-m/ECC` | Có (người duy trì duyệt 2026-12-09) | Có, @ `4adeee6`, MIT | Reference only. `codebase-onboarding` là nguồn ý tưởng của `project-analysis` (`metadata.origin`, [so sánh](project-analysis-comparison.md)); `knowledge-ops` được xếp Reference only ([so sánh](knowledge-management-comparison.md)) |
| `willhama/md-file-study` | Không | Có, @ `c19de1e`, **không có file giấy phép** (chỉ lấy ý, không chép chữ) | Nguồn ý tưởng của bộ thẻ GOTCHAS trong [memory-standard.md](../../core/standards/memory-standard.md) và của `session-reflection`; được đọc ở [project-context](project-context-comparison.md), [rule-discovery](rule-discovery-comparison.md), [memory-store](memory-store-comparison.md) |
| `Marontis/agentic-engineering` | Không | Có, @ `bf5dfb68`, CC BY 4.0 | Reference only: tham khảo cách tách dữ liệu gốc khỏi kết luận và phân biệt thiếu bằng chứng với nguồn mâu thuẫn; không lưu vĩnh viễn lịch sử thực thi. |
| `Asixa/codemap-skill` | Không | Có, @ `93d1f3c`, MIT | Reference only: hash cho biết tệp trong module đã đổi, không khẳng định knowledge đã sai. Hữu ích cho việc chọn nguồn cần đọc lại. |

Xem [bằng chứng ở từng commit và giới hạn của hai nguồn](replacement-matrix.md#hai-nguồn-tham-khảo-của-catalog). Việc kiểm nguồn không phải là quyết định thêm vào danh sách được phép Adopt.

## 4. Xung đột OpenSpec và Superpowers

Repository đã giải quyết phần lớn xung đột này:

- `writing-plans` bị bỏ, vì `tasks.md` của OpenSpec là nơi duy nhất chứa plan (matrix #7).
- `brainstorm` được Adapt để bỏ gate ép gọi `writing-plans` và bỏ đường dẫn `docs/superpowers/specs/` (matrix #5).
- `systematic-debugging` gọi `superpowers:test-driven-development`. Nếu Adopt `test-driven-development`, lời gọi này tự có đích. Nếu không, phải Adapt (matrix #6).

Phần còn thiếu là một nguyên tắc chung để áp cho mọi skill Adopt sau này, không xử lý từng ca. Bản nháp nằm ở mục 5.

## 5. Bản nháp bổ sung VISION

Theo quy tắc 1 của `AGENTS.md`, agent không sửa VISION. Người duy trì cho phép agent chèn đúng đoạn dưới đây (ngoại lệ một lần, 2026-12-09). Đoạn này nằm ở cuối mục 4, sau ví dụ `investment-extension`, để ba tiêu đề mới không kéo ví dụ đó vào dưới chúng:

```markdown
### Thứ tự ưu tiên: Adopt → Adapt → Build

Khi cần một năng lực, xét theo thứ tự:

1. **Adopt:** published skill đã giải quyết tốt bài toán chung thì dùng nguyên, ghim phiên bản.
2. **Adapt:** chỉ thêm một lớp mỏng theo workflow (Configure hoặc Extend ở trên).
3. **Build:** chỉ tự xây những thứ tạo giá trị riêng mà chưa nguồn nào có (Create ở trên).

Muốn Build phải ghi lại đã tìm ở đâu và vì sao nguồn có sẵn không đạt.

### Catalog không phải danh sách bật

Foundational Skills Catalog gồm meta-skills của base (4.1–4.3) và shared capabilities (Layer 2), xếp theo nhóm: Engineering, Research, Architecture, Context, Memory, Meta. Đây là danh mục để chọn. Mỗi project hoặc profile chỉ bật những skill phù hợp.

### Một nguồn cho mỗi loại tài liệu

Khi dùng nhiều bộ skill cùng lúc (ví dụ một bộ quản lý đặc tả và một bộ quản lý quy trình engineering), mỗi feature chỉ có một bộ plan và một bộ design. Skill nào ép tạo tài liệu song song thì phải Adapt hoặc cấu hình để trỏ về nguồn chính.
```

## 6. Các bước cần làm trước khi thêm skill

Đề xuất gộp vào chặng F của ROADMAP, không mở chặng mới (ROADMAP mục 5, nguyên tắc 1):

| # | Việc | Đầu ra | Phụ thuộc |
| --- | --- | --- | --- |
| 1 | Chèn bản nháp VISION (mục 5) | VISION cập nhật (đã chèn 2026-12-09) | — |
| 2 | Ghi cách xếp pack (câu hỏi 3: đã chọn b) | Đã đổi tên `packs/starter/` thành `packs/engineering/` và ghi vào [shared-capability-packs/proposal.md](../openspecs/shared-capability-packs/proposal.md) (2026-12-09). Chưa tạo `packs/research/`: chỉ tạo khi có skill thật (VISION mục 3) | 1 |
| 3 | Đã kiểm chỉ đọc `Marontis/agentic-engineering` và `Asixa/codemap-skill`, ghim commit | [Hai dòng kết quả](replacement-matrix.md#hai-nguồn-tham-khảo-của-catalog). `Fission-AI/OpenSpec` và `affaan-m/ECC` đã được thêm vào [sources.md](../../skills/skill-discovery/references/sources.md) (người duy trì duyệt 2026-12-09); `md-file-study` không có giấy phép nên chỉ lấy ý. | 1 |
| 4 | Đã đối chiếu 5 skill thiếu với 3 nguồn đã duyệt trước, rồi với `Fission-AI/OpenSpec` và `affaan-m/ecc` (2026-12-09) | [Năm dòng kết quả, phương thức và lý do](replacement-matrix.md#năm-skill-còn-thiếu-trong-catalog) và [đối chiếu bổ sung](replacement-matrix.md#đối-chiếu-bổ-sung-với-hai-nguồn-mới-2026-12-09): `deep-research` đổi từ hoãn Build sang Adapt; bốn skill còn lại không đổi. Chờ người duy trì chọn skill trước bước 5. Chưa đổi OpenSpec hay tạo pack. | 3 |
| 5 | Cập nhật OpenSpec: thêm các skill được chọn vào starter-profile (hoặc pack mới), giữ quy trình 7 bước và từng đợt dừng chờ duyệt | Đã thêm `deep-research` và `evidence-evaluation` (cả hai Adapt, người duy trì chọn 2026-12-09) vào [shared-capability-packs/proposal.md](../openspecs/shared-capability-packs/proposal.md) (mục 1.2, 3.1, 5). Người duy trì đã duyệt phần cập nhật OpenSpec này (2026-12-09); chưa tạo skill | 2, 4 |
| 6 | Trang catalog (chặng G, việc 2): mở rộng từ 20 skill ra cả shared capabilities, có cột phương thức và trạng thái đánh giá | Trang catalog | 5 |

Starter đợt 1 (`verification-before-completion`) đã xong. Các đợt 2–8 tiếp tục như kế hoạch hiện tại, không phải chờ bước 3–5.

## 7. Câu hỏi cho người duy trì

Người duy trì đã trả lời ngày 2026-12-09:

1. **Cho agent chèn.** Agent đã chèn đúng bản nháp mục 5 vào VISION mục 4.
2. **Giữ các quyết định đã có:** `brainstorming` là Adapt; bỏ `writing-plans` và `subagent-development`; `skill-creator` và nhóm Architecture là Build.
3. **Phương án (b):** tách theo VISION mục 3 thành `packs/engineering/` và `packs/research/`. Người duy trì chọn **đổi tên** `packs/starter/` thành `packs/engineering/`. Agent đã đổi tên và cập nhật đường dẫn trong tài liệu sống; báo cáo và nhật ký thử nghiệm cũ giữ đường dẫn cũ kèm ghi chú "nay là `packs/engineering/`". Chưa tạo `packs/research/`. *Cập nhật 2026-12-09:* người duy trì quyết định đặt toàn bộ skill nhóm 1 (gồm `deep-research`, `evidence-evaluation`) ở `packs/general/`; `packs/research/` chỉ tạo khi có skill nghiên cứu chuyên dụng ([shared-capability-packs](../openspecs/shared-capability-packs/proposal.md) D1, bản sửa lần 2, chờ duyệt).
4. **Người duy trì đã tự kiểm** hai repository ở bước 3. Kết quả nằm ở [replacement-matrix.md](replacement-matrix.md#hai-nguồn-tham-khảo-của-catalog).
