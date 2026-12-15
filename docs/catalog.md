# Catalog của các skill base

| | |
| --- | --- |
| Phục vụ | [VISION](VISION.md) mục 4 (nhóm và priority) và mục 5 (Foundational Skills Catalog). |
| Trạng thái | Chờ duyệt. Bảng viết tay; `scripts/check-catalog.sh` (trong `make verify`) chỉ kiểm: mỗi skill trong `skills/` có đúng một dòng và phiên bản bằng `metadata.version` của `SKILL.md`. |
| Trạng thái đánh giá | Lấy từ [bảng tổng hợp 37 skill](../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md) (M1.1). Không ghi PASS khi báo cáo cuối không gắn đúng phiên bản hiện tại. Mọi báo cáo ở độ tin cậy `limited`. |

Skill của hai pack (`general`, `engineering`) nằm ở README của từng pack: [general](../packs/general/README.md), [engineering](../packs/engineering/README.md).

| Skill | Nhóm | Priority | Phiên bản | Đánh giá |
| --- | --- | --- | --- | --- |
| `skill-evaluator` | Skill Engineering | P0 | 0.12.4 | FAIL: [2026-12-13.md](../evals/reports/meta/skill-evaluator/2026-12-13.md) |
| `skill-creator` | Skill Engineering | P0 | 0.4.5 | PASS: [2026-12-12-v0.4.5-full.md](../evals/reports/meta/skill-creator/2026-12-12-v0.4.5-full.md) |
| `skill-discovery` | Skill Engineering | P0 | 0.4.2 | PASS (bản 0.4.0): [2026-12-11-phase3-v0.4.0.md](../evals/reports/meta/skill-discovery/2026-12-11-phase3-v0.4.0.md) |
| `skill-improvement` | Skill Engineering | P1 | 0.4.3 | PASS: [2026-12-12-v0.4.3-full.md](../evals/reports/meta/skill-improvement/2026-12-12-v0.4.3-full.md) |
| `skill-audit` | Skill Engineering | P1 | 0.2.1 | PASS: [2026-12-11-phase3-v0.2.1.md](../evals/reports/meta/skill-audit/2026-12-11-phase3-v0.2.1.md) |
| `skill-composition` | Skill Engineering | P2 | 0.3.8 | PASS: [2026-12-12-v0.3.8-full.md](../evals/reports/meta/skill-composition/2026-12-12-v0.3.8-full.md) |
| `project-bootstrap` | Project Intelligence | P0 | 0.3.5 | PASS: [2026-12-12.md](../evals/reports/meta/project-bootstrap/2026-12-12.md) |
| `project-analysis` | Project Intelligence | P0 | 0.4.3 | PASS: [2026-12-11-phase3-v0.4.3.md](../evals/reports/meta/project-analysis/2026-12-11-phase3-v0.4.3.md) |
| `rule-discovery` | Project Intelligence | P0 | 0.4.5 | PASS: [2026-12-11-phase3-v0.4.5.md](../evals/reports/meta/rule-discovery/2026-12-11-phase3-v0.4.5.md) |
| `rule-audit` | Project Intelligence | P1 | 0.4.8 | PASS: [2026-12-11-phase3-v0.4.8.md](../evals/reports/meta/rule-audit/2026-12-11-phase3-v0.4.8.md) |
| `architecture-review` | Project Intelligence | P1 | 0.3.4 | PASS (bản 0.3.3): [2026-12-11-phase3-v0.3.3.md](../evals/reports/meta/architecture-review/2026-12-11-phase3-v0.3.3.md) |
| `context-audit` | Project Intelligence | P1 | 0.4.2 | PASS: [2026-12-12.md](../evals/reports/meta/context-audit/2026-12-12.md) |
| `project-sync` | Project Intelligence | P1 | 0.3.8 | PASS: [2026-12-12.md](../evals/reports/meta/project-sync/2026-12-12.md) |
| `memory-management` | Memory & Knowledge Engineering | P0 | 0.1.8 | PASS: [2026-12-12.md](../evals/reports/meta/memory-management/2026-12-12.md) |
| `knowledge-extraction` | Memory & Knowledge Engineering | P0 | 0.0.8 | FAIL ở 0.0.8, 7/9 ca ([báo cáo](../evals/reports/meta/knowledge-extraction/2026-12-14-v0.0.8-full.md)): ca 3 (thiếu vị trí dòng khi cảnh báo đầu) và ca 9 (chặn symlink đúng nhưng dùng trích dẫn không tồn tại) trượt; giữ, ghi thành giới hạn (người duy trì quyết 2026-12-14). Bản 0.0.7 PASS: [2026-12-11-v0.0.7.md](../evals/reports/meta/knowledge-extraction/2026-12-11-v0.0.7.md) |
| `knowledge-management` | Memory & Knowledge Engineering | P0 | 0.1.8 | PASS: [2026-12-11-phase3-v0.1.8.md](../evals/reports/meta/knowledge-management/2026-12-11-phase3-v0.1.8.md) |
| `knowledge-validation` | Memory & Knowledge Engineering | P1 | 0.1.7 | PASS: [2026-12-11-phase3-scratch-fixed.md](../evals/reports/meta/knowledge-validation/2026-12-11-phase3-scratch-fixed.md) |
| `session-reflection` | Memory & Knowledge Engineering | P1 | 0.1.8 | PASS: [2026-12-12-v0.1.8-full.md](../evals/reports/meta/session-reflection/2026-12-12-v0.1.8-full.md) |
| `memory-consolidation` | Memory & Knowledge Engineering | P1 | 0.1.7 | PASS: [2026-12-12-v0.1.7-full.md](../evals/reports/meta/memory-consolidation/2026-12-12-v0.1.7-full.md) |
| `knowledge-maintenance` | Memory & Knowledge Engineering | P1 | 0.1.13 | PASS (bản 0.1.12): [2026-12-11-phase3-v0.1.12.md](../evals/reports/meta/knowledge-maintenance/2026-12-11-phase3-v0.1.12.md) |
| `project-foundation` | Chưa xếp nhóm (VISION mục 6; VISION mục 4 chưa có dòng cho skill này, người duy trì quyết) | — | 0.2.2 | 0.2.2 chưa có báo cáo (bỏ mục 5–6 của template, chờ duyệt); chờ dòng 10–12 của [skill-routing](../evals/workflows/skill-routing/cases.md) và full 0.2.2. Full 0.2.1 PASS, confidence limited, chờ duyệt: có skill 18/18 lượt, đối chứng 2/9, ca 5 làm tay; holdout H1 1/2 (giảm từ 2/2), mức trưởng thành ở ca 9 chưa nhất quán ([2026-12-14-v0.2.1-full.md](../evals/reports/meta/project-foundation/2026-12-14-v0.2.1-full.md)). Partial ca 1, 6, 8 trước đó ([stability-r1-r3](../evals/reports/meta/project-foundation/2026-12-14-v0.2.1-stability-r1-r3.md)). Còn việc: `description` và mục 5–6 của template. Trước đó 0.2.0 FAIL, giữ theo quyết định của người duy trì (2026-12-14): [2026-12-14-v0.2.0-full.md](../evals/reports/meta/project-foundation/2026-12-14-v0.2.0-full.md), [stability-r3-r5](../evals/reports/meta/project-foundation/2026-12-14-v0.2.0-stability-r3-r5.md) |
