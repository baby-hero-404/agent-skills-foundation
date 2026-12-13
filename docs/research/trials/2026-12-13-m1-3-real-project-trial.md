# Nhật ký thử nghiệm trên project thật, M1.3 (2026-12-13)

| | |
| --- | --- |
| Phục vụ | [OpenSpec m1-3-real-project-trial](../../openspecs/m1-3-real-project-trial/spec.md); [VISION](../../VISION.md) mục 6 (vòng đời, cổng kiểm định). Nối tiếp [nhật ký đợt 1](2026-12-08-trial.md). |
| Trạng thái | **Chờ duyệt.** Người duy trì cho phép agent chạy trực tiếp trên repository của project (2026-12-13). Nhật ký này **chưa qua kiểm ẩn danh** (D1): người duy trì đọc và xác nhận trước khi commit. |
| Project | Một repository riêng, ngoài repository này. Một người làm, chưa có mã. Tên, đường dẫn và nội dung chuyên ngành không ghi ở đây. |
| Việc đã làm trong project | Đọc, rồi thêm tệp mới (chưa commit): tài liệu Problem và Requirements, tài liệu kiến trúc và 5 ADR. Chỉ sửa dòng trạng thái của hai tài liệu do chính agent soạn. Không sửa tệp nào có sẵn, kể cả Vision. |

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
- **Nền repository (giai đoạn 3) và nền agent (giai đoạn 4)** của project đã có một OpenSpec riêng (khởi tạo repository), đang chờ chủ project duyệt. Chưa làm: cần chủ project duyệt OpenSpec đó trước.

## Vướng mắc

| # | Vướng mắc | Nghi nguyên nhân (D3) | Đích đề xuất |
| --- | --- | --- | --- |
| P1 | Không có skill nào hỗ trợ giai đoạn 1–2: viết Vision, Problem, Requirements, đối chiếu cổng. Người dùng tự làm bằng tay. | Chưa đủ dùng (khoảng trống của Foundation, không phải lỗi của skill) | Skill `repository-lifecycle` ([OpenSpec](../../openspecs/repository-lifecycle/proposal.md), chưa viết); người duy trì quyết có làm không |

## Giới hạn

- Chưa chạy skill nào trong project. Giai đoạn 3–4 (nền repository, nền agent) chưa bắt đầu.
- Các nhận định ở bảng cổng là của agent đọc tài liệu, người duy trì chưa xác nhận.
