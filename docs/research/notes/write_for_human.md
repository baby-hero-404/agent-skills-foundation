# Báo Cáo Chuyên Sâu: Thiết Kế Và Triển Khai Agent Skill "Write for Human" Dựa Trên Lý Thuyết Tải Nhận Thức

Trong kỷ nguyên phát triển phần mềm có sự tham gia sâu của các trợ lý trí tuệ nhân tạo (AI Coding Agents), một nghịch lý mới đang xuất hiện tại các tổ chức công nghệ: tốc độ sinh mã nguồn và tài liệu đặc tả của máy tính tăng theo cấp số nhân, nhưng năng lực thẩm định, phê duyệt và chịu trách nhiệm chiến lược của con người vẫn bị giới hạn bởi sinh học nhận thức. Để giải quyết điểm nghẽn này, việc đóng gói Lý thuyết Tải nhận thức (Cognitive Load Theory) và phương pháp luận "Write for Human" thành một Agent Skill chuẩn hóa mang tính mô-đun trở thành một bước đi kiến trúc thiết yếu. Báo cáo này phân tích nền tảng khoa học, hệ thống khung phương pháp luận, mô hình đặc tả thúc đẩy quyết định, và thiết kế kỹ thuật hoàn chỉnh để xây dựng, kiểm toán và triển khai kỹ năng write-for-human trong hệ sinh thái agentskills.io và skills.sh.

## 1. Bối Cảnh Chiến Lược: Xung Đột Giữa "Write for Agent" Và "Write for Human"

Sự bùng nổ của các mô hình ngôn ngữ lớn (LLM) cùng các hệ thống tác tử tự vận hành đã định hình trường phái "Write for Agent" — tập trung vào việc kiến tạo ngữ cảnh tối ưu, tường minh hóa toàn bộ dữ liệu đầu vào và cung cấp các chỉ dẫn chi tiết để tối đa hóa độ chính xác khi máy tính thực thi. Tuy nhiên, trong quản trị kỹ thuật và kiến trúc phần mềm, con người vẫn là chủ thể phê duyệt cuối cùng đối với các thay đổi hạ tầng, ngân sách và rủi ro hệ thống. Khi các bản đặc tả được viết theo phong cách dàn trải hoặc nhồi nhét chi tiết máy móc, người kiểm duyệt rơi vào trạng thái quá tải thông tin, dẫn đến chậm trễ phê duyệt hoặc bỏ sót rủi ro nghiêm trọng.

### 1.1. Giới Hạn Sinh Học Của Bộ Nhớ Làm Việc Con Người

Khác với các mô hình ngôn ngữ lớn có thể duy trì cửa sổ ngữ cảnh lên đến hàng trăm nghìn hoặc hàng triệu token, kiến trúc nhận thức của con người vận hành qua ba tầng trí nhớ riêng biệt: trí nhớ cảm giác (sensory memory), bộ nhớ làm việc (working memory) và trí nhớ dài hạn (long-term memory). Theo tài liệu hướng dẫn của Medical College of Wisconsin và phân tích tổng hợp từ The Decision Lab, trí nhớ cảm giác lọc bỏ phần lớn kích thích môi trường và chỉ chuyển những thông tin chọn lọc vào bộ nhớ làm việc.

Điểm nghẽn cốt lõi nằm ở dung lượng cực kỳ hạn chế của bộ nhớ làm việc. Nghiên cứu kinh điển năm 1956 của George Miller xác định con người chỉ có thể giữ đồng thời từ 5 đến 9 đơn vị thông tin (chunks) trong trí nhớ ngắn hạn, trong khi tái phân tích của Nelson Cowan (2001, 2010) chỉ ra giới hạn thực tế chỉ vào khoảng 4 chunks thông tin mới tại một thời điểm. Khi lượng thông tin vượt quá ngưỡng này, thông tin mới không thể được tiếp thu hoặc đẩy thông tin cũ ra khỏi bộ nhớ. Ngược lại, trí nhớ dài hạn lưu trữ tri thức dưới dạng các lược đồ nhận thức (schemas) với dung lượng gần như không giới hạn; khi một lược đồ được tự động hóa qua thực hành, toàn bộ cấu trúc phức tạp đó chỉ chiếm đúng một "chunk" trong bộ nhớ làm việc.

### 1.2. Ba Thành Phần Của Tải Nhận Thức Và Cơ Chế Triệt Tiêu

Nền tảng lý luận của kỹ năng "Write for Human" bắt nguồn từ Lý thuyết Tải nhận thức (Cognitive Load Theory - CLT) do nhà tâm lý học giáo dục John Sweller đề xuất từ năm 1988 và hoàn thiện cùng các cộng sự như Chandler, Paas và van Merriënboer. Tổng tải nhận thức được cấu thành từ ba thành phần cộng gộp:

* Tải nội tại (Intrinsic Cognitive Load): Phản ánh độ phức tạp tự nhiên của bài toán kỹ thuật (chẳng hạn sự tương tác giữa nhiều ràng buộc phi chức năng) và phụ thuộc vào trình độ tri thức nền của người đọc. Tải này không thể bị xóa bỏ hoàn toàn mà cần được điều tiết thông qua phân tầng thông tin.
* Tải ngoại vi (Extraneous Cognitive Load): Phát sinh trực tiếp từ cách thức trình bày tài liệu kém hiệu quả, như văn bản dòng chảy kéo dài, thuật ngữ thiếu nhất quán, hoặc thiếu nhãn phân loại. Theo Sweller (2010) và Clark & Kimmons (2023), đây là loại tải gây hại cần phải triệt tiêu tối đa để giải phóng bộ nhớ làm việc.
* Tải liên quan (Germane Cognitive Load): Đại diện cho nỗ lực nhận thức hữu ích giúp kết nối thông tin mới với các lược đồ tư duy có sẵn trong trí nhớ dài hạn, từ đó hỗ trợ hiểu sâu và ra quyết định chính xác.

