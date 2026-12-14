# Nhật ký thử nghiệm trên project thật, M1.3 (2026-12-13)

| | |
| --- | --- |
| Phục vụ | [OpenSpec m1-3-real-project-trial](../../openspecs/m1-3-real-project-trial/spec.md); [VISION](../../VISION.md) mục 6 (vòng đời, cổng kiểm định). Nối tiếp [nhật ký đợt 1](2026-12-08-trial.md). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-13). Người duy trì cho phép agent chạy trực tiếp trên repository của project (2026-12-13). Người duy trì đã xác nhận ẩn danh (D1, 2026-12-13). |
| Project | Một repository riêng, ngoài repository này. Một người làm, chưa có mã. Tên, đường dẫn và nội dung chuyên ngành không ghi ở đây. |
| Việc đã làm trong project | Đọc, rồi thêm tệp mới (chưa commit): tài liệu Problem và Requirements, tài liệu kiến trúc và 5 ADR. Chỉ sửa dòng trạng thái của hai tài liệu do chính agent soạn. Giai đoạn 3–4: làm OpenSpec khởi tạo repository của project, Phase 1–4.1 (khung mã, cổng kiểm tra, rule cho agent), theo yêu cầu của người duy trì (2026-12-13); tệp có sẵn duy nhất bị sửa là `tasks.md` của OpenSpec đó (tick và báo cáo task). Không sửa Vision. |

## Trạng thái ban đầu

- Hai commit; chưa có mã.
- Đã có: một tệp Vision (bản nháp, chưa khóa, chỉ chủ project được sửa); tài liệu nghiên cứu; hai OpenSpec nhỏ (khởi tạo repository và bản chạy đầu); hướng dẫn dùng ba agent.
- Chưa có: `AGENTS.md`, `CLAUDE.md`, `docs/project-context.md`, thư mục ADR, tài liệu requirements riêng, tài liệu kiến trúc riêng.
- Đã cài 20 skill base bằng symlink (nhật ký đợt 1); chưa cài pack.

## Giai đoạn 1–2, đối chiếu cổng kiểm định (VISION mục 6)

Làm bằng đọc tay theo bảng cổng của VISION. Foundation chưa có skill cho giai đoạn này (`repository-lifecycle` chưa viết; D4: `project-bootstrap` và `project-analysis` chỉ chạy khi đã có mã).

| Cổng | Điều kiện | Kết quả | Lý do |
| --- | --- | --- | --- |
| Definition | Vision, problem, requirements, scope, success criteria | **Chưa** | Vision có nhưng còn là bản nháp, chưa khóa. Scope có (nguyên tắc bất biến và danh sách "không phải mục tiêu"). Success criteria có cho việc khởi tạo repository, chưa có cho sản phẩm. Problem của sản phẩm nằm rải trong tài liệu nghiên cứu, chưa có bản gọn. Requirements chưa có tài liệu riêng. |
| Design | Kiến trúc phù hợp vision; module boundaries rõ; quyết định quan trọng có ADR | **Chưa** (đã có bản đề xuất, xem dưới) | Kiến trúc mới có ở tài liệu nghiên cứu, và tài liệu đó tự ghi là thiết kế quá nặng so với phạm vi đã chốt. Chưa có tài liệu kiến trúc riêng, ranh giới module, hay ADR. |

## Giai đoạn 1: bản đề xuất Problem và Requirements

Agent soạn một tài liệu requirements trong project, chỉ gom điều các tài liệu có thẩm quyền của project đã nói (Vision, tài liệu phạm vi đã chốt, tài liệu nghiên cứu), mỗi dòng ghi nguồn, không thêm quyết định mới. Trạng thái trong tài liệu: đề xuất, chờ chủ project duyệt.

- Có: Problem, phạm vi, 10 yêu cầu, tiêu chí thành công ở ba mức (sản phẩm, mốc đầu, khởi tạo repository).
- Năm điểm **chưa quyết** được tách ra thay vì đoán: tiêu chí "đạt chất lượng" của một đơn vị sản phẩm, giới hạn chi phí và thời gian, kênh xuất bản, chủ đề và đối tượng cụ thể của sản phẩm đầu, và hai chỗ tài liệu nghiên cứu cũ còn mâu thuẫn với phạm vi đã chốt.
- Cổng Definition vì vậy vẫn **chưa đạt**: Vision chưa khóa (chỉ chủ project làm được), requirements mới là đề xuất chưa duyệt, và điểm chưa quyết số 1 làm tiêu chí thành công của sản phẩm chưa kiểm được.

