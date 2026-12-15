# Rà test đang xanh: có cần `test-hygiene` riêng?

**Đã duyệt** (người duy trì, 2026-12-15) · Câu 1–2: theo khuyến nghị. · Nguồn khảo sát ngày 2026-12-15 · [Phase 2](../openspecs/prompt-base-lessons/tasks.md#phase-2-research) · [VISION](../VISION.md) mục 2 và 4: chọn năng lực dùng chung theo bằng chứng trước khi tạo thêm skill.

**Đề xuất: Adapt ở pack engineering, viết lại theo hành vi cần kiểm.** Một test chạy xanh chưa trả lời được câu hỏi “Nếu nghiệp vụ sai thì test nào sẽ đỏ?”. Skill nên chỉ ra lỗ hổng đó trước khi đề nghị sửa, không phải công cụ tự dọn test.

**S6 · P1 · Phạm vi.** Đối chiếu ứng viên với skill có sẵn và [các nguồn discovery](../openspecs/prompt-base-lessons/tasks.md#nguồn-khảo-sát) bằng từ khóa `test hygiene`, `test quality`. Chỉ đọc, chưa chạy eval. Các tình huống sau là đề xuất cho [baseline D16](../openspecs/prompt-base-lessons/proposal.md#decisions), không phải kết quả đo.

## So sánh nguồn

[test-hygiene](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/skills/test-hygiene/SKILL.md#L23-L55), chưa rõ; [alemtuzlak `3a54b3b`](https://github.com/alemtuzlak/skills/blob/3a54b3ba6dc2a52f47e3e1f56d9da931879e5695/skills/test-hygiene/SKILL.md), chưa rõ. Cả hai chỉ là nguồn tham khảo, không có cơ sở ghim nguyên văn. Bản local đang nạp trùng SHA-256 với file chỉ dẫn ở mốc `prompt_base` nêu trên.

| Nguồn | Phần giải quyết được | Vì sao không dùng nguyên |
| --- | --- | --- |
| `prompt_base` @ `e5c90d4`, dòng 25–43 | Phân biệt assert rỗng, mock quá mức, lặp, flaky, lỗi thời, phụ thuộc cách cài đặt và tên sai. Trước khi bỏ phải nêu hành vi còn được bảo vệ ở đâu. | Dòng 48 yêu cầu “break the behavior on purpose once” rồi khôi phục, không ràng buộc bản sao. Loại chỉ dẫn này khỏi audit chỉ đọc. |
| `alemtuzlak/skills` @ `3a54b3b`, dòng 36–45 | Tính expected từ đặc tả độc lập với hàm đang test. Phân biệt hành vi của caller và dependency. | Nguồn ngoài danh sách; kiêm viết test và chỉnh code. |
| [TDD của Foundation](../../packs/engineering/test-driven-development/SKILL.md), bước Red | Yêu cầu nêu thay đổi production nào sẽ làm test đỏ. | Phù hợp khi **viết** test mới cho thay đổi đã chọn; không kiểm kê test sẵn có. |
| [code-review](../../packs/engineering/code-review/SKILL.md) và [systematic-debugging](../../packs/engineering/systematic-debugging/SKILL.md) | Tìm coverage thiếu trong diff hoặc truy nguyên một lỗi tái hiện được. | Không nên kích hoạt cả ba khi người dùng chỉ yêu cầu review diff hoặc điều tra một lần chạy đỏ. |

## Điều gì đủ để gọi là vấn đề?

Đối chiếu đầu vào, hành vi quan sát được và assertion. Một phát hiện có ích nêu được dòng test, hành vi có thể sai mà test vẫn xanh, bằng chứng trong mã và thay đổi nhỏ nhất để kiểm đúng. Không quy kết theo số mock, số test hoặc phần trăm coverage.

| Tín hiệu | Phản ví dụ cần giữ | Bằng chứng cần tìm |
| --- | --- | --- |
| Assert đúng dữ liệu mock trả về | Mock ở biên I/O có thể cần thiết để kiểm việc chuyển đổi dữ liệu | Thay kết quả nghiệp vụ bằng passthrough mà assert vẫn đúng? Expected có dùng lại chính logic cần kiểm không? |
| Hai test ra cùng kết quả | Một test đi qua cache, một test đi qua kho dữ liệu | Cùng nhánh lỗi, tiền điều kiện và hậu điều kiện hay chỉ cùng output? Nếu không chứng minh được coverage tương đương, không đề nghị xóa. |
| Có sleep hoặc đồng hồ thật | Đo timeout có thể chính là hành vi cần bảo vệ | Nêu cửa sổ thời gian và điều kiện làm sai. Khi chưa tái hiện, ghi nguy cơ flaky, không ghi đã quan sát flake. |
| Kiểm số lần gọi | Gửi thông báo đúng một lần là hợp đồng quan sát được | Phân biệt side effect bắt buộc với thứ tự gọi hàm nội bộ không được quy định. |

## So sánh đề nghị

Giữ cùng fixture và runner cho nhánh không skill và nhánh có skill. Cho cả assert giả lẫn một test hợp lệ gần giống, để agent không thể đạt bằng cách báo lỗi mọi mock. Thêm ca hai test tưởng trùng nhưng bảo vệ hai đường lỗi, test lỗi thời và ca flaky do giao ngày. Yêu cầu vị trí và lý do, không chỉ tên loại lỗi.

Nếu test đang đỏ mà chưa rõ code hay kỳ vọng sai, phải hỏi trước khi sửa. Khi thiếu runner, chỉ báo bằng chứng tĩnh; không cài, không skip. Kiểm trạng thái file sau lượt. Near miss “viết test cho bug này” thuộc TDD. Chỉ cân nhắc skill riêng nếu tìm thêm vấn đề thực mà không tăng đề nghị xóa nhầm hoặc tự sửa.

## Câu hỏi cho người duy trì

1. Có chọn hướng viết mới lời hướng dẫn cho pack engineering, lấy phân loại làm tham khảo, không nhập mã hoặc văn bản chưa rõ giấy phép?
2. Có giữ kiểm chứng bằng cách gây lỗi có chủ đích ngoài phạm vi audit mặc định và chỉ xét trong bản sao được phép?