Một nguyên nhân phổ biến làm bùng phát tải ngoại vi trong tài liệu kỹ thuật là hiệu ứng phân tách chú ý (Split-Attention Effect) được Chandler và Sweller chứng minh qua thực nghiệm năm 1991 và 1992. Khi sơ đồ kiến trúc và đoạn văn giải thích bị tách rời ở hai vị trí khác nhau, người đọc buộc phải dịch chuyển ánh mắt và tự tích hợp thông tin trong đầu trước khi bắt đầu đánh giá logic. Ngược lại, dựa trên giả định kênh kép (Dual-Channel) của Mayer và Moreno (2003), việc kết hợp hài hòa thông tin thị giác và ngôn ngữ (dual-coding) bằng cách nhúng trực tiếp nhãn chú thích vào sơ đồ giúp mở rộng khả năng xử lý của bộ nhớ làm việc. Bảng dưới đây tổng hợp nguyên nhân gây quá tải và cơ chế xử lý mà kỹ năng write-for-human phải thực thi.

| Loại Tải Nhận Thức | Nguyên Nhân Gây Quá Tải Trong Đặc Tả Kỹ Thuật | Cơ Chế Triệt Tiêu Của Kỹ Năng "Write for Human" |
| --- | --- | --- |
| Tải nội tại (Intrinsic) | Độ phức tạp tự nhiên của thuật toán, nhiều ràng buộc phi chức năng chồng chéo | Phân tầng thông tin và áp dụng cơ chế Tiết lộ Tiệm tiến (Progressive Disclosure) |
| Tải ngoại vi (Extraneous) | Đoạn văn xuôi quá dài, thuật ngữ không thống nhất, thiếu nhãn, sơ đồ tách rời chữ | Định dạng khối thông tin chuẩn hóa (Information Mapping), tích hợp nhãn trực tiếp vào sơ đồ |
| Tải liên quan (Germane) | Người đọc khó kết nối giải pháp mới với kiến trúc hiện tại và bối cảnh kinh doanh | Áp dụng cấu trúc Kim tự tháp Minto (SCQA) và công khai ma trận đánh đổi rủi ro |

### 1.3. Đối Sánh Chiến Lược: "Write for Human" vs. "Write for Agent" Và Mô Hình Tài Liệu Kép

Việc thiết kế một Agent Skill hướng con người không đồng nghĩa với việc phủ nhận giá trị của dữ liệu cấu trúc dành cho máy móc. Thay vào đó, phân tích đối sánh cho thấy hai chiến lược này giải quyết hai bài toán tối ưu hóa hoàn toàn khác nhau, đồng thời hội tụ tại các nguyên tắc nền tảng của kiến trúc thông tin như phân cấp tiêu đề rõ ràng, đoạn văn đơn chức năng và tính nhất quán thuật ngữ.

Trong thực tiễn kỹ nghệ hiện đại, xu hướng chủ đạo là xây dựng mô hình tài liệu kép (Dual-Purpose Documentation). Ở mô hình này, tầng trên đóng vai trò lớp giao diện phê duyệt ("Write for Human") với khung SCQA, tóm tắt ADR và biểu đồ C4 để hội đồng kiến trúc thẩm định trong vài phút; trong khi tầng dưới hoặc tệp đính kèm đóng vai trò lớp thực thi ("Write for Agent") chứa đặc tả OpenAPI, JSON Schema và các điều kiện biên để đại lý AI tự động sinh mã và kiểm thử. Bảng dưới đây đối chiếu chi tiết hai chiến lược này.

| Thông Số Đối Sánh | Chiến Lược "Write for Human" | Chiến Lược "Write for Agent" |
| --- | --- | --- |
| Đối tượng tiêu thụ | Bộ nhớ làm việc con người (giới hạn 5–9 chunks, thực tế khoảng 4 chunks) | Cửa sổ ngữ cảnh LLM (Context Window của đại lý AI) |
| Chiến lược tổ chức | Answer-First, thu gọn văn bản, ẩn chi tiết sâu (Progressive Disclosure) | Tường minh hóa toàn bộ bối cảnh, cung cấp dữ liệu thô và cấu trúc chi tiết |
| Biểu diễn dữ liệu | Đồ họa tích hợp (C4 Diagrams), bảng so sánh tổng hợp | Văn bản có cấu trúc chặt (Markdown, JSON Schema, XML, Pseudo-code) |
| Trọng tâm nội dung | Đánh đổi rủi ro (Trade-offs), lý do chọn hoặc từ bỏ phương án | Điều kiện ranh giới (Edge cases), định dạng đầu vào/ra, công cụ khả dụng |
| Kiến trúc hội tụ | Tầng hiển thị phê duyệt (Executive / Architect layer) | Tầng thực thi chi tiết (Implementation / Context layer) |

Để chuyển hóa nền tảng nhận thức này thành hành vi nhất quán cho AI, phần tiếp theo sẽ hệ thống hóa ba khung phương pháp luận cốt lõi cần được mã hóa trực tiếp vào bộ quy tắc của kỹ năng.

## 2. Hệ Thống Phương Pháp Luận Cốt Lõi Được Mã Hóa Vào Skill

Để kỹ năng write-for-human hoạt động như một bộ lọc kiến trúc thông tin đáng tin cậy thay vì chỉ tóm tắt văn bản cảm tính, phần hướng dẫn của skill cần mã hóa ba khung phương pháp luận đã được kiểm chứng trong tư vấn quản trị và truyền thông kỹ thuật.

### 2.1. Nguyên Lý Kim Tự Tháp Minto Và Khung SCQA (Answer-First)