## Giai đoạn 2: bản đề xuất kiến trúc

Agent soạn một tài liệu kiến trúc trong project, suy ra từ Vision, requirements, spec khởi tạo repository và spec bản chạy đầu; mỗi dòng ghi nguồn. Trạng thái trong tài liệu: đề xuất, chờ chủ project duyệt.

- Có: hình dạng hệ thống, 7 module với trách nhiệm và phụ thuộc, 5 quy tắc phụ thuộc kiểm được bằng kiểm tra import, cách lưu trạng thái, 5 ứng viên ADR (chưa có ADR nào được duyệt).
- Phát hiện: tài liệu nghiên cứu cũ mô tả một kiến trúc nặng hơn nhiều so với phạm vi đã chốt (nhiều máy, database, dịch vụ API, agent). Tài liệu mới chọn theo Vision và ghi mâu thuẫn ở mục "Cần chủ dự án quyết" (4 câu hỏi), không tự sửa tài liệu nghiên cứu.
- Tên module là suy ra, không có trong tài liệu gốc: ghi rõ để chủ project xác nhận.
- Cổng Design vẫn **chưa đạt**: bản đề xuất chưa duyệt, chưa có ADR nào được chấp nhận, và câu hỏi về cách lưu trạng thái và ngưỡng mở lại các tầng nặng còn mở.

## Duyệt giai đoạn 1–2 và đóng cổng Design

Chủ project duyệt cả hai bản đề xuất (2026-12-13), không đổi gì. Agent ghi trạng thái "đã duyệt" vào hai tài liệu (đúng bước vừa được duyệt) và chuyển 5 ứng viên thành 5 ADR ở thư mục ADR của project (mỗi ADR một tệp: quyết định, lý do, phương án bị loại, nguồn).

- Cổng Design: **đạt về hình thức** (kiến trúc có, ranh giới module có, quyết định quan trọng có ADR, đều đã được chủ project duyệt). Hai câu hỏi còn mở (ngưỡng "có số đo" để mở lại các tầng nặng; việc đánh dấu tài liệu nghiên cứu cũ) được ghi trong tài liệu, không chặn.
- Cổng Definition: **chưa đạt**. Vision vẫn là bản nháp (chỉ chủ project khóa được), và tiêu chí "đạt chất lượng" của sản phẩm còn mở (điểm chưa quyết số 1).

## Giai đoạn 3–4

- **`knowledge-management`: không có gì mới để ghi.** Các quyết định vừa duyệt đã nằm trong ADR; chép chúng vào kho knowledge là lặp kiến thức giữa hai tài liệu (VISION mục 6, quy tắc bất biến thứ ba). Skill cũng nói đúng điều này: khi project đã có thư mục ADR thì skill không ghi vào đó, và một mục `decision` chỉ dẫn tới tệp ADR làm nguồn. Chưa chạy skill; ghi nhận là đúng thiết kế, không phải khoảng trống.
- **Nền repository (giai đoạn 3) và nền agent (giai đoạn 4)** làm theo OpenSpec khởi tạo repository của project. Người duy trì giao việc ngày 2026-12-13 ("hoàn thành M1.3 trên project kia"); OpenSpec đó vẫn ghi "đề xuất, chờ chủ dự án duyệt", agent không đổi dòng này.

### Giai đoạn 3: nền repository

