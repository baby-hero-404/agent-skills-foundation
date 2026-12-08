# Do Smart Things: nguyên lý chọn việc để làm

Hướng dẫn này phục vụ [VISION §5](../VISION.md): "Hạn chế context overhead, duplication và over-engineering" và "Chuẩn hóa quá trình discover, create, evaluate, improve, compose và maintain skills". Nó không thêm quy tắc mới vào [AGENTS.md](../../AGENTS.md); nó giúp người duy trì và agent chọn việc đáng làm. **Trạng thái: chờ duyệt.**

**Thước đo thành công:** số lần agent làm đúng một việc khó mà người dùng không phải nhắc lại. Không phải số lượng `SKILL.md`.

## Tình huống và việc nên làm

| Tình huống | Việc nên làm |
| --- | --- |
| Agent mắc cùng một lỗi nhiều lần | Giữ lại prompt, trạng thái ban đầu và lỗi quan sát được. Viết ca tái hiện trước khi viết skill. Không có cách nhận ra agent đã làm tốt hơn thì chưa biết mình đang sửa gì. |
| Muốn tạo skill mới | Thử theo thứ tự Adopt → Configure → Extend → Create ([VISION §4](../VISION.md)). Skill có sẵn làm đúng việc thì dùng. Thiếu dữ liệu hoặc sở thích riêng thì thêm ở extension, không sửa base. |
| Không biết đặt chỉ dẫn ở đâu | Skill chứa cách làm tái sử dụng. Quy tắc của project chứa ràng buộc luôn áp dụng trong repository. Extension chứa kiến thức và sở thích riêng. Adapter chỉ lo agent tìm và nạp đúng nội dung. |
| Agent hay sai ở bước cần kết quả chính xác | Giao bước đó cho script: hash, parse, so sánh, ghi file có thứ tự (B7). Để agent xử lý phần cần phán đoán: chọn cách làm, diễn giải bằng chứng, xin phép trước khi ghi. |
| Skill chạy được nhưng hay kích hoạt nhầm | Sửa description trước khi thêm hướng dẫn vào thân skill. Dùng một ca nên kích hoạt, một ca gần giống nhưng không nên kích hoạt, và một ca lỗi hoặc biên có hậu quả. Giữ chi tiết ít dùng trong `references/`. |
| Muốn tuyên bố "skill tốt hơn" | Tách ba câu hỏi, và không lấy kết quả của câu trước để trả lời câu sau. Đúng format? → `skills-ref validate`. Agent thật có tự tìm và nạp được? → smoke test. Có làm tốt hơn khi không dùng skill? → chạy cùng ca ở hai nhánh, giữ trace ([guide đánh giá](skill-evaluation.md)). |

## Áp dụng vào repository này

- **Ưu tiên vòng phản hồi hơn mở rộng catalog.** Ca thật → eval → sửa → chạy lại, cho các meta-skill đã có. Chọn một lỗi từ báo cáo hiện có, tái hiện trong fixture sạch, rồi sửa đúng điểm gây lỗi. Việc đó vừa cải thiện một skill, vừa kiểm tra xem quy trình cải thiện skill của Foundation có dùng được không.
- **Cross-agent Adapters: kiểm chứng bằng một lát cắt nhỏ trước khi nhân rộng.** Khảo sát cả bốn agent, nhưng thử thiết kế với một agent, một skill đã có `references/` và script, và một `AGENTS.md` của project. Phiên sạch phải tự tìm skill, áp dụng quy tắc và chạy được script. Khi gỡ, file của người dùng phải còn nguyên. Chỉ viết installer nếu cách native hoặc tài liệu cài tay không đáp ứng được các ràng buộc của [OpenSpec](../openspecs/cross-agent-adapters/proposal.md).

## Câu hỏi cho mỗi lần duyệt

> Việc này giảm lỗi nào, bằng chứng ở đâu, và ta có thể bỏ bớt phần nào mà kết quả vẫn giữ nguyên?

Một đề xuất không trả lời được câu thứ nhất và câu thứ hai thì chưa nên làm. Câu thứ ba dành cho thứ đã làm xong: nếu bỏ một phần mà kết quả đo được không đổi, phần đó là thừa.