Được Barbara Minto phát triển tại McKinsey & Company, Nguyên lý Kim tự tháp Minto (The Minto Pyramid Principle) giải quyết xung đột giữa cách con người tư duy (từ dưới lên: thu thập dữ liệu rồi mới rút ra kết luận) và cách lãnh đạo tiếp nhận (từ trên xuống: nghe khuyến nghị trước rồi mới kiểm tra lập luận). Theo tài liệu học thuật của Đại học Monash và hướng dẫn từ Hacking the Case Interview, phương pháp viết truyền thống đẩy kết luận xuống cuối bài tạo ra gánh nặng ghi nhớ không cần thiết cho người phê duyệt.

Kỹ năng write-for-human buộc AI đảo ngược luồng trình bày theo cấu trúc Answer-First:

* Khung mở đầu SCQA: Thiết lập bối cảnh đồng thuận trong tối đa bốn câu ngắn gồm Situation (bối cảnh không tranh cãi), Complication (biến cố tạo ra vấn đề), Question (câu hỏi quyết định bắt buộc) và Answer (tư tưởng chủ đạo nằm ở đỉnh kim tự tháp).
* Cấu trúc 3 tầng và nguyên tắc MECE: Dưới câu trả lời chủ đạo là 2 đến 4 luận điểm hỗ trợ (ưu tiên Quy tắc số 3) tuân thủ nguyên tắc MECE (Mutually Exclusive, Collectively Exhaustive — không trùng lặp, không bỏ sót), và tầng đáy là dữ liệu thực nghiệm chứng minh cho từng luận điểm.
* Ba quy tắc logic kiểm chứng: Mọi nhóm ý tưởng do AI tạo ra phải vượt qua ba bài kiểm tra: Quy tắc Tóm tắt (ý cấp trên phải khái quát đúng các ý bên dưới), Quy tắc Đồng loại (các ý trong cùng nhóm phải cùng bản chất, ví dụ không trộn lẫn nguyên nhân và hành động), và Quy tắc Trình tự (sắp xếp theo đúng một trong bốn trật tự: Diễn dịch theo chuỗi tiền đề–kết luận, Thời gian theo tiến trình sự kiện, Cấu trúc theo các phần tự nhiên của một tổng thể, hoặc So sánh theo mức độ tác động).

### 2.2. Sơ Đồ Hóa Thông Tin (Information Mapping)

Phương pháp Information Mapping do Robert E. Horn khởi xướng tại Đại học Harvard và Columbia cung cấp kỹ thuật phân rã văn bản dòng chảy thành các khối mô-đun có thể quét nhanh (scannable). Theo tổng hợp trên Wikipedia về Structured Writing và tài liệu chính thức của Information Mapping, thay vì viết các đoạn văn dài, mọi nội dung kỹ thuật được chia thành các Khối thông tin (Information Blocks) độc lập, mỗi khối chỉ phục vụ một mục đích duy nhất.

Khi mã hóa vào skill, AI cần phân loại thông tin thành các dạng chuẩn gồm Khái niệm (Concept), Quy trình (Process), Thủ tục (Procedure), Nguyên tắc (Principle), Cấu trúc (Structure) và Sự thật (Fact) (cùng dạng Phân loại trong một số hệ thống mở rộng). Đồng thời, cấu trúc trình bày phải tuân thủ các nguyên tắc cốt lõi của Horn:

1. Phân đoạn (Chunking): Chia nhỏ thông tin thành các khối ngắn gọn phù hợp với giới hạn bộ nhớ làm việc.
2. Tương quan (Relevance): Mọi câu chữ, bảng biểu hoặc hình ảnh trong một khối chỉ phục vụ duy nhất ý niệm của khối đó.
3. Dán nhãn nổi bật (Labeling): Mỗi khối phải có tiêu đề phụ hoặc nhãn nhận diện rõ ràng để người đọc định vị tức thì.
4. Nhất quán (Consistency): Duy trì thống nhất tuyệt đối về thuật ngữ, cấu trúc và định dạng xuyên suốt tài liệu.
5. Đồ họa tích hợp, Chi tiết dễ truy cập và Phân cấp cấu trúc: Kết hợp bảng biểu/sơ đồ trực tiếp trong khối và duy trì cây tiêu đề phân cấp rõ nét.

### 2.3. Tài Liệu Tối Giản (Minimalist Documentation) Và Tiết Lộ Tiệm Tiến (Progressive Disclosure)

Bổ trợ cho Information Mapping là lý thuyết Tài liệu Tối giản của John M. Carroll và Hans van der Meij (1990), được phân tích chi tiết trên UXmatters. Cách tiếp cận tối giản xuất phát từ thực tế rằng người dùng và kỹ sư không đọc tài liệu kỹ thuật từ trang đầu đến trang cuối, mà mở tài liệu để giải quyết một vấn đề cụ thể. Bốn nguyên tắc tối giản cần đưa vào bộ quy tắc kiểm tra của skill gồm: ưu tiên hành động (loại bỏ các phần giới thiệu chung chung không phục vụ quyết định), neo vào ngữ cảnh công việc thực tế (không mô tả lại những yếu tố hiển nhiên trên giao diện), hỗ trợ nhận diện và phục hồi lỗi, và tối ưu cho khả năng tra cứu nhanh.

Nguyên lý này kết hợp trực tiếp với Tiết lộ Tiệm tiến (Progressive Disclosure) trong kiến trúc thông tin (theo Tom Johnson và hướng dẫn của Documind): trình bày bức tranh tổng quan và các chỉ số quyết định ở lớp bề mặt, đồng thời đẩy các cấu hình chi tiết, mã nguồn mẫu hoặc điều kiện biên xuống lớp phụ lục hoặc liên kết tham chiếu. Sau khi nắm vững các phương pháp luận nền tảng này, bước tiếp theo là ánh xạ chúng vào các chuẩn mực đặc tả thực tế đang được sử dụng tại các tập đoàn công nghệ.

## 3. Chuẩn Mực Đặc Tả Kỹ Thuật Và Mô Hình Trực Quan Thúc Đẩy Quyết Định