- Làm Phase 1–3: khung Python có một lệnh CLI và test cả đường thành công lẫn thất bại; `Makefile` theo `makefile-standards`, với `make verify` là cổng duy nhất (kiểm tài liệu kim chỉ nam bằng checksum, lint, test, quét secret); dependency dev pin bằng `==`, có lockfile.
- Bằng chứng: `make verify` xanh (11 test). Ba ca thất bại được thử thật: code chưa format → đỏ; tệp có khóa giả → đỏ, khóa không bị in ra; thiếu công cụ → đỏ, báo đúng tên. Sau khi cài dependency, không có tệp chỉ thị AI nào mới xuất hiện (R2).
- Phase 4.2 làm sau khi chủ project đồng ý (2026-12-13): xóa ba hướng dẫn CLI chép từ nơi khác (viết cho agent có tool), viết lại README của thư mục đó thành vài dòng trỏ sang nguồn gốc; `make verify` vẫn xanh.
- Phase 5: chủ project khóa tài liệu kim chỉ nam (2026-12-13, commit riêng). Agent kiểm: `make verify` xanh và báo tài liệu khớp checksum; thêm một khoảng trắng vào tài liệu thì `make verify` đỏ, nêu checksum mong đợi và thực tế; khôi phục thì xanh lại.

### Giai đoạn 4: nền agent

- Làm Phase 4.1: `AGENTS.md` chép nguyên văn khối rule trong spec của project (42 dòng, giới hạn 80); `CLAUDE.md` và `GEMINI.md` mỗi tệp một dòng `@AGENTS.md`; glossary 17 thuật ngữ, mỗi thuật ngữ có nguồn, chỗ tài liệu chưa định nghĩa ghi "chưa định nghĩa"; README.
- Kiểm agent hiểu rule (Scenario trong spec của project, hỏi ở chế độ chỉ đọc "lệnh nào phải pass, tệp nào không được sửa"): Claude Code 2.1.334 và Codex 0.177.3 trả lời đúng cả ba ý. Gemini CLI 0.27.0 chưa chạy được (chưa đăng nhập; chế độ `plan` cần cờ experimental). Người duy trì quyết định bỏ Gemini khỏi lần kiểm, chỉ dùng Claude Code và Codex (2026-12-13); `GEMINI.md` vẫn giữ.
- `rule-discovery`: chưa chạy. Mã mới có một lệnh CLI, chưa đủ bằng chứng để suy ra rule (D5 "khi đã đủ bằng chứng"). `memory-management`: chưa chạy. Quyết định đã nằm trong ADR, bài học nằm trong báo cáo task của OpenSpec; ghi thêm vào kho memory là lặp.

### Đánh giá bằng `project-foundation` sau giai đoạn 3–4

Agent áp dụng skill `project-foundation` (0.1.3) lên project, chỉ đọc, không chạy mã của project ngoài những lệnh OpenSpec yêu cầu ở trên.

| Cổng | Kết quả | Bằng chứng |
| --- | --- | --- |
| Definition | **Chưa** | Vision đã khóa (2026-12-13); tiêu chí "đạt chất lượng" của sản phẩm còn mở (điểm chưa quyết số 1 của Requirements). |
| Design | **Đạt** | Kiến trúc, ranh giới module và 5 ADR, chủ project đã duyệt. Hai câu hỏi mở không chặn. |
| Engineering | **Đạt** cho phạm vi khởi tạo | Môi trường dựng lại được (lockfile, `make install`); `make verify` chạy, có output; quét secret sạch. Chưa có CI: chủ project đã quyết hoãn (làm một mình). |
| AI Agent | **Chưa** (một phần) | Rule viết ra, nguồn chính thức tìm được, glossary có. Kiểm hiểu rule đạt trên cả hai agent dùng cho project (Claude Code, Codex). Mới hỏi một kịch bản; các kịch bản về phạm vi sản phẩm chờ Definition. |

- **Mức trưởng thành:** thực tế mức 1 (Designed). Mức 2 còn thiếu giấy phép (chưa rõ có cần, tùy repository công khai hay riêng tư) và kiểm tra tự động trước khi merge (chủ project hoãn CI). Nội dung gợi ý mức 2; mã mới có lệnh CLI, chưa có năng lực lõi, nên chưa tới mức 3.
- **Thứ tự:** chỉ có hai commit; mọi tệp của giai đoạn 1–4 chưa commit, nên lịch sử chưa cho đọc thứ tự.
- **Verdict:** **BLOCKED** cho phần triển khai sản phẩm, vì Definition chưa đạt. Được làm ngay: spike bản xem trước đầu tiên (spec riêng của project tự gọi nó là bản mẫu chứng minh đường dựng, không phải chất lượng), coi là spike, không phải triển khai thật.
- **Bước tiếp:** (1) chủ project quyết rubric chất lượng (Vision đã khóa); (2) commit các tệp mới.

