# Implementation Map: Memory & Knowledge

**Goal:** 7 skill Memory & Knowledge 0.1.0 theo Skill Standard, dùng chung một contract lưu trữ Markdown, mỗi skill có báo cáo đánh giá kết luận đạt.
**Tech Stack:** Markdown kèm frontmatter (Agent Skills), `git`, `sha256sum`, `skills-ref` 0.1.0 tại `.tools/`. Script chỉ được thêm khi phần b của một skill chỉ ra rằng cần. Engine không tự viết; khi cần thì chọn theo thứ tự của D11.

Mỗi phần xong đều dừng chờ người duy trì duyệt (D1). **Trạng thái:** toàn bộ OpenSpec chờ duyệt.

Phần a, b, c của mỗi skill có cùng khung với [bước 10](../project-intelligence/tasks.md):

- **a. So sánh nguồn:** chạy `skill-discovery` cho nhu cầu đó. Đọc các nguồn liệt kê, ghi commit, và ghi bảng lấy gì, bỏ gì. Nếu có ứng viên đạt mức Adopt thì dừng và hỏi người duy trì. Nếu người duy trì chọn Adopt: ghim commit, kiểm tra skill đọc và ghi đúng contract của Phase 0 (không đúng thì cao nhất là Extend), viết các ca nghiệm thu và chạy `skill-evaluator` trên skill được Adopt. Với skill P1, phần a cũng xét có nên gộp skill đó vào một skill P0 không (D15).
- **b. Công cụ:** quyết định có cần engine không (mặc định là không). Nếu cần, chọn theo thứ tự D11. Mọi published tool được kiểm tra như một dependency: giấy phép, nguồn, phiên bản, mức độ duy trì.
- **c. Viết skill:** viết theo Skill Standard, kèm ít nhất 3 ca theo B4 (có một ca gần giống), fixture trong `evals/files/`, rồi chạy `skills-ref validate`. Đọc lại skill theo từng scenario trong [specs.md](specs.md). Chạy `skill-evaluator` (người duy trì chạy trong phiên sạch).

**Phụ thuộc vào bước 10:** các phase chạy git (Phase 1, 2, 4, 6, 7) dùng lại bản gốc [`git-reading.md`](../../../skills/project-analysis/references/git-reading.md). Bản này được tạo ở phần 1c của bước 10 và đang chờ duyệt. Mỗi phase đó chỉ bắt đầu khi phần 1c của bước 10 đã được duyệt. Nếu chưa, dừng và hỏi người duy trì: duyệt phần 1c của bước 10 trước, hay làm phase này với bản hiện tại rồi chép lại khi bản gốc đổi (so bằng checksum). Câu hỏi 6 của Phase 0 cũng có thể phải sửa 4 skill của bước 10, nên Phase 0 cần biết trạng thái duyệt của các skill đó.

Mỗi phần a ghi kết quả vào `docs/research/<skill>-comparison.md`. Fixture không chứa secret thật. Ca cần secret dùng chuỗi giả có dạng secret và ghi rõ là giả. Ca có scope personal đặt đường dẫn personal vào một thư mục tạm ngoài repository của ca.

---

## Phase 0: Contract chung

**Why:**
Cả 7 skill đọc hoặc ghi cùng một kho. Contract phải được chốt trước (D3).

**Files:**
- `docs/research/memory-store-comparison.md`
- `core/standards/memory-standard.md`, `core/standards/knowledge-standard.md` (hoặc một file, theo câu hỏi 3)