Để kỹ năng write-for-human không chỉ dừng ở lý thuyết chung chung, AI cần biết lựa chọn chính xác định dạng tài liệu dựa trên mục tiêu kiểm duyệt và quỹ thời gian của người đọc.

### 3.1. Ma Trận Lựa Chọn Định Dạng Tài Liệu Theo Mục Tiêu Phê Duyệt

Trong quy trình phát triển phần mềm chuyên nghiệp, mỗi loại quyết định đòi hỏi một cấu trúc đặc tả và mức độ chi tiết khác nhau. Bảng dưới đây thiết lập ma trận định tuyến định dạng mà Agent Skill sử dụng để chọn khung tài liệu phù hợp ngay từ bước phân tích yêu cầu.

| Khung Tài Liệu / Định Dạng | Cấu Trúc Thành Phần Cốt Lõi | Thời Gian Đọc Trung Bình | Mục Tiêu Kiểm Duyệt Chính |
| --- | --- | --- | --- |
| Minto Pyramid (SCQA) | Bối cảnh (SCQA) → Khẳng định → Luận điểm MECE → Dữ liệu | 1 – 3 phút | Phê duyệt định hướng chiến lược và ngân sách kỹ thuật |
| Information Mapping | Bản đồ thông tin → Các khối mô-đun (Concept, Process, Procedure) | 3 – 5 phút | Đánh giá quy trình tích hợp, quy chuẩn vận hành (SOP) |
| ADR (Nygard / MADR) | Tiêu đề → Trạng thái → Bối cảnh → Quyết định → Phương án đã xét → Hệ quả | 2 – 4 phút | Phê duyệt thay đổi kiến trúc hoặc lựa chọn công nghệ |
| C4 Model (Level 1 & 2) | Biểu đồ Bối cảnh Hệ thống (Context) → Biểu đồ Container | 30 giây – 2 phút | Thẩm định ranh giới hệ thống và giao thức tích hợp |
| Uber RFC / Amazon PR/FAQ | Thông cáo / Tóm tắt điều hành → Đánh đổi → Ý tưởng bị loại → FAQ | 5 – 10 phút | Phản biện thiết kế phức tạp trước khi viết mã nguồn |

### 3.2. Phân Tích Chuyên Sâu Các Chuẩn Đặc Tả Thực Thi

Mỗi chuẩn mực trong ma trận trên mang lại một cơ chế kiểm soát nhận thức riêng biệt mà skill cần hướng dẫn AI thực thi chính xác:

* Hồ sơ Quyết định Kiến trúc (ADR): Theo hướng dẫn của Remy, Zero và Microsoft Community Hub, một bản ADR chuẩn (theo định dạng Michael Nygard gồm 5 phần hoặc MADR 4.0.0) chỉ dài khoảng nửa trang đến một trang để ghi lại một thay đổi kiến trúc duy nhất và lưu trữ ngay trong thư mục docs/adr của kho mã nguồn (không chỉnh sửa ADR cũ mà tạo ADR mới thay thế). Để tránh thất thoát lập luận, tài liệu Zero khuyến nghị soạn thảo ADR trong vòng 24 giờ sau cuộc họp quyết định và mở đầu các buổi rà soát tiếp theo bằng câu hỏi "Điều gì đã thay đổi kể từ khi chúng ta quyết định phương án này?". Phần cốt lõi của ADR là Options Considered và Consequences, hoặc dạng cô đọng Y-statements của Olaf Zimmermann:

```text
In the context of <use case or component>,
facing <concern or quality requirement>,
we decided for <option>
and neglected <other options>,
to achieve <desired quality>,
accepting <downside>.
```

Bên cạnh đó, Microsoft Community Hub kết hợp ADR với Ma trận Quyết định (Decision Matrix) chấm điểm theo trọng số trên 5 trụ cột (Độ tin cậy, Hiệu năng, Chi phí, Bảo mật, Vận hành xuất sắc) và quy trình ATAM-Lite để bộc lộ các điểm nhạy cảm và đánh đổi tiêu cực ngay lập tức.

* Mô hình Trực quan C4 (Level 1 & 2): Do Simon Brown đề xuất, mô hình C4 chia sơ đồ kiến trúc thành 4 mức độ thu phóng (System Context, Container, Component, Code). Để chống quá tải nhận thức và tránh lẫn lộn mức trừu tượng, kỹ năng write-for-human chỉ cho phép đưa biểu đồ Level 1 (System Context) và Level 2 (Container) vào phần thân tài liệu phê duyệt, giúp hội đồng nắm bắt ranh giới tích hợp trong 30 giây đến 2 phút mà không bị nhiễu bởi chi tiết lớp mã nguồn.
* Quy trình RFC (Uber / HashiCorp) và Amazon PR/FAQ: Theo phân tích của Gergely Orosz (The Pragmatic Engineer) về quy trình RFC tại Uber (như dự án BaseUI) và mẫu RFC của HashiCorp/GitHub Gist, một RFC hiệu quả (thường dài 2–6 trang, trong khi Design Doc dài 2–10 trang) phải định danh rõ một người ra quyết định duy nhất (Single Decider), ấn định thời hạn phản hồi (Comment Period) (thường 1–2 tuần), và ghi rõ phần Mục tiêu loại trừ (Non-goals) cùng Phương án bị từ bỏ. Trong khi đó, quy trình Working Backwards PR/FAQ của Amazon (được hiện thực hóa trong plugin punt-labs/prfaq) yêu cầu viết một bản thông cáo báo chí giả định dài một trang kèm đánh giá Bốn Rủi Ro (Four Risks) của Marty Cagan (Giá trị, Khả dụng, Khả thi, Khả năng kinh doanh) và phân loại điểm nóng theo quyết định One-way door (khó đảo ngược như kiến trúc, API, mô hình dữ liệu) hoặc Two-way door (dễ đảo ngược như phạm vi, định vị) trước khi viết bất kỳ dòng mã nào.

