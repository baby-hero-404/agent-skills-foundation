# Đề xuất: Kiểm chứng kết luận nghiên cứu và chỉ rõ kiến thức nào được giữ khi tạo skill

**Trạng thái: Đã duyệt** (người duy trì, 2026-12-18): cả bốn tệp. Ba câu hỏi đã có trả lời (người duy trì, 2026-12-18): gộp vào bước 14 của lộ trình (lúc đầu chọn bước 16, sau đổi); không chạy thêm, chỉ đánh giá đầy đủ bản mới, không có số liệu trước/sau cho bốn ca mới; công việc Python/Go chờ quy trình mới. Agent soạn ngày 2026-12-18 theo yêu cầu của người duy trì.

**Vấn đề:** Agent có thể đọc đúng số liệu nhưng kết luận sai. Khi dùng tài liệu để tạo skill, agent còn có thể bỏ sót quy tắc quan trọng mà người duyệt không biết.

**Đề xuất:** Sửa ba skill hiện có để kiểm tra bằng chứng, đọc đúng phần chứa kiến thức và giải thích những gì được giữ, sửa hoặc bỏ.

**Bạn cần quyết định:** Có duyệt việc sửa cả ba skill trong đợt này không? Ba lựa chọn về lộ trình, chi phí đánh giá và công việc Python/Go nằm ngay dưới đây. Duyệt kế hoạch không thay cho việc duyệt kết quả từng giai đoạn.

## Ba câu hỏi còn mở

Đã trả lời (người duy trì, 2026-12-18): **phương án thứ hai** cho câu 1 (gộp vào bước 14), **phương án thứ nhất** cho câu 2 (không chạy thêm) và **phương án thứ nhất** cho câu 3 (Python/Go chờ quy trình mới).

