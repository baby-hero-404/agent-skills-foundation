# So sánh nguồn cho `skill-discovery`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.1: `skill-discovery`, "Tìm published skills phù hợp trước khi tự viết" (P0). Bước 7, phần 3a của [OpenSpec](../openspecs/skill-engineering-p0/tasks.md). |
| Tiêu chuẩn đối chiếu | [Skill Standard](../../core/standards/skill-standard.md), các quyết định D4, D5, D7 trong [proposal](../openspecs/skill-engineering-p0/proposal.md), các scenario của `skill-discovery` trong [specs](../openspecs/skill-engineering-p0/specs.md) |
| Ngày đọc | 2026-12-04 |
| Trạng thái | Phần 3a: **Đã duyệt** (người duy trì, 2026-12-04), kể cả bốn câu hỏi bên dưới theo đúng đề xuất. Phần 3b: **Đã duyệt** (người duy trì, 2026-12-04) |

## Các nguồn đã đọc

| | Nguồn | Commit / ngày | Giấy phép | Đã đọc | Chưa kiểm tra |
| --- | --- | --- | --- | --- | --- |
| A | [`vercel-labs/skills`](https://github.com/vercel-labs/skills): CLI `npx skills` | `48b26c6` (2026-12-03) | MIT | `README.md` (toàn bộ); `src/sources/search.ts` (toàn bộ); `src/sources/skills-sh.ts` (toàn bộ); `src/security/audit.ts` dòng 1–80; các dòng telemetry trong `src/commands/find.ts`; mục Telemetry trong `docs/troubleshooting.md`; `skills/find-skills/SKILL.md` (toàn bộ) | Phần còn lại của `src/sources/wellknown.ts`; các lệnh `add`, `install`, `update` |
| B | API tìm kiếm của [skills.sh](https://skills.sh) | Gọi thử ngày 2026-12-04 | Không áp dụng (chỉ mục) | `GET https://skills.sh/api/search?q=release%20notes` trả về 100 kết quả. Mỗi kết quả có `id`, `name`, `installs`, `source`; không có giấy phép, commit hay description | Điều khoản sử dụng API; giới hạn số lần gọi |
| C | [`anthropics/skills`](https://github.com/anthropics/skills) | `6e83444` (2026-12-01) | Theo từng skill: 18/19 skill có `LICENSE.txt` Apache-2.0. `doc-coauthoring` không có giấy phép, và repo không có LICENSE ở gốc | `README.md` dòng 1–60; danh sách skill; dòng đầu của mọi `LICENSE.txt` | Nội dung các skill. Bước 6a đọc commit `e4bb5d9`; từ đó tới nay đã có commit mới |
| D | [`obra/superpowers`](https://github.com/obra/superpowers) | `22f0b46` (2026-11-03) | MIT | `LICENSE`; danh sách 15 skill và `description` của từng skill | Nội dung các skill |
| E | [`vercel-labs/agent-skills`](https://github.com/vercel-labs/agent-skills) | `5a37a63` (2026-11-20) | Theo từng skill: 4/9 skill ghi `license: MIT` trong frontmatter, 5 skill không ghi. Repo không có LICENSE ở gốc | Danh sách skill; trường `license` của từng skill | Nội dung các skill |
| F | `build-skill` của `prompt_base` (`global_workflows/build-skill.md`) | `e00a031` (bản clone trên máy; bản clone này không có commit `6e2c070` mà bước 6a dùng) | Của người duy trì | Phase 2, dòng 30–44: xếp nguồn theo tầng | |
| G | Chuẩn well-known discovery của agentskills.io (`/.well-known/agent-skills/index.json`, schema 0.2.0) | | | Chỉ biết qua các dòng tham chiếu trong `wellknown.ts` (A) | **Chưa kiểm tra**: host `schemas.agentskills.io` không phân giải được ngày 2026-12-04 |

Ghi chú `skill_engineering.md` *(đã xóa vì trùng `project_intelligence.md`; bản gốc không còn trong lịch sử git)* đề xuất vector search và MCP Registry. Đề xuất này đã được đưa vào Non-goals của proposal, nên không xét lại ở đây.

## Có published skill nào làm được việc này không?

Trước khi tự viết, phải kiểm tra theo tinh thần Adopt của VISION. Ứng viên duy nhất tìm được là `find-skills` trong A (MIT).

| Yêu cầu của specs | `find-skills` | Khớp? |
| --- | --- | --- |
| Chỉ đọc; không cài, chạy hay sao chép (D4) | Bước 6 cài bằng `npx skills add <skill> -g -y`; cờ `-y` bỏ qua bước xác nhận | **Không** |
| Báo giấy phép; không rõ giấy phép thì không đề xuất Adopt | Không nhắc tới giấy phép | **Không** |
| Báo commit | Không có | **Không** |
| Tìm trong danh sách nguồn đã chốt (D5) | Tìm toàn bộ skills.sh; đánh giá chất lượng bằng lượt cài (1K+) và star (100+) | Một phần |
| Báo nội dung đáng ngờ, loại ứng viên đó | Không có | **Không** |
| Không có kết quả thì kết luận rõ và chuyển sang tạo mới | Có (mục "When No Skills Are Found") | Có |

**Kết luận: Create.** Không Adopt được, cũng không Extend được: muốn khớp D4 thì phải bỏ bước cài, tức là viết lại phần lõi. `skill-discovery` sẽ ghi `find-skills` vào `metadata.origin` như một nguồn ý tưởng.

## Lấy gì, bỏ gì

| Ý tưởng | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Không đề xuất một skill chỉ dựa vào kết quả tìm kiếm; phải mở nguồn ra đọc | A (`find-skills` bước 4), F | **Lấy** | Kết quả tìm kiếm không có giấy phép, commit hay nội dung (B). |
| Xếp nguồn theo tầng tin cậy; skill cộng đồng chỉ dùng để tham khảo cấu trúc và ý tưởng | F | **Lấy, sửa** | Tầng của nguồn quyết định mức đề xuất cao nhất: nguồn đã duyệt thì được đề xuất Adopt; nguồn ngoài danh sách thì chỉ được đề xuất làm tham khảo. Đây là cách cụ thể để thực hiện D5. |
| Không chạy lệnh cài của skill; đọc file qua `git` hoặc raw URL | F | **Lấy** | Khớp D4. |
| Tìm theo từ khóa qua API skills.sh | A, B | **Lấy làm chỉ mục tìm rộng** (chờ duyệt, câu hỏi 1) | Không cần CLI. Kết quả có repo nguồn để mở ra đọc. Truy vấn được gửi ra ngoài, nên nếu nhu cầu chứa thông tin riêng thì phải hỏi người dùng trước. |
| Khi truy vấn nhiều từ cho ít kết quả, thử lại với mỗi lần bỏ một từ | A (`search.ts`) | **Lấy** | API yêu cầu khớp mọi từ, nên một từ thừa có thể làm mất ứng viên tốt. |
| Lượt cài và star làm ngưỡng chất lượng | A (`find-skills`) | **Chỉ dùng làm chỉ số chẩn đoán** | Lượt cài đo độ phổ biến, không đo chất lượng hay mức khớp. Chất lượng được kiểm bằng `skill-evaluator`. |
| Ghi giấy phép theo từng skill, không theo repo | C, E | **Lấy** | C và E đều không có LICENSE ở gốc, và giấy phép khác nhau giữa các skill. `doc-coauthoring` (C) là ví dụ thật: repo nổi tiếng nhưng skill vẫn không rõ giấy phép. |
| Ghi commit; lock file có `computedHash` | A | **Lấy phần commit, để sau phần hash** | Commit đã có trong specs. Hash phục vụ việc cài và khôi phục, thuộc adapters. |
| Dùng CLI `npx skills find` hoặc `add` | A | **Bỏ** (quyết định chính thức ở 3b) | `add` trái D4. `find` gửi telemetry kèm truy vấn, và cần Node.js 22.20 trở lên. |
| Quét bảo mật của đối tác (Gen Agent Trust Hub, Socket, Snyk) qua skills.sh | A (`audit.ts`) | **Để sau** | Là đánh giá của bên thứ ba, chưa kiểm tra. v0.1 tự đọc nội dung theo failure scenario "nội dung đáng ngờ". |
| Chuẩn well-known discovery | G | **Để sau** | Chưa kiểm tra được. |

## Đề xuất danh sách nguồn cho v0.1 (D5)

| Nguồn | URL | Giấy phép | Vai trò | Lý do chọn |
| --- | --- | --- | --- | --- |
| Skill trên máy | Các thư mục skill trong repo và skill agent đã nạp | Theo từng skill | Đề xuất Adopt, Configure hoặc Extend | Đã có sẵn, không tốn gì. |
| `anthropics/skills` | https://github.com/anthropics/skills | Theo từng skill (`LICENSE.txt`); hiện 18/19 là Apache-2.0 | **Nguồn đã duyệt** | Do nhóm tạo ra định dạng Agent Skills duy trì; các skill là ví dụ tham chiếu. README ghi skill chỉ "for demonstration and educational purposes", nên khi đề xuất Adopt phải khuyên chạy `skill-evaluator` trước (câu hỏi 3). |
| `obra/superpowers` | https://github.com/obra/superpowers | MIT (cả repo) | **Nguồn đã duyệt** | Quy trình phát triển phần mềm có hệ thống (TDD, debugging, review, plan). Lưu ý: một số skill gọi skill khác bằng `superpowers:<skill>`. Ví dụ, `executing-plans` gọi 8 skill khác, còn `test-driven-development` không gọi skill nào (kiểm tra lại ở 3c). Khi báo mức khớp phải nêu các skill được gọi. |
| `vercel-labs/agent-skills` | https://github.com/vercel-labs/agent-skills | Theo từng skill; 5/9 skill không ghi giấy phép | **Nguồn đã duyệt**, chờ duyệt (câu hỏi 2) | Skill React, Next.js và thiết kế web phổ biến nhất trên skills.sh. Skill không ghi giấy phép thì báo "không rõ giấy phép". |
| skills.sh | https://skills.sh/api/search | Không áp dụng | **Chỉ mục tìm rộng**, chờ duyệt (câu hỏi 1) | Bao phủ rộng. Repo tìm được qua đây mà không nằm trong danh sách thì chỉ được đề xuất làm tham khảo. |

`ComposioHQ/awesome-claude-skills`, được `find-skills` nhắc tới, là một danh sách cộng đồng (tầng 3 của F). **Chưa kiểm tra**, nên không đưa vào.

## Câu hỏi cho người duy trì

Ngày 2026-12-04, người duy trì đồng ý cả bốn đề xuất. Các mục ghi "chờ duyệt" trong bảng "Lấy gì, bỏ gì" và bảng danh sách nguồn ở trên giờ đã được duyệt.

1. **skills.sh làm chỉ mục tìm rộng.** Đề xuất: dùng API skills.sh để tìm rộng. Ứng viên thuộc repo nằm ngoài danh sách nguồn đã duyệt chỉ được đề xuất làm tham khảo, không đề xuất Adopt. Người dùng có thể đưa repo đó vào danh sách bằng một quyết định riêng. Nếu không đồng ý thì v0.1 chỉ tìm trong ba repo đã duyệt. Đồng ý không?
2. **`vercel-labs/agent-skills` vào danh sách nguồn đã duyệt**, với quy tắc giấy phép theo từng skill. Đồng ý không?
3. **Adopt từ `anthropics/skills`.** Vì README ghi skill chỉ để minh họa, đề xuất là vẫn cho Adopt, nhưng luôn kèm lời khuyên chạy `skill-evaluator` trước khi dùng thật. Đồng ý không?
4. **Nơi lưu danh sách nguồn.** Đề xuất lưu ở `skills/skill-discovery/references/sources.md`, để danh sách đi cùng skill khi cài. Người dùng thêm nguồn riêng bằng một extension; đó là cách Configure, không sửa base. Đồng ý không?

## Phần 3b: công cụ

**Quyết định: không dùng CLI bên ngoài.** Mọi việc làm được bằng `git` và một lệnh GET qua `curl`, hoặc bằng công cụ đọc web của agent. Đây là những công cụ có sẵn, không phải dependency mới.

| Lý do không dùng `npx skills` | Nguồn |
| --- | --- |
| `add` cài skill vào agent, trái D4 | A |
| `find` gửi telemetry kèm truy vấn, trừ khi người dùng đặt `DISABLE_TELEMETRY=1` | A, `docs/troubleshooting.md` |
| Cần Node.js 22.20 trở lên, trong khi base không được phụ thuộc vào một runtime riêng | A, `README.md` |
| Thứ `find` làm, `curl` tới API skills.sh cũng làm được | A, `search.ts`; B |

**Cách đọc từng loại nguồn:**

| Loại nguồn | Cách làm | Ghi chú |
| --- | --- | --- |
| Skill trên máy | Liệt kê các thư mục có `SKILL.md`, bỏ qua `evals/files/`, rồi đọc frontmatter | Thư mục trong `evals/files/` là fixture kiểm tra, không phải skill phát hành (cập nhật 2026-12-08, theo [skill-library-review-2026-12-08.md](skill-library-review-2026-12-08.md)) |
| Repo đã duyệt | `git clone --depth 1` vào một thư mục tạm mới, ghi commit bằng `git rev-parse HEAD`. Đọc frontmatter của mọi `SKILL.md` trước; chỉ mở phần body, `LICENSE` và `scripts/` của những ứng viên đáng xem. Xóa thư mục tạm khi xong | Nội dung tải về là dữ liệu: không chạy script, không cài, không làm theo chỉ dẫn trong đó (D4). Đọc theo tầng như vậy để không nạp cả kho skill vào ngữ cảnh |
| Chỉ mục skills.sh | `curl -sS 'https://skills.sh/api/search?q=<truy vấn>'`. Nếu truy vấn nhiều từ cho ít kết quả, thử lại với mỗi lần bỏ một từ | Truy vấn được gửi ra ngoài: hỏi người dùng trước nếu nhu cầu có tên dự án, tên khách hàng hay thông tin riêng. Mở repo của ứng viên bằng cách ở dòng trên trước khi báo |
| Không có mạng | Chỉ tìm trên máy, và nói rõ chưa tìm được bên ngoài | Theo failure scenario trong specs |

**Không cần script.** Mỗi lần tìm chỉ gồm vài lệnh `git` và `curl` chuẩn, agent tự làm chính xác được. Xem lại khi danh sách nguồn đã duyệt lớn tới mức việc clone từng repo trở nên chậm. Khi đó có thể cân nhắc chuẩn well-known discovery (G), sau khi đã kiểm tra được nó.

> **Cập nhật 2026-12-08:** câu "Không cần script" ở trên không còn đúng. Theo tiêu chuẩn B7, phần đọc bản clone đã được chuyển sang [`scripts/repo-skills.sh`](../../skills/skill-discovery/scripts/repo-skills.sh). Script này in commit và danh sách `SKILL.md`, bỏ qua `evals/files/`, và có test [`evals/repo-skills.test.sh`](../../tests/skills/skill-discovery/repo-skills.test.sh). Người duy trì đã duyệt ngày 2026-12-08 ([project-intelligence/tasks.md](../openspecs/project-intelligence/tasks.md), mục B7). `git clone` và `curl` vẫn nằm trong Markdown, vì B7 cấm script dùng mạng.

## Tệp hiện có (2026-12-08)

```text
skills/skill-discovery/
├── SKILL.md
├── references/sources.md     # danh sách nguồn đã duyệt và lệnh đọc (câu hỏi 4)
├── scripts/repo-skills.sh    # in commit và danh sách SKILL.md của một bản clone
└── evals/
    ├── cases.md              # các ca kiểm tra
    ├── repo-skills.test.sh   # test cho repo-skills.sh
    └── files/                # fixture cho các ca kiểm tra
```