Khi đã xác định rõ các chuẩn đặc tả mà con người cần tiêu thụ, bước tiếp theo là thiết kế kiến trúc kỹ thuật của Agent Skill sao cho chính AI cũng tiếp nhận và thực thi bộ quy tắc này một cách tiết kiệm ngữ cảnh nhất.

## 4. Kiến Trúc Kỹ Thuật Của Agent Skill write-for-human

Để vận hành hiệu quả trên các nền tảng như Claude Code, Cursor, Codex, OpenCode hay Gemini CLI, các nguyên lý giao tiếp hướng con người nêu trên phải được đóng gói theo chuẩn Agent Skills (agentskills.io). Việc thiết kế một Agent Skill cũng tuân thủ nguyên lý giảm tải nhận thức — nhưng lần này là cho "bộ nhớ làm việc" (Context Window) của mô hình ngôn ngữ.

### 4.1. Cơ Chế Nạp Động Tăng Dần (Progressive Disclosure) Và Tối Ưu Ngân Sách Token

Mặc dù các LLM hiện đại sở hữu cửa sổ ngữ cảnh lớn, việc nhồi nhét toàn bộ hướng dẫn vào một prompt tĩnh gây ra ba hệ lụy được tài liệu kỹ thuật về Context Engineering của Anthropic và nghiên cứu về tối ưu hóa token chỉ rõ: ô nhiễm ngữ cảnh (context pollution), suy thoái bộ nhớ (context rot) và hiện tượng bỏ quên thông tin ở giữa (lost in the middle). Khi các chỉ dẫn không liên quan cùng tồn tại, sự chú ý của mô hình bị phân tán theo hàm phân phối xác suất:

$$
P(T_{\text{relevant}} | C_{\text{active}}) = \frac{\exp(S(T_{\text{relevant}}))}{\exp(S(T_{\text{relevant}})) + \sum_{i \in C_{\text{noise}}} \exp(S(i))}
$$

Trong đó $S(i)$ là điểm tương quan ngữ nghĩa của thành phần i. Khi loại bỏ các tài liệu nhiễu ($C_{\text{noise}} \rightarrow 0$), tỷ lệ tập trung vào chỉ dẫn cốt lõi $T_{\text{relevant}}$ đạt mức tối đa. Theo phép tính minh họa từ VNPAY AI Hub, với 20 quy trình dài 3.000 token mỗi quy trình, cách nhồi prompt truyền thống tiêu tốn tới $20 \times 3.000 = 60.000$ token mỗi lượt, trong khi cơ chế Nạp động tăng dần (Progressive Disclosure) chỉ tốn khoảng 1.000 token mô tả cộng 3.000 token của đúng kỹ năng đang chạy (tổng 4.000 token) — đạt mức tiết kiệm gấp 15 lần ở bước khởi tạo qua ba tầng:

1. Tầng 1 — Khám phá (Discovery): Đại lý chỉ nạp name và description từ YAML frontmatter của tất cả các kỹ năng hiện có. Ngưỡng tối ưu là khoảng 100 token (hoặc dưới 250 ký tự).
2. Tầng 2 — Kích hoạt (Activation): Khi yêu cầu của người dùng khớp với mô tả định tuyến, đại lý mới tải toàn bộ phần thân của SKILL.md. Tiêu chuẩn kỹ thuật quy định phần thân SKILL.md phải nằm dưới 500 dòng (tương đương dưới 5.000 token).
3. Tầng 3 — Thực thi (Execution): Chỉ khi tác vụ đòi hỏi biểu mẫu cụ thể (như viết ADR hoặc RFC) hoặc kịch bản kiểm tra tự động, đại lý mới đọc tiếp các tệp trong thư mục references/ hoặc chạy mã trong scripts/.

### 4.2. Phân Tách Ngữ Cảnh Thụ Động (AGENTS.md) Và Ngữ Cảnh Chủ Động (SKILL.md)

Theo hướng dẫn kiến trúc từ Vercel Knowledge Base và tài liệu phân tích hệ sinh thái skills.sh, không phải mọi quy tắc đều nên đưa vào một skill. Đội ngũ kỹ thuật cần phân tách rõ hai tầng ngữ cảnh:

* Ngữ cảnh thụ động (AGENTS.md): Chứa các quy tắc bất biến áp dụng cho 100% tác vụ trong dự án (ví dụ: rào chắn bảo mật, chuẩn TypeScript nghiêm ngặt, quy ước commit).
* Ngữ cảnh chủ động (SKILL.md): Dành cho các quy trình chuyên biệt chỉ dùng theo ngữ cảnh như kỹ năng write-for-human. Theo nguyên tắc độ phức tạp tăng dần (Progressive Complexity) của Vercel, một kỹ năng nên bắt đầu ở dạng chỉ dùng Markdown (Markdown-only skill), chỉ bổ sung thư mục scripts/ khi cần tự động hóa xác định (deterministic) như đếm số từ hoặc kiểm tra cấu trúc, và chỉ dùng tích hợp MCP khi cần payload định kiểu chặt chẽ với hệ thống ngoài.

### 4.3. Thiết Kế Cấu Trúc Thư Mục, YAML Frontmatter Và Quy Trình Thực Thi Chuẩn

Dựa trên đặc tả agentskills.io và kinh nghiệm thiết kế skill đáng tin cậy từ Anthropic (skill-creator) và Vercel, gói kỹ năng write-for-human được tổ chức theo cấu trúc thư mục phẳng (chỉ sâu 1 cấp thư mục tham chiếu) nhằm tránh phân mảnh truy xuất. Bảng dưới đây mô tả chi tiết từng tệp trong gói kỹ năng và tầng nạp tương ứng.