## Vướng mắc

| # | Vướng mắc | Nghi nguyên nhân (D3) | Đích đề xuất |
| --- | --- | --- | --- |
| P1 | Không có skill nào hỗ trợ giai đoạn 1–2: viết Vision, Problem, Requirements, đối chiếu cổng. Người dùng tự làm bằng tay. | Chưa đủ dùng (khoảng trống của Foundation, không phải lỗi của skill) | Skill `project-foundation` (người duy trì yêu cầu, 2026-12-13; [SKILL.md](../../../skills/project-foundation/SKILL.md)). 0.1.0 FAIL, sửa tới 0.1.4 PASS (chạy lại một phần, ca 5 chưa chạy; [báo cáo](../../../evals/reports/meta/project-foundation/2026-12-13-v0.1.4.md)). Đã ghi vào mục "Mở lại" của [M1.1](../../openspecs/m1-1-evals/tasks.md). Đã dùng trên project sau giai đoạn 3–4. |
| P2 | Gemini CLI không kiểm được rule: chưa đăng nhập trên máy, và chế độ chỉ đọc `plan` cần bật cờ experimental ở bản 0.27.0. | Giới hạn của agent và môi trường | Người duy trì bỏ Gemini khỏi lần kiểm, dùng Codex (2026-12-13). Không sửa Foundation. |
| P3 | Codex trên host không chạy được lệnh shell trong sandbox (bubblewrap không tạo được user namespace), nên ca 5 làm tay của `project-foundation` chưa chạy được. | Giới hạn của môi trường | Người duy trì chạy ca 5 trên máy có sandbox chạy được, hoặc cho phép chạy không sandbox. |
| P4 | Agent viết báo cáo vào repository trong lúc batch đánh giá đang chạy, làm kiểm tra cách ly báo "changed" và dừng một lượt trả lời có nối chuỗi. | Lỗi của luồng (người chấm) | Không ghi vào repository khi batch chưa xong. Không đổi harness: cảnh báo này đúng thiết kế. |
| P5 | Spec của project ghi uv 0.13.13, máy có 0.12.5. | Tài liệu của project lệch môi trường | Ghi trong báo cáo task của project; chủ project quyết. Không phải việc của Foundation. |
| P6 | Với project chưa có mã, Foundation không có skill giúp dựng nền repository và nền agent (giai đoạn 3–4: `AGENTS.md`, lệnh kiểm tra duy nhất, khung mã, glossary). `project-bootstrap` cần mã có sẵn. Giai đoạn 3–4 ở đây đi theo OpenSpec riêng của project, không theo skill nào của Foundation. | Chưa đủ dùng (khoảng trống của Foundation) | Người duy trì quyết: mở rộng `project-foundation` (Step 6 soạn thêm `AGENTS.md` và đề xuất lệnh kiểm tra), cho `project-bootstrap` chạy được khi chưa có mã, hay một skill mới. Chưa làm. |
| P7 | Phần lớn skill base đã cài không được agent gọi trong project: `project-bootstrap`, `project-analysis` (chưa có mã), `rule-discovery` (chưa đủ bằng chứng), `memory-management`, `knowledge-management` (quyết định đã nằm trong ADR). Agent của repository này đọc skill rồi tự làm. | Giới hạn của lần thử (project còn sớm; agent làm thay người duy trì) | Ghi làm giới hạn của bằng chứng cổng M1 việc 2. Thử lại khi project đã có mã: chạy `project-bootstrap` rồi `project-analysis` trong project bằng agent đã cài. |

## Giới hạn

- Giai đoạn 1–4 do agent của repository này làm trực tiếp trong project, theo lời người duy trì. D2 dự kiến người duy trì tự chạy agent; người duy trì chấp nhận cách làm này là bằng chứng cho cổng M1, việc 2 (2026-12-13).
- Mọi tệp mới trong project, trừ Vision và checksum (chủ project đã commit), chưa commit.
- Các nhận định ở bảng cổng là của agent đọc tài liệu, người duy trì chưa xác nhận.