| Câu hỏi cho người duy trì | Phương án thứ nhất | Phương án thứ hai |
| --- | --- | --- |
| Xếp công việc này ở đâu trong [lộ trình](../../../AGENTS.md)? | Thêm bước 16 để theo dõi riêng cả ba skill. | Gộp vào bước 14 vì đợt cải tiến nghiên cứu trước bắt đầu từ đó. |
| Có cần số liệu trước và sau khi sửa `deep-research`? | Không chạy thêm. Chỉ đánh giá đầy đủ bản mới, không có số liệu trước/sau cho bốn ca mới. | **Trước khi sửa**, chạy thêm **8 lượt** trên bản 0.3.0: 4 ca, mỗi ca một lượt có và một lượt không có skill. Chỉ so sánh bốn ca đó. |
| Khi nào tiếp tục [công việc Python và Go](../language-skills-depth/spec.md#tasks)? | Chờ quy trình mới để áp dụng cách kiểm nguồn và đối chiếu kiến thức khi rà lại hai skill. | Tiếp tục song song. Hai skill và các ca kiểm đã được viết, nhưng chưa được đối chiếu theo quy trình mới. |

Nếu chọn so sánh, [chuẩn bị bốn ca và đo bản cũ](tasks.md#so-sánh-bản-cũ-nếu-người-duy-trì-chọn) trước khi bắt đầu sửa skill. Nếu không, viết ca cùng đợt sửa như dự kiến. Cả hai phương án chỉ đánh giá **đầy đủ** bản mới một lần.

## Người dùng sẽ thấy gì khác?

Trong [lần đánh giá ngày 2026-12-17](../../../evals/reports/general/deep-research/2026-12-17-v0.2.4-cases-7-8.md), agent báo rằng thử nghiệm đã giảm lỗi lấy hàng. Nhưng cách đếm đã thay đổi. Tính theo cách cũ, tỷ lệ lỗi vẫn nằm trong khoảng dao động của năm trước. **Kết luận phù hợp là chưa có bằng chứng cho thấy lỗi giảm rõ rệt.**

| Khi người dùng… | Rủi ro hiện tại | Kết quả mong muốn |
| --- | --- | --- |
| Nhờ `deep-research` nghiên cứu để quyết định | Nhiều bài có thể cùng chép một nguồn. Phần tóm tắt có thể khẳng định quá mức. | Biết có bao nhiêu nguồn độc lập, bằng chứng nào nói ngược lại, còn thiếu gì và vì sao dừng tìm. |
| Nhờ `skill-discovery` tìm skill phù hợp | Agent có thể kết luận thiếu tính năng sau khi chỉ đọc phần giới thiệu và mã chạy. | Thấy tệp nào thực sự chứa tính năng, đã đọc bao nhiêu tệp và phần nào chưa kiểm tra. |
| Nhờ `skill-creator` tạo hoặc mở rộng skill từ tài liệu | Một quy tắc trong tài liệu đi kèm có thể biến mất mà không ai giải thích. | Có bảng đối chiếu từng quy tắc: giữ ở đâu, sửa thế nào hoặc vì sao bỏ. Phần giữ lại có ca kiểm hoặc ghi rõ chưa có. |

## Bốn lựa chọn của người duy trì

Ngày 2026-12-18, người duy trì đã chọn bốn hướng dưới đây. Các chi tiết triển khai ở phần sau vẫn là đề xuất của agent.

1. **Viết ca kiểm cùng đợt sửa skill.** Đánh giá đầy đủ bản mới một lần, thay vì đánh giá đầy đủ cả trước và sau. Đổi lại, không biết riêng thay đổi nào tạo ra khác biệt. [Lựa chọn đo thêm bốn ca](#ba-câu-hỏi-còn-mở) chỉ thay đổi thời điểm chuẩn bị các ca đó.
2. **Chọn độ sâu theo mục đích.** Có ba mức: tìm hiểu, ra quyết định và nghiên cứu chuyên sâu. So sánh để học khác với so sánh để chọn mua; không cần một mức riêng tên là “so sánh”.
3. **Chủ động tìm bằng chứng ngược chiều và tìm thêm khi còn thiếu.** Kiểm tra bằng kho tài liệu hư cấu trên máy để lần chạy sau có cùng nguồn, thay vì phụ thuộc kết quả web thay đổi từng ngày.
4. **Cho xem bảng giữ, sửa và bỏ ngay trong tin nhắn xin duyệt.** Chỉ lưu khi người dùng chỉ định nơi lưu. Trong Foundation, từng đề xuất phát triển skill sẽ yêu cầu lưu cạnh tài liệu nghiên cứu tương ứng.

## Phần agent đề xuất thêm

### Kiểm chứng đến đâu và khi nào dừng?

- **Tổng quan:** chỉ báo số tài liệu đã đọc. Khi cần ra quyết định hoặc nghiên cứu chuyên sâu, báo thêm số nguồn gốc độc lập đã xác minh. Ba bài dẫn cùng một nghiên cứu không phải ba lần xác nhận.
- **Mọi mức:** chỉ trích dẫn những nguồn đã mở. Nếu biết một nhận định chỉ là lời dẫn lại chưa kiểm chứng, ghi rõ cạnh nhận định, không dùng nó để kết luận.
- **Khi ra quyết định hoặc nghiên cứu chuyên sâu:** tìm bổ sung tối đa hai vòng sau lượt đầu. Muốn tìm tiếp phải xin phép. Dừng sớm khi đủ bằng chứng, không có dữ kiện mới, đã chạm giới hạn hoặc cần quyền truy cập, dữ liệu hay thực nghiệm chưa có.
- **Trước khi gửi:** đối chiếu từng câu tóm tắt với kết quả và giới hạn đo. [Các trường hợp phải dừng và hỏi](design.md#khi-nào-phải-dừng-và-hỏi) bao gồm cả việc đọc dữ liệu nhạy cảm, tác động bên ngoài nơi làm việc và ghi đè báo cáo.

### Chi phí và giới hạn cần chấp nhận

| Rủi ro | Cách hạn chế | Điều vẫn chưa biết |
| --- | --- | --- |
| Câu hỏi đơn giản tốn thêm thời gian và token | Chỉ tải tài liệu bổ sung khi cần. Kiểm tra nhật ký xem lượt hỏi tổng quan có mở chúng không. | Hướng dẫn chính vẫn dài hơn. Không có số token của 0.2.3 để so sánh. |
| Agent chọn sai độ sâu | Nêu mức và lý do ngay trong kế hoạch để người dùng sửa. Nhiều mục đích thì chọn mức sâu nhất cần thiết. | Nếu người dùng chỉ nói “cứ làm” mà không có thêm dấu hiệu, [mặc định tổng quan](specs.md#cùng-là-so-sánh-khi-nào-cần-nghiên-cứu-sâu-hơn) có thể chưa đủ. |
| Tìm trong kho trên máy khác với tìm trên web | Giữ một ca dùng web thật. Các ca mới kiểm việc tìm thêm và xử lý bằng chứng. | Tìm theo từ khóa không có xếp hạng như trên web, nên chưa chứng minh được chất lượng truy vấn web. |
| Gộp nhiều thay đổi và nhiều tiêu chí | Khi trượt, dùng `skill-improvement` để phân tích từng tiêu chí. Giới hạn ca tạo skill nhiều lượt ở một nguồn và bốn tài liệu đi kèm. | Một lần đánh giá không tách được tác động từng thay đổi; ca tạo skill vẫn có thể tốn nhiều token. |

### Khi chọn hoặc tạo skill, bạn kiểm tra được gì?

- Khi tìm skill, xem [tên các tệp chưa đọc](specs.md#có-thể-kết-luận-một-skill-thiếu-tính-năng-khi-nào) ngay dưới bảng so sánh. “Chưa kiểm tra” không có nghĩa là “không có tính năng”.
- Khi cần một bản mới từ tài liệu của bên khác, agent giữ nguyên bản nguồn và [xin phép ghi riêng cho bản mới](specs.md#khi-nào-được-ghi). Chỉ cung cấp đường dẫn không có nghĩa là cho phép ghi.

## Khi nào có thể coi là đạt?

- Người duy trì chạy toàn bộ ca của ba phiên bản mới, cả khi có và không có skill. Cả ba báo cáo phải kết luận **PASS** và không ca nào từng đạt ở báo cáo gần nhất bị trượt.
- Với từng ca mới, chỉ ra tiêu chí nào đạt khi có skill nhưng không đạt khi thiếu skill. Nếu hai nhánh giống nhau, xem lại khả năng phân biệt của ca. Nếu chỉ nhánh không có skill đạt một tiêu chí, điều tra phần bị kém đi. Không dùng thay đổi câu chữ hay độ dài làm bằng chứng cải thiện.
- Đọc báo cáo để quyết định hoặc nghiên cứu chuyên sâu, người đọc chỉ ra được nguồn độc lập, bằng chứng ngược chiều, chủ đề chưa kiểm và lý do dừng. Chỉ mức chuyên sâu cần bảng liệt kê từng chủ đề.

Xem [các tình huống cần kiểm](specs.md), [cách xây và các phương án đã cân nhắc](design.md) hoặc [việc cần duyệt ở từng giai đoạn](tasks.md).

## Những việc không làm trong đợt này

- Không nghiên cứu lại Python, Go hay các skill khác có dấu hiệu thiếu chiều sâu. Việc nghiên cứu lại cần đề xuất riêng sau báo cáo `deep-research` 0.4.0. Việc chuyển phần còn lại của `ux-ui-platforms` vào `ux-ui-design-review` cũng để đợt sau, dùng bảng đối chiếu mới.
- Không ghi toàn bộ truy vấn để phát lại quá trình tìm kiếm vì chưa có ca đo. Chưa tách riêng ba tài liệu `technical-research.md`, `research-depth.md` và `quantitative-evidence.md`.
- Không biến `deep-research` thành công cụ chỉ phục vụ phát triển skill. Nó vẫn thuộc `packs/general`. Không sửa `evidence-evaluation`.

## Chi tiết để tra cứu

### Căn cứ và giới hạn của đánh giá

Ngày 2026-12-18, người duy trì gửi bản đánh giá tĩnh `deep-research` 0.3.0 trong hội thoại, không lưu thành tệp. Agent đã đối chiếu với các nguồn dưới đây.

- [Bản 0.2.3](../../../evals/reports/general/deep-research/2026-12-12-v0.2.3-full.md) đạt theo tiêu chí cũ: ca 1 chấp nhận URL xuất hiện trong kết quả tìm kiếm. Không có báo cáo chạy lại 0.2.3 trên bộ ca mới như kế hoạch trước yêu cầu. [Bản 0.2.4](../../../evals/reports/general/deep-research/2026-12-17-v0.2.4-cases-7-8.md) trượt cả ca 7 và 8. Ở ca 7, agent đọc được thay đổi cách đếm nhưng vẫn kết luận sai khi tổng hợp.
- Khi đối chiếu, [bản 0.3.0](../../../packs/general/deep-research/SKILL.md) đã được đưa vào vùng chờ commit, chưa commit và chưa đánh giá. Bước 5 vẫn chấp nhận URL chỉ thấy trong kết quả tìm kiếm, khác tiêu chí 2 của [ca 1](../../../evals/cases/general/deep-research/cases.md). Quy trình đặt 3–5 câu hỏi con, nhắm tới 3–5 nguồn khi tìm mở, chưa yêu cầu kiểm chủ đề bỏ sót, tìm phản chứng hay tìm tiếp sau khi ghi nhận khoảng trống.
- [Bước đọc ứng viên](../../../skills/skill-discovery/SKILL.md) chỉ yêu cầu đọc `SKILL.md`, giấy phép và `scripts/`. [Quy trình tạo skill](../../../skills/skill-creator/SKILL.md) chưa đối chiếu từng phần kiến thức. [Nghiên cứu Python và Go](../../research/replacement-matrix.md) nhằm chọn nguồn để dùng nguyên hoặc điều chỉnh, không phải khảo sát chuyên môn. Chưa có bằng chứng `deep-research` đã được dùng, nên không thể quy việc thiếu kiến thức cho riêng skill này.

### Điều gì thay đổi so với kế hoạch trước?

[Kế hoạch mở rộng deep-research](../deep-research-extend/spec.md#decisions) yêu cầu đo bản cũ rồi mới sửa. Đề xuất này bỏ yêu cầu bắt buộc đó, giống [cách làm với Python và Go](../language-skills-depth/spec.md). Người duy trì vẫn có thể chọn đo riêng bốn ca mới trước khi sửa. Vẫn mở rộng thay vì viết lại, giữ cách kiểm bằng nguồn cục bộ, dùng lại phương pháp kiểm nguồn độc lập và không dùng điểm cảm tính của bản đánh giá làm bằng chứng.

Đợt này triển khai việc chọn độ sâu, kiểm nguồn độc lập và chỉ dẫn nguồn đã mở. Ba việc từng hoãn là tìm bổ sung, quy định khi dừng và ghi chiến lược tìm để lặp lại. Hai việc đầu có quy trình cụ thể; với việc thứ ba, bản nháp yêu cầu ghi khoảng trống và lý do dừng, **không** yêu cầu nhật ký đầy đủ để tái hiện từng truy vấn.

### Chỉ mục quyết định của đề xuất này

Các mã sau chỉ để tra cứu, không dùng chung với mã của kế hoạch trước. Bốn dòng đầu là lựa chọn của người duy trì; các dòng còn lại là đề xuất của agent.

| Nội dung | Lý do hoặc phương án không chọn | Mã |
| --- | --- | --- |
| Viết ca và sửa cùng đợt, không bắt buộc đo bản cũ | Tránh hai vòng đánh giá đầy đủ. Nếu người duy trì chọn so sánh, chuẩn bị riêng bốn ca mới trước khi sửa. | D1 |
| Ba mức theo mục đích | Hai mức cũ chưa kiểm độ bao phủ. Tách so sánh thành mức thứ tư sẽ lặp bước kiểm. | D2 |
| Tìm bổ sung và tìm phản chứng ngay trong đợt này | Kho nguồn cố định cho phép kiểm lặp lại, không cần hoãn hoặc chỉ chấm trên web. | D3 |
| Đưa bảng đối chiếu vào tin xin duyệt | Không trộn với ca kiểm và không buộc mọi dự án dùng thư mục nghiên cứu của Foundation. | D4 |

| Thiết kế nghiên cứu | Lý do hoặc phương án không chọn | Mã |
| --- | --- | --- |
| Hai tài liệu riêng: chọn nguồn và kiểm độ bao phủ | Ba tài liệu còn lại chưa có nội dung được kiểm và ca đo. Giữ phần phương pháp đo ngắn trong `SKILL.md`. | D5 |
| Có quy tắc kiểm nguồn độc lập ngay trong skill | Khi có [evidence-evaluation](../../../packs/general/evidence-evaluation/SKILL.md), tham khảo bước 4. Không sao chép cả bước hoặc bắt buộc cài thêm skill. | D6 |
| Giới hạn vòng tìm và giải thích lý do dừng | Tránh tìm vô hạn hoặc dừng chỉ vì đã đủ số nguồn. | D7 |
| Kiểm lại phần tóm tắt | Xử lý lỗi ở ca 7 mà không phải mở lại mọi trang một lượt nữa. | D8 |

| Phiên bản và kiểm thử | Lý do hoặc phương án không chọn | Mã |
| --- | --- | --- |
| `deep-research` 0.3.0 → 0.4.0, `skill-discovery` 0.4.2 → 0.5.0, `skill-creator` 0.6.0 → 0.7.0 | Cả ba thêm hành vi. Giữ phần sửa cho ca 7–8 đang chờ commit, nhưng không dùng lại số 0.3.0 đã ghi là chưa chấm. | D9 |
| Gộp ca, vẫn chấm từng tiêu chí | Giảm số lượt so với tám ca nghiên cứu riêng. [Thiết kế ca mới](design.md#ca-eval-mới) ghi cách gộp, ca chuyển sang kiểm việc chọn skill và ca riêng cho việc tạo skill. | D10 |
| Dùng tên, số liệu và tài liệu hư cấu | Kiểm khả năng áp dụng vào tình huống mới như các ca 5–8, không phụ thuộc nội dung Python/Go đang thay đổi. | D11 |
| Bổ sung điều kiện dừng và kiểm tệp trước khi lưu | Bổ sung [các mục còn thiếu](../working-principles/tasks.md) và kiểm từng điều kiện an toàn theo [mẫu tạo skill](../../../skills/skill-creator/assets/SKILL.template.md#when-to-stop-and-ask). | D12 |

### Phạm vi và mục tiêu dự án

Bộ đề xuất có quy mô lớn vì sửa ba skill, đổi định dạng báo cáo dùng chung, thêm dữ liệu kiểm thử và thay một quyết định trong kế hoạch trước. Việc chọn bước 14 trong lộ trình sẽ nối tiếp [quy trình cải tiến và đánh giá skill](../prompt-base-lessons/proposal.md#decisions) của bước đó (D16 và D25).

Phục vụ [VISION](../../VISION.md) mục 2 (nghiên cứu dùng chung), mục 4 và 4.1 (hai skill ưu tiên tìm và tạo skill; ưu tiên dùng lại, giải thích vì sao nguồn có sẵn không đạt trước khi tự xây), mục 5 (nghiên cứu chuyên sâu) và mục 6 (kiểm chứng giả định sớm, duy trì phản hồi từ kết quả).