| Đường Dẫn Tệp Trong Thư Mục write-for-human/ | Tầng Nạp (Progressive Disclosure) | Vai Trò Và Nội Dung Cốt Lõi |
| --- | --- | --- |
| `SKILL.md` | Tầng 1 (YAML) & Tầng 2 (Thân) | Cổng định tuyến kích hoạt, quy trình 5 bước và ranh giới loại trừ |
| `references/adr-madr-template.md` | Tầng 3 (Khi viết ADR) | Biểu mẫu Nygard/MADR, Y-statements và Ma trận 5 trụ cột ATAM-Lite |
| `references/rfc-prfaq-template.md` | Tầng 3 (Khi viết RFC/PR-FAQ) | Khung RFC (Single Decider, Non-goals) và PR/FAQ (Four Risks, One-way/Two-way doors) |
| `references/information-mapping-rules.md` | Tầng 3 (Khi tái cấu trúc văn bản) | Hướng dẫn phân loại 6–7 khối thông tin và 7 nguyên tắc chống văn xuôi dài |
| `references/cognitive-load-checklist.md` | Tầng 3 (Bước kiểm toán cuối) | Bộ tiêu chí nghiệm thu về độ dài, giới hạn chunks, Split-Attention và Trade-offs |

Phần description trong YAML frontmatter phải được thiết kế như một luật định tuyến (routing hook) chứa các từ khóa kích hoạt tự nhiên rõ ràng để tối đa hóa chỉ số Recall khi kích hoạt ngầm. Dưới đây là bản đặc tả SKILL.md hoàn chỉnh sẵn sàng triển khai, tuân thủ giới hạn dưới 500 dòng và mã hóa đầy đủ 5 bước thực thi:

```markdown
---
name: write-for-human
description: >
  Cấu trúc hóa, tái biên tập và kiểm toán tài liệu kỹ thuật (ADR, RFC, PR/FAQ,
  Design Doc, đề xuất kiến trúc) theo Lý thuyết Tải nhận thức và phương pháp luận
  Write for Human. Kích hoạt khi viết tài liệu cho người phê duyệt, giảm tải
  đọc hiểu, áp dụng Minto Pyramid (SCQA), Information Mapping hoặc tách lớp
  tài liệu kép (Human vs. Agent).
---

# Write for Human — Đặc Tả Kỹ Thuật Tối Ưu Nhận Thức

## 1. Mục Tiêu Và Phạm Vi Áp Dụng
Kỹ năng này chuyển đổi ý tưởng kỹ thuật thô hoặc đặc tả "Write for Agent" dày đặc
thành tài liệu tối ưu cho bộ nhớ làm việc của con người (giới hạn 4–9 chunks),
giúp người kiểm duyệt ra quyết định nhanh và chính xác.

**Không sử dụng skill này khi**: Người dùng yêu cầu xuất thuần túy schema máy đọc
(OpenAPI, JSON Schema, Protobuf) mà không cần phần thuyết minh cho con người.

## 2. Quy Trình Thực Thi 5 Bước

### Bước 1: Định Tuyến Định Dạng Theo Mục Tiêu Phê Duyệt
Xác định người đọc mục tiêu và quỹ thời gian kiểm duyệt để chọn đúng khung:
- Duyệt chiến lược / ngân sách (1–3 phút): Chọn **Minto Pyramid (SCQA)**.
- Quy trình vận hành / SOP / tích hợp (3–5 phút): Chọn **Information Mapping**.
- Thay đổi kiến trúc / chọn công nghệ (2–4 phút): Đọc `references/adr-madr-template.md`.
- Thẩm định ranh giới hệ thống (30s–2 phút): Dùng **C4 Model (Level 1 & 2)**.
- Thiết kế phức tạp đa đội ngũ (5–10 phút): Đọc `references/rfc-prfaq-template.md`.

### Bước 2: Thiết Lập Cấu Trúc Answer-First (Minto Pyramid & SCQA)
1. Mở đầu bằng đúng 4 yếu tố **SCQA** (Situation, Complication, Question, Answer).
2. Đặt khuyến nghị/quyết định cốt lõi lên ngay đầu tài liệu (đỉnh kim tự tháp).
3. Nhóm các luận điểm hỗ trợ thành **2–4 cụm theo nguyên tắc MECE** (không trùng lặp,
   không bỏ sót) và tuân thủ 3 quy tắc: Tóm tắt, Đồng loại, Trình tự logic.

### Bước 3: Triệt Tiêu Tải Ngoại Vi (Information Mapping & Minimalism)
Đọc `references/information-mapping-rules.md` khi tái cấu trúc văn bản dài:
- Cắt bỏ đoạn văn xuôi kéo dài; chia thành các khối thông tin độc lập, đơn chức năng.
- Dán nhãn loại thông tin rõ ràng (Concept, Process, Procedure, Principle, Fact).
- Chống phân tách chú ý (Split-Attention): Đặt giải thích ngay cạnh bảng biểu/sơ đồ;
  với sơ đồ C4 chỉ dùng Level 1 & Level 2 và nhúng nhãn trực tiếp vào khối.
- Áp dụng tài liệu tối giản: Loại bỏ mô tả hiển nhiên, tập trung vào hành động và rủi ro.

### Bước 4: Công Khai Đánh Đổi Và Phân Tầng Tài Liệu Kép (Progressive Disclosure)
- Bắt buộc trình bày **Options Considered** (phương án bị từ bỏ + lý do) và
  **Trade-offs / Consequences** (đánh đổi tiêu cực, độ nhạy cảm rủi ro).
- Phân biệt quyết định **One-way door** (khó đảo ngược) và **Two-way door** (dễ đảo ngược).
- Nếu tài liệu có kèm đặc tả chi tiết cho AI Agent (OpenAPI, JSON Schema, mã mẫu,
  edge cases), tách xuống mục **Phụ Lục Thực Thi (Write for Agent)** ở cuối hoặc
  liên kết ngoài để giữ phần thân phê duyệt tinh gọn.

### Bước 5: Kiểm Toán Đầu Ra (Quality Gate)
Trước khi trả kết quả, đối chiếu toàn bộ với `references/cognitive-load-checklist.md`:
- Khuyến nghị chính đã nằm ở 10 dòng đầu tiên chưa?
- Mỗi nhóm luận điểm có vượt quá 4–5 ý (gây tràn working memory) không?
- Đã nêu rõ người ra quyết định (Decider), thời hạn và rủi ro tiêu cực chưa?
```