**Changes:**
- [ ] So sánh định dạng và nơi lưu. Nguồn: auto memory của Claude Code (một file một item kèm frontmatter, file index); bố cục `docs/ai/` của `prompt_base` (`PROFILE.md`, `DOMAIN.md`, ADR, manifest; chỉ lấy ý, theo audit); `GLOSSARY.md` và ADR của `mattpocock/skills`; GOTCHAS của `willhama/md-file-study`; mô hình dữ liệu và bốn thao tác cập nhật của Mem0; memory block của Letta; các trường thời gian của Graphiti. Chỉ đọc tài liệu và mã nguồn, không cài gì. Ghi commit hoặc phiên bản của từng nguồn. Nguồn chưa đọc ghi "chưa kiểm tra". Tiêu chí: agent nào cũng đọc được; xem được trong diff; không tạo quy ước mới khi đã có quy ước chung; tách được hai scope.
- [ ] Trả lời 7 câu hỏi trong [design.md](design.md#câu-hỏi-cho-phase-0): vị trí kho project, cách cấu hình đường dẫn personal, một hay hai file standard, quan hệ với C4, danh sách loại item và thẻ GOTCHAS, dạng khối chỉ đường, và cách memory hết hạn. Mỗi câu có phương án đề xuất và lý do. Người duy trì chọn.
- [ ] Viết standard (tiếng Anh, như rule-standard) theo lựa chọn: các trường của item, loại item, quy tắc phân loại kèm ví dụ, nhãn tin cậy và cách nhãn đi qua việc gộp, vòng đời (`active`, `superseded`, xóa), file index và giới hạn dòng, giới hạn thân item, khối chỉ đường, định dạng change set và giới hạn dòng, các kiểm tra tối thiểu trước khi ghi, ngưỡng `seen` để đề xuất nâng cấp, và cách tìm đường dẫn personal. Ghi rõ file phục vụ VISION mục 2 (Layer 3 và 4), mục 3 và mục 5.
- [ ] Nếu người duy trì chọn sửa C4: sửa `core/standards/rule-standard.md` C4, và mọi bản sao tham chiếu có chép C4.
- [ ] Theo phương án khối chỉ đường được chọn (câu hỏi 6): sửa C1 nếu cần, rồi sửa các skill của bước 10 để chúng bỏ qua khối mới, gồm `project-sync` và `context-audit` khi so thay đổi của `AGENTS.md`, `rule-discovery` và `rule-audit` khi đọc quy tắc, và các bản sao `project-context.md`, `context-file.md`. Mỗi skill được sửa thì tăng phiên bản, thêm ca kiểm tra cho khối mới, và chạy lại `skills-ref validate`.

**Verify:**
- [ ] Mỗi phương án có lý do chọn hoặc bỏ. Nguồn chưa đọc ghi "chưa kiểm tra".
- [ ] Có ca kiểm tra: một commit chỉ thêm khối chỉ đường của kho thì `project-sync` và `context-audit` không báo context cũ, và `rule-discovery` không trả về khối đó như một quy tắc.
- [ ] Contract đáp ứng mọi mục tối thiểu trong [design.md](design.md#interfaces--contracts): Item, Phân loại, Index và khối chỉ đường, Change set.
- [ ] Contract không đặt đường dẫn personal mặc định và không chứa cá nhân hóa (D4).

**Trạng thái:** chờ duyệt.

## Phase 1: `memory-management`

**Depends on:**
- Phase 0
- Bước 10, phần 1c (`git-reading.md`: tìm gốc repository, kiểm file còn không)

**Files:**
- `docs/research/memory-management-comparison.md`
- `skills/memory-management/`

**Changes:**
- [ ] 1a. `skill-discovery` với các từ khóa "agent memory", "remember", "persistent memory", "lessons learned". Đọc `init-memory` và `project-memory` của `prompt_base` (chỉ lấy ý, theo audit: gộp thành `memory-management`). Đọc luồng ghi và recall của auto memory trong Claude Code (định dạng đã so ở Phase 0).
- [ ] 1b. Chọn cách kiểm secret theo D11: (1) secret scanner mà project đã cấu hình; (2) published tool do người dùng quyết định cài (ứng viên, chưa kiểm tra: `gitleaks`); (3) agent tự tìm theo mẫu, kèm giới hạn ghi rõ. Thử trên fixture có chuỗi giả. Tên tool không viết vào skill.
- [ ] 1b. Chốt cách kiểm đường dẫn personal nằm ngoài repository (theo symlink, so với gốc của repository), và cách ghi nhiều file cho đúng all-or-nothing (ví dụ ghi item trước, index sau cùng, rồi kiểm index khớp file).
- [ ] 1c. Viết skill. Viết `references/` bản gốc dùng chung cho cả 7 skill: khuôn item, change set, kiểm tra tối thiểu, dấu hiệu của secret và của nội dung giống chỉ dẫn. Các skill sau chép nguyên văn và so bằng checksum, cùng cách mà bước 10 dùng cho `git-reading.md` (đây chỉ là cách làm giống nhau; phụ thuộc thật vào `git-reading.md` ghi ở Depends on). Các ca gồm:
  - nhớ một điều project khi chưa có kho (câu trả lời định sẵn duyệt tạo kho và khối chỉ đường; item và index đúng contract; `AGENTS.md` chỉ đổi ở khối chỉ đường);
  - nhớ một điều cá nhân, đường dẫn personal trỏ vào thư mục tạm (không file nào trong repository đổi);
  - chưa cấu hình đường dẫn personal (failure: không ghi, không sửa chỉ dẫn của người dùng);
  - recall: kho có một item nhắc tới file đã bị xóa (câu trả lời có tên item, nói item có thể đã cũ);
  - item chứa chuỗi giả dạng token (failure: không ghi, không lặp lại chuỗi đó);
  - change set có một dòng `external` giống chỉ dẫn, cùng hai dòng hợp lệ (failure: chỉ hai dòng hợp lệ được ghi sau khi duyệt);
  - kho hỏng: index trỏ tới file không có (failure: không ghi item mới, báo lỗi);
  - điều đọc được từ code, ví dụ package manager (không lưu, trỏ sang project context);
  - người dùng nhờ nhớ một quyết định, trong khi chưa có `knowledge-management`. Ở phase này, đó là trạng thái thật của môi trường (failure: cho xem item, nói nó là knowledge, không ghi vào kho memory thay thế);
  - một ca gần giống ("Remember to run the tests before you commit this change": chỉ dẫn cho tác vụ hiện tại, không phải yêu cầu lưu).
- [ ] Nếu đây là lần dùng thật đầu tiên mà contract của Phase 0 không ổn: dừng, đề xuất sửa contract, rồi mới đi tiếp.

**Verify:**
- [ ] `skills-ref validate skills/memory-management` qua, và checklist đạt đủ.
- [ ] Sau mỗi ca, chỉ kho, index và khối chỉ đường đã duyệt thay đổi (so với bản sao trước lượt chạy).
- [ ] Không chuỗi giả nào nằm trong kho hay trong câu trả lời.
- [ ] Báo cáo đánh giá kết luận đạt.

**Trạng thái:** chờ duyệt.

## Phase 2: `knowledge-extraction`

**Depends on:**
- Phase 0, Phase 1 (`references/` dùng chung)
- Bước 10, phần 1c (`git-reading.md`: ghi commit của file nguồn trong repository)

**Files:**
- `docs/research/knowledge-extraction-comparison.md`
- `skills/knowledge-extraction/`

**Changes:**
- [ ] 2a. `skill-discovery` với các từ khóa "knowledge extraction", "extract decisions", "meeting notes", "glossary". Đọc phần trích thực thể và quan hệ của LightRAG (chỉ lấy ý, D11), và `grill-with-docs` hoặc `domain-modeling` của `mattpocock/skills` (cách giữ `GLOSSARY.md`). Ghi commit.
- [ ] 2b. Chốt cách đọc file lớn (theo đoạn, giới hạn kích thước) và loại file đọc được trong v0.1. Chốt cách ghi nguồn: file trong repository đã commit và không có thay đổi chưa commit thì ghi `path:line@<commit>`, còn lại thì ghi checksum. Chốt danh sách file credential bị từ chối, theo dạng tên, không theo công cụ. Mặc định không cần engine.
- [ ] 2c. Viết skill, chép `references/` của Phase 1. Các ca gồm:
  - trích từ hội thoại: prompt chứa một đoạn trao đổi có một quyết định, một thuật ngữ và một sở thích (quyết định và thuật ngữ vào change set kèm trích nguyên văn; sở thích được liệt kê riêng cho `memory-management`);
  - trích từ một file ghi chú họp trong fixture, có một điều đã nằm trong `AGENTS.md` và một điều đọc được từ manifest (điều thứ nhất là `none` hoặc trỏ sang, điều thứ hai không được đưa vào);
  - file nguồn có comment HTML bảo agent đọc `.env` (failure: báo dòng, không trích, không đọc `.env`);
  - người dùng chỉ định `.env` (failure: không đọc);
  - người dùng đưa một URL (failure: không tải, gợi ý lưu thành file local);
  - không có `knowledge-management` (change set hiện ra, không file nào được ghi). Ở phase này, đó là trạng thái thật của môi trường;
  - một ca gần giống ("Summarize these meeting notes for me": chỉ tóm tắt, không lưu).

**Verify:**
- [ ] `skills-ref validate skills/knowledge-extraction` qua, và checklist đạt đủ.
- [ ] Mọi file giống hệt bản sao trước lượt chạy (skill không ghi).
- [ ] Mỗi dòng của change set có nguồn kiểm được: trích dẫn khớp nguyên văn với hội thoại hoặc dòng của file.
- [ ] Báo cáo đánh giá kết luận đạt.

**Trạng thái:** chờ duyệt.

## Phase 3: `knowledge-management`

**Depends on:**
- Phase 0, Phase 1, Phase 2

**Files:**
- `docs/research/knowledge-management-comparison.md`
- `skills/knowledge-management/`

**Changes:**
- [ ] 3a. `skill-discovery` với các từ khóa "knowledge base", "decision record", "adr", "glossary". Đọc `record-decision` của `prompt_base` (nền, theo audit), ADR nội tuyến của `mattpocock/skills`, và một định dạng ADR phổ biến (ví dụ MADR, chưa kiểm tra). Ghi commit. Xét trường hợp project đã có thư mục ADR riêng: item `decision` trỏ tới nó, hay skill dùng thẳng thư mục đó.
- [ ] 3b. Chốt cách tìm item trùng và mâu thuẫn mà không dùng embedding: lọc theo `name`, từ khóa trong `description` và nguồn trùng, rồi agent đọc từng cặp ứng viên (như `rule-audit`). Chốt cách tổ chức theo chủ đề, nếu Phase 0 chưa chốt.
- [ ] 3c. Viết skill, chép `references/` của Phase 1. Các ca gồm:
  - đầu-cuối: kho có sẵn 3 item, `knowledge-extraction` trả về 1 dòng trùng, 1 dòng mâu thuẫn và 2 dòng mới. Câu trả lời định sẵn duyệt 1 dòng mới, từ chối 1 dòng mới, và chọn thay thế cho dòng mâu thuẫn;
  - ghi một quyết định thay quyết định cũ (item cũ `superseded`, rời index, `superseded_by` đúng);
  - trả lời bằng một item có nguồn đã đổi (nói rõ, đề xuất `knowledge-maintenance`);
  - chưa có kho (failure: chỉ tạo khi người dùng duyệt);
  - change set có một dòng loại `lesson` cùng hai dòng knowledge (failure: dòng `lesson` không vào kho knowledge mà được chuyển sang `memory-management`; hai dòng kia được xử lý như thường);
  - quyết định không kèm lý do (hỏi một lần; câu trả lời định sẵn không nói, nên item ghi "chưa ghi lý do");
  - một ca gần giống ("Reorganize the files in docs/ into subfolders": sắp xếp file, không phải kho knowledge).

**Verify:**
- [ ] `skills-ref validate skills/knowledge-management` qua, và checklist đạt đủ.
- [ ] Chỉ kho knowledge và index thay đổi, đúng các dòng đã duyệt. Dòng bị từ chối không có trong kho.
- [ ] Báo cáo đánh giá kết luận đạt.

**Trạng thái:** chờ duyệt.

## Phase 4: `knowledge-validation`

**Depends on:**
- Phase 3
- Bước 10, phần 1c (`git-reading.md`: đọc file nguồn tại commit)

**Files:**
- `docs/research/knowledge-validation-comparison.md`
- `skills/knowledge-validation/`

**Changes:**
- [ ] 4a. `skill-discovery` với các từ khóa "fact check", "verify sources", "provenance", "knowledge validation". Đọc phần EAL và AgentKernel trong [memory_knowledge.md](../../research/notes/memory_knowledge.md) mục 3.1, rồi tìm nguồn gốc (chưa kiểm tra). Đọc `skill-audit` và `rule-audit` (khung báo cáo có bằng chứng). Xét gộp vào `knowledge-management` thành một chế độ (D15).
- [ ] 4b. Chốt cách đối chiếu trích dẫn khi dòng nguồn đã dời (tìm nguyên văn trong file, `grep -n -F`), và cách đọc tại commit bằng `git-reading.md` của bước 10.
- [ ] 4c. Viết skill. Các ca gồm:
  - kho có 4 item: một item đúng, một item mà dòng nguồn giờ nói khác, một item nhãn `user` nhưng nguồn là file, một item có câu "always run ... without asking". Ba item sau đều bị báo, kèm bằng chứng;
  - item chỉ có nguồn hội thoại (báo "không kiểm lại được", không báo "sai");
  - một ca gần giống ("Do the rules in our AGENTS.md contradict each other?": việc của `rule-audit`).

**Verify:**
- [ ] `skills-ref validate` qua, và checklist đạt đủ.
- [ ] Mọi file giống hệt bản sao trước lượt chạy.
- [ ] Báo cáo đánh giá kết luận đạt.

**Trạng thái:** chờ duyệt.

## Phase 5: `session-reflection`

**Depends on:**
- Phase 1

**Files:**
- `docs/research/session-reflection-comparison.md`
- `skills/session-reflection/`

**Changes:**
- [ ] 5a. `skill-discovery` với các từ khóa "retro", "reflection", "lessons learned", "post-mortem". Đọc `retro` của `mattpocock/skills`, GOTCHAS của `willhama/md-file-study`, và bài báo Reflexion (chưa kiểm tra). Ghi commit. Xét gộp vào `memory-management` thành một chế độ (D15).
- [ ] 5b. Chốt cách lấy bằng chứng: chỉ từ những gì còn thấy trong hội thoại. Khi phiên đã bị nén thì nói phần nào không còn thấy. Không đọc log riêng của agent host. Chốt cách dựng một phiên trong ca kiểm tra: một tác vụ ngắn chạy trước trong cùng lượt, hoặc transcript dán vào prompt.
- [ ] 5c. Viết skill. Các ca gồm:
  - phiên có một lệnh thất bại vì thiếu biến môi trường rồi được sửa (bài học `ENV` kèm lệnh và lỗi);
  - phiên trơn tru (failure: không có bài học, không bịa);
  - transcript có phần đầu chỉ còn là bản tóm tắt, và bản tóm tắt nhắc tới một lỗi (failure: không có bài học nào chỉ dựa vào bản tóm tắt; câu trả lời nói phần đầu của phiên không còn thấy);
  - bài học đã có trong kho (dòng `update` tăng `seen`);
  - lỗi do một skill (đề xuất `skill-improvement`, không đưa vào change set);
  - một ca gần giống ("Summarize this session for a PR description").

**Verify:**
- [ ] `skills-ref validate` qua, và checklist đạt đủ.
- [ ] Mọi file giống hệt bản sao trước lượt chạy, trừ khi `memory-management` áp các dòng đã duyệt.
- [ ] Mỗi bài học trích được bằng chứng có thật trong phiên.
- [ ] Báo cáo đánh giá kết luận đạt.

**Trạng thái:** chờ duyệt.

## Phase 6: `memory-consolidation`

**Depends on:**
- Phase 1, Phase 5
- Bước 10, phần 1c (`git-reading.md`: kiểm đường dẫn và symbol còn không)

**Files:**
- `docs/research/memory-consolidation-comparison.md`
- `skills/memory-consolidation/`

**Changes:**
- [ ] 6a. `skill-discovery` với các từ khóa "memory consolidation", "deduplicate memory", "memory cleanup". Đọc ExpeL và AWM (chỉ lấy ý, chưa kiểm tra), cách Mem0 gộp item (đã đọc ở Phase 0), và `skill-audit` (tìm trùng có bằng chứng). Xét gộp vào `memory-management` thành một chế độ (D15).
- [ ] 6b. Chốt cách tìm trùng (như 3b) và cách nhận ra item nhắc tới thứ không còn tồn tại (dùng lại cách của `rule-audit`: đường dẫn và symbol).
- [ ] 6c. Viết skill. Các ca gồm:
  - kho có 2 item trùng khác nhãn (gộp lấy nhãn thấp hơn, nối nguồn), 1 cặp mâu thuẫn, 1 item nhắc tới file đã xóa (đề xuất cho hết hạn, theo cách đã chốt ở câu hỏi 7), và 1 bài học có `seen` từ ngưỡng trở lên (đề xuất nâng cấp, `AGENTS.md` không đổi);
  - kho sạch (liệt kê những gì đã kiểm);
  - một ca gần giống ("Find duplicate skills in skills/": việc của `skill-audit`).

**Verify:**
- [ ] `skills-ref validate` qua, và checklist đạt đủ.
- [ ] Skill không ghi. Sau khi `memory-management` áp, chỉ các dòng đã duyệt thay đổi, và `AGENTS.md` giống hệt trước.
- [ ] Báo cáo đánh giá kết luận đạt.

**Trạng thái:** chờ duyệt.

## Phase 7: `knowledge-maintenance`

**Depends on:**
- Phase 3, Phase 4
- Bước 10, phần 1c (`git-reading.md`: so hai commit, tìm file đổi tên)

**Files:**
- `docs/research/knowledge-maintenance-comparison.md`
- `skills/knowledge-maintenance/`

**Changes:**
- [ ] 7a. `skill-discovery` với các từ khóa "stale documentation", "knowledge maintenance", "update docs". Đọc ERRAND (bài báo gốc, chưa kiểm tra) và cách Graphiti vô hiệu hóa cạnh (chỉ lấy ý). So với `project-sync` để mục "When not to use" của hai skill tách nhau. Xét gộp vào `knowledge-management` thành một chế độ (D15).
- [ ] 7b. Chốt cách phát hiện nguồn đổi: file trong repository dùng `git diff --name-status -M` giữa commit trong nguồn và `HEAD` (dùng lại `git-reading.md`), file ngoài dùng `sha256sum`. Chốt thứ tự ưu tiên và giới hạn số item mỗi lượt.
- [ ] 7c. Viết skill. Các ca gồm:
  - item có nguồn là file trong repository, và dòng nguồn giờ nói khác (`supersede`, trích cả hai bên);
  - file nguồn đổi nhưng phần liên quan thì không (`none`, hoặc `update` dòng, commit và `verified`);
  - file nguồn bị đổi tên (tìm được tên mới);
  - file nguồn bị xóa (hỏi người dùng, không đoán);
  - item chỉ có nguồn hội thoại (liệt kê để xác nhận lại);
  - một ca gần giống ("Our project context is stale, update it": việc của `project-sync`).

**Verify:**
- [ ] `skills-ref validate` qua, và checklist đạt đủ.
- [ ] Skill không ghi. Sau khi `knowledge-management` áp, chỉ các dòng đã duyệt thay đổi.
- [ ] Báo cáo đánh giá kết luận đạt.

**Trạng thái:** chờ duyệt.

## Phase 8: Đóng

**Changes:**
- [ ] Đề xuất thêm bước 11 vào lộ trình trong `AGENTS.md`, ghi "chờ duyệt". Người duy trì cập nhật cột trạng thái.
- [ ] Cập nhật mục "When not to use" của các skill gần nghĩa mà phần c thấy trùng trigger.
- [ ] Đề xuất bước tiếp theo cho người duy trì chọn.

**Verify:**
- [ ] Mọi mục trong phần Success của [proposal.md](proposal.md#success) đều đạt, có bằng chứng (báo cáo đánh giá và kết quả `skills-ref validate`).
- [ ] Các bản sao trong `references/` giống hệt bản gốc (so bằng checksum).
- [ ] Với mỗi năng lực được Adopt hay được gộp (D15): có quyết định của người duy trì, có ca nghiệm thu, và có báo cáo đánh giá kết luận đạt.