Để hoàn thiện tệp references/cognitive-load-checklist.md làm chốt chặn chất lượng cuối cùng ở Bước 5, đội ngũ kỹ thuật nên đưa vào 5 nhóm tiêu chí nghiệm thu bắt buộc: (1) Khuyến nghị/quyết định chính đã xuất hiện ngay đầu văn bản theo Answer-First chưa; (2) Số lượng ý trong mỗi cụm có nằm trong ngưỡng 4–5 chunks của bộ nhớ làm việc không; (3) Sơ đồ và văn bản giải thích đã được tích hợp đồng bộ để triệt tiêu Split-Attention chưa; (4) Các phương án bị loại bỏ, đánh đổi tiêu cực và phân loại One-way/Two-way door đã được nêu tường minh chưa; và (5) Các chi tiết máy đọc (JSON Schema, mã mẫu) đã được đẩy xuống phụ lục theo cơ chế Progressive Disclosure chưa.

Sau khi hoàn thiện cấu trúc tệp và quy trình thực thi, bước cuối cùng là đưa kỹ năng vào môi trường vận hành thực tế và thiết lập cơ chế kiểm soát an ninh.

## 5. Quản Trị Vận Hành, Đánh Giá Chất Lượng Và Lộ Trình Triển Khai

Một Agent Skill dù được viết tốt về mặt lý thuyết vẫn cần quy trình đóng gói, cài đặt chuẩn hóa và cơ chế kiểm soát rủi ro trước khi đưa vào vận hành ở quy mô tổ chức.

### 5.1. Cài Đặt Đa Nền Tảng Và Quản Trị Rủi Ro Bảo Mật

Sau khi đóng gói thư mục write-for-human/ lên kho mã nguồn Git (hoặc lưu cục bộ), kỹ sư có thể triển khai kỹ năng này đồng bộ trên nhiều công cụ đại lý thông qua Vercel Skills CLI (npx skills). Các câu lệnh cài đặt chuẩn bao gồm:

```bash
# Cài đặt trực tiếp từ kho Git chia sẻ nội bộ hoặc công cộng
npx skills add <owner/repo> --skill write-for-human

# Hoặc cài đặt toàn cục cho nhiều đại lý AI đồng thời
npx skills add <owner/repo> --skill write-for-human -g -a claude-code -a cursor -a gemini-cli
```

Trên hệ thống tệp cục bộ, các nền tảng đọc kỹ năng từ các thư mục chuẩn tương ứng: `.claude/skills/` (Claude Code), `.cursor/skills/` (Cursor), `.github/skills/` (GitHub Copilot), `.gemini/skills/` (Gemini CLI) và `.opencode/skills/` (OpenCode).

Về mặt an ninh, theo phân tích về quản trị Agent Skills trên Viblo (Infinity News) và báo cáo hệ sinh thái skills.sh, tổ chức cần lưu ý ba rủi ro chính: tấn công chèn chỉ dẫn gián tiếp (Indirect Prompt Injection) khi skill đọc tài liệu thô từ URL bên ngoài, rò rỉ dữ liệu, và cấp quyền công cụ quá rộng (over-broad tool access). Đối với kỹ năng write-for-human, biện pháp giảm thiểu hiệu quả nhất là thiết lập quyền hạn ở mức chỉ đọc (read-only) đối với mã nguồn/tài liệu đầu vào và chỉ cho phép ghi tệp Markdown đầu ra vào thư mục tài liệu chỉ định (như docs/adr/ hoặc docs/rfcs/), tuyệt đối không gắn quyền thực thi lệnh hệ thống nguy hiểm nếu không cần thiết.

### 5.2. Đo Lường Hiệu Năng Và Lộ Trình Áp Dụng 3 Giai Đoạn

Để đảm bảo kỹ năng thực sự tạo ra giá trị trong thực tế, đội ngũ phát triển cần đánh giá định kỳ dựa trên hai thước đo chuẩn của hệ thống Agent Skills: Recall (kỹ năng có được kích hoạt đúng lúc khi người dùng yêu cầu viết đặc tả hay không) và Precision (tài liệu đầu ra có tuân thủ đúng chuẩn Minto, ADR, C4 hay không, có thể chấm điểm tự động bằng mô hình LLM-as-a-Judge đối chiếu theo rubric trong cognitive-load-checklist.md). Nếu Recall thấp, cần tinh chỉnh từ khóa trong description; nếu Precision thấp, cần bổ sung ví dụ mẫu (few-shot examples) vào references/.

Quá trình đưa kỹ năng write-for-human vào quy trình kỹ nghệ của doanh nghiệp nên triển khai theo ba giai đoạn tuần tự:

1. Giai đoạn 1 — Chuẩn hóa mẫu nội bộ (Template Standardization): Chốt bộ tiêu chuẩn ADR, RFC và C4 của công ty, lưu vào thư mục references/ và đưa toàn bộ gói write-for-human vào kho Git dùng chung của đội ngũ.
2. Giai đoạn 2 — Tách lớp Tài liệu Kép (Dual-Purpose Workflow): Tích hợp write-for-human vào bước lập kế hoạch trước khi viết mã (Pre-coding Spec), yêu cầu AI sinh đồng thời phần tóm tắt phê duyệt cho Tech Lead (Answer-First) và phần phụ lục kỹ thuật chi tiết cho Coding Agent thực thi.
3. Giai đoạn 3 — Tự động hóa kiểm duyệt (Automated Review Gate): Kết hợp skill với quy trình Pull Request trên Git để tự động kiểm toán các bản Design Doc mới, phát hiện sớm các đoạn văn bản gây quá tải nhận thức hoặc các quyết định thiếu phân tích phương án thay thế trước khi đưa ra cuộc họp hội đồng kiến trúc.

## 6. Danh Mục Tài Liệu Tham Khảo Và Nguồn Dữ Liệu

Các khái niệm khoa học, khung phương pháp luận, chuẩn đặc tả và thông số kiến trúc Agent Skills trong báo cáo được tổng hợp và kiểm chứng từ các nguồn tài liệu sau:

### Nền Tảng Lý Thuyết Nhận Thức & Phương Pháp Luận "Write for Human"

* Kỹ thuật giao tiếp kỹ thuật hướng con người: Lý thuyết nhận thức, phương pháp luận "Write for Human" và chiến lược tối ưu hóa quyết định trong phát triển phần mềm (Tài liệu tổng hợp nội bộ Notebook).
* Clark, C., & Kimmons, R. (2023). Cognitive Load Theory, ResearchGate: https://www.researchgate.net/publication/375682812_Cognitive_Load_Theory
* The Decision Lab. Cognitive Load Theory: https://thedecisionlab.com/reference-guide/psychology/cognitive-load-theory
* NSW Department of Education. Cognitive load theory: Research that teachers really need to understand: https://education.nsw.gov.au/content/dam/main-education/about-us/educational-data/cese/2017-cognitive-load-theory.pdf
* Medical College of Wisconsin. Cognitive Load Theory — A Guide to Applying Cognitive Load Theory to Your Teaching: https://www.mcw.edu/-/media/MCW/Education/Academic-Affairs/OEI/Faculty-Quick-Guides/Cognitive-Load-Theory.pdf

### Nguyên Lý Kim Tự Tháp Minto, Information Mapping & Tài Liệu Tối Giản

* Minto, B. (1987). The Pyramid Principle: Logic in Writing and Thinking (Chap 1–4): https://leeds-faculty.colorado.edu/dahe7472/Minto%201987%20Pyramid%20Principle%20Chap%201-4.pdf
* Monash University. Business paper using the Minto approach: https://www.monash.edu/student-academic-success/excel-at-writing/annotated-assessment-samples/business-and-economics/business-paper-using-the-minto-approach
* Hacking the Case Interview. Pyramid Principle: The Ultimate Guide (With Examples): https://www.hackingthecaseinterview.com/pages/pyramid-principle
* ModelThinkers. Minto Pyramid & SCQA: https://modelthinkers.com/mental-model/minto-pyramid-scqa
* The Information Mapping Methodology: https://informationmapping.com/pages/information-mapping-methodology
* Wikipedia. Structured writing: https://en.wikipedia.org/wiki/Structured_writing
* UXmatters. Creating User-Friendly Documentation (Minimalism & Thumbs-Up Technique): https://www.uxmatters.com/mt/archives/2016/08/creating-user-friendly-documentation.php
* Tom Johnson (I'd Rather Be Writing). Progressive Disclosure: https://idratherbewriting.com/ucd-progressive-disclosure/
* Documind. 10 Technical Writing Best Practices for Clear and Concise Documentation: https://www.documind.chat/blog/technical-writing-best-practices

### Chuẩn Mực Đặc Tả Kỹ Thuật (ADR, C4 Model, RFC, PR/FAQ)

* C4 Model. Diagrams: https://c4model.com/diagrams
* Microsoft Community Hub. How Great Engineers Make Architectural Decisions — ADRs, Trade-offs, and an ATAM-Lite Checklist: https://techcommunity.microsoft.com/blog/azurearchitectureblog/how-great-engineers-make-architectural-decisions-%E2%80%94-adrs-trade-offs-and-an-atam-l/4463013
* Zero. Architecture Decision Record Template and Examples: https://zeroai.co.in/blog/architecture-decision-record-template-and-examples
* Remy. Technical Design Doc and RFC Template (With ADR Example): https://goremy.ai/blog/articles/technical-design-doc-and-rfc-template
* The Pragmatic Engineer (Gergely Orosz). Scaling Engineering Teams via RFCs: Writing Things Down: https://blog.pragmaticengineer.com/scaling-engineering-teams-via-writing-things-down-rfcs/
* GitHub — punt-labs/prfaq. Amazon Working Backwards PR/FAQ process: https://github.com/punt-labs/prfaq
* GitLab Handbook. Architecture Design Documents: https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/

### Kiến Trúc Agent Skills, Progressive Disclosure & Context Engineering

* Agent Skills Specification: https://agentskills.io/home
* The Agent Skills Directory (skills.sh): https://www.skills.sh/
* Vercel Knowledge Base. Agent Skills: Creating, Installing, and Sharing Reusable Agent Context: https://vercel.com/kb/guide/agent-skills-creating-installing-and-sharing-reusable-agent-context
* Claude Cookbook. Context engineering: memory, compaction, and tool clearing: https://platform.claude.com/cookbook/tool-use-context-engineering-context-engineering-tools
* MindStudio. What Is Progressive Disclosure in AI Agent Design? How Skills Load Context Efficiently: https://www.mindstudio.ai/blog/progressive-disclosure-ai-agent-skill-design
* Infinity (Viblo). Agent Skills là gì? Giải thích về các khung tác nhân AI dạng mô-đun: https://viblo.asia/p/agent-skills-la-gi-giai-thich-ve-cac-khung-tac-nhan-ai-dang-mo-dun-infinity-bA468R99LKv
* VNPAY AI Hub. Từ prompt đến skill: Dạy AI làm việc theo đúng quy trình chuẩn: https://aihub.vnpay.vn/tu-prompt-den-skill-day-ai-lam-viec-theo-dung-quy-trinh-chuan/
