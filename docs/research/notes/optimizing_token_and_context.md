# Tối Ưu Hóa Ngân Sách Token Và Ngữ Cảnh Trong Kiến Trúc Agentic AI: Phân Tích Thực Nghiệm Và Các Phương Pháp Chuẩn Hóa

Trọng tâm kỹ thuật của các hệ thống trí tuệ nhân tạo đại lý (Agentic AI) đã dịch chuyển căn bản từ cuộc đua mở rộng kích thước cửa sổ ngữ cảnh (context window) sang nghệ thuật quản trị ngữ cảnh tinh gọn (context engineering). Dù các mô hình ngôn ngữ lớn (LLM) hiện đại hỗ trợ cửa sổ ngữ cảnh lên tới hàng trăm nghìn hoặc hàng triệu token, thực tế vận hành chứng minh rằng việc nhồi nhét toàn bộ dữ liệu thô, lịch sử tương tác và định nghĩa công cụ vào bộ nhớ ngắn hạn của mô hình không mang lại độ thông minh tương xứng. Ngược lại, sự phình đại ngữ cảnh trực tiếp kích hoạt hiện tượng ô nhiễm ngữ cảnh, suy thoái bộ nhớ theo thời gian và phân tán sự chú ý, khiến chi phí API tăng vọt trong khi độ tin cậy lý luận suy giảm. Báo cáo này tổng hợp các bằng chứng thực nghiệm từ hệ sinh thái Agent Skills, đối chiếu chi phí tài nguyên giữa các khung điều phối phổ biến, đồng thời hệ thống hóa các phương pháp chuẩn hóa kiến trúc và phương pháp luận đo lường hiệu quả ngân sách token toàn phiên làm việc.

## 1. Khủng Hoảng Cửa Sổ Ngữ Cảnh: Tại Sao Cửa Sổ Lớn Không Giải Quyết Được Bài Toán Agentic AI

Các mô hình ngôn ngữ lớn không duy trì trí nhớ bẩm sinh giữa các lượt hội thoại như con người; toàn bộ nhận thức của đại lý tại một thời điểm đều nằm trong cửa sổ ngữ cảnh hiện hành, bao gồm chỉ dẫn hệ thống, lịch sử trò chuyện, tài liệu truy xuất, kết quả trả về từ công cụ và câu lệnh hiện tại. Khi quy mô tác vụ mở rộng qua nhiều bước, cách tiếp cận truyền thống là nạp sẵn mọi chỉ dẫn có thể cần dùng vào một câu lệnh hệ thống đơn khối (monolithic prompt) nhanh chóng bộc lộ giới hạn vật lý lẫn xác suất của mô hình.

### 1.1. Ba Hệ Lụy Kỹ Thuật Của Quá Tải Ngữ Cảnh

Phân tích tài liệu từ nhóm nghiên cứu Agentic AI và cộng đồng kỹ thuật chỉ ra ba cơ chế suy giảm chất lượng chính khi ngữ cảnh bị quá tải:

* Ô nhiễm ngữ cảnh (Context Pollution): Xảy ra khi đại lý bị quá tải bởi các chỉ dẫn dành cho mọi tình huống có thể xảy ra, kể cả những tình huống không liên quan đến tác vụ hiện tại. Vì LLM dự đoán token tiếp theo dựa trên xác suất có điều kiện tính trên toàn bộ cửa sổ ngữ cảnh, sự hiện diện đồng thời của các quy tắc không liên quan sẽ làm nhiễu phân phối xác suất sinh văn bản, khiến mô hình pha trộn ràng buộc của tác vụ này vào tác vụ khác theo những cách khó kiểm soát.
* Suy thoái bộ nhớ (Context Rot): Trong các đại lý vận hành dài hạn (long-horizon workflows), việc tích lũy liên tục các quan sát, quyết định trung gian, đầu ra công cụ và nhật ký lỗi làm ngữ cảnh ngày càng phình to. Nghiên cứu tổng quan của Bhardwaj và cộng sự trên tạp chí Discover Computing cho thấy sự tích tụ ngữ cảnh và nhiễu truy xuất (retrieval noise) khiến đại lý dần phụ thuộc vào các bản tóm tắt trung gian thay vì bằng chứng gốc, làm giảm tính ổn định của suy luận ở các chuỗi tác vụ dài.
* Phân tán sự chú ý và hiệu ứng "Lost in the Middle": Tài liệu kỹ thuật của MindStudio và các khảo sát học thuật (như nghiên cứu của Liu và cộng sự) khẳng định cơ chế chú ý (attention) của LLM không phân bổ đồng đều trên toàn bộ chuỗi đầu vào dài. Mô hình có xu hướng đặt trọng số cao hơn cho thông tin ở phần đầu và phần cuối của prompt, trong khi gặp khó khăn khi truy xuất hoặc tuân thủ các chỉ dẫn nằm chìm ở phần giữa. Một chỉ dẫn tập trung dài 500 token cho một kỹ năng chuyên biệt thường cho hiệu quả vượt trội so với một prompt chung dài 5.000 token bao trùm hàng chục chủ đề khác nhau.

Để làm rõ sự khác biệt về mặt tư duy thiết kế trước áp lực này, bảng dưới đây đối chiếu cách tiếp cận Prompt đơn khối truyền thống với Kiến trúc Ngữ cảnh Tinh gọn (Context Architecture) thế hệ mới.

| Tiêu Chí Kiến Trúc | Mô Hình Prompt Đơn Khối Truyền Thống | Kiến Trúc Ngữ Cảnh Tinh Gọn (Context Architecture) |
| --- | --- | --- |
| Cấu trúc nạp chỉ dẫn | Nhồi nhét toàn bộ quy trình và định nghĩa công cụ vào bộ nhớ khởi tạo ngay từ đầu phiên. | Phân tách ngữ cảnh thụ động (luôn áp dụng) và ngữ cảnh chủ động (nạp theo nhu cầu thực tế). |
| Tỷ lệ tín hiệu trên nhiễu | Thấp; các quy tắc của nhiều tác vụ khác nhau cạnh tranh sự chú ý trong cùng cửa sổ. | Cao; chỉ nạp đúng quy trình và tài nguyên phục vụ bước thực thi hiện tại. |
| Khả năng mở rộng kỹ năng | Bị chặn bởi trần ngân sách token và suy giảm chất lượng khi vượt quá vài chục quy trình. | Tích hợp hàng trăm kỹ năng chuyên biệt với chi phí khởi tạo gần như cố định. |
| Xử lý thao tác lặp lại | Mô hình tự suy luận và sinh lại mã lệnh shell hoặc hàm trợ giúp ở mỗi lượt gọi. | Đóng gói các thao tác mang tính xác định vào kịch bản mã nguồn độc lập để gọi một bước. |

### 1.2. Áp Lực Chi Phí Hạ Tầng Và Sự Chênh Lệch Giữa Các Khung Điều Phối

Bên cạnh suy giảm chất lượng lý luận, việc quản trị ngữ cảnh kém hiệu quả tạo ra gánh nặng tài chính trực tiếp ở tầng hạ tầng suy luận và API. Theo phân tích hạ tầng GPU của Spheron, trong các vòng lặp đại lý (agent loops), hệ thống phải liên tục gửi lại cùng một system prompt và lược đồ công cụ (tool schemas) ở mỗi lượt tương tác. Ở cấp độ phần cứng tự vận hành (self-hosting), một quy trình gồm 3 đại lý sử dụng mô hình 32 tỷ tham số (32B) ở định dạng FP8 tiêu tốn khoảng 35 GB VRAM cho trọng số và thêm 1,5 GB bộ nhớ đệm KV-cache cho mỗi khe đại lý chạy đồng thời ở độ dài ngữ cảnh 4.096 token.

Đối với các hệ thống sử dụng API thương mại, tài liệu của LangChain ghi nhận mức giá đầu vào khởi điểm cho các mô hình tiên tiến như GPT-5.4 là \$2,50 cho mỗi triệu token (hoặc \$0,20 cho mỗi triệu token với biến thể GPT-5.4 nano). Khi một quy trình đa đại lý chuỗi hóa nhiều lượt gọi mô hình, chỉ một lượt suy luận dư thừa thường tiêu tốn nhiều chi phí hơn cả phần tối ưu hóa vi mô ở tầng điều phối.

Số liệu đo lường hiệu năng từ bộ kiểm thử AgentRace trên tập chuẩn GAIA (được tổng hợp trong báo cáo so sánh khung điều phối của Cordum và assistents.ai) cho thấy mức độ phân hóa rất lớn về dấu chân token giữa các kiến trúc điều phối phổ biến.

| Khung Điều Phối (Framework) | Thời Gian Chạy Trên GAIA (Giây) | Tổng Lượng Token Trên GAIA | Đặc Điểm Vận Hành Quan Sát Được |
| --- | ---: | ---: | --- |
| AutoGen | 8,41 | 1.381 | Tốc độ nhanh với lượng token tiêu thụ thấp nhất trong cấu hình thử nghiệm. |
| LangChain | 12,86 | 7.753 | Cân bằng giữa thời gian thực thi và mức tiêu thụ token. |
| CrewAI | 11,87 | 17.058 | Thời gian chạy tương đương LangChain nhưng lượng token tiêu thụ cao hơn đáng kể. |
| LlamaIndex | 24,26 | 101.772 | Thời gian trễ và mức tiêu thụ token cao nhất trong cấu hình kiểm thử. |

Các thử nghiệm đối chứng độc lập khác được assistents.ai công bố cũng củng cố nhận định này: do cơ chế quản lý vai trò (Planner và Analyst) kèm vòng lặp kiểm chứng nội bộ, CrewAI tiêu tốn lượng token và thời gian xử lý gấp khoảng 3 lần so với LangChain trên cùng một tác vụ tương đương. Với những hệ thống cần thực thi 500 lần mỗi ngày, hệ số nhân 3 lần về token sẽ tác động trực tiếp đến tính khả thi của ngân sách vận hành, đặt ra yêu cầu cấp thiết phải đo lường và thu gọn dữ liệu ngay từ lớp đầu vào.

## 2. Phân Tích Thực Nghiệm Về Hiệu Quả Thu Gọn Dữ Liệu Đầu Vào Và Lượt Thực Thi

Để kiểm chứng tác động thực tế của việc chuẩn hóa ngữ cảnh, dữ liệu thực nghiệm từ nhóm kỹ năng Memory & Knowledge, cùng các số liệu đo lường công khai từ các hệ thống mã nguồn mở như OSForge, Agent-Context và MemOS, đã cung cấp bức tranh định lượng rõ nét về mức độ tiết kiệm tài nguyên.

### 2.1. Kết Quả Thực Nghiệm Trên Nhóm Kỹ Năng Memory & Knowledge

Trước khi tối ưu hóa, hệ thống vận hành theo cơ chế nạp truyền thống: ở mỗi bước xử lý, đại lý phải đọc toàn bộ nội dung các tệp tham chiếu (reference files) và tự sinh lại các hàm trợ giúp (helper functions) trên giao diện dòng lệnh. Cách làm này khiến dung lượng văn bản đầu vào tĩnh dao động từ 24,6 KB đến 31,2 KB và đòi hỏi từ 4 đến 6 lệnh khởi chạy ban đầu để thiết lập trạng thái làm việc.

Sau khi chuyển đổi sang cơ chế đọc chính xác theo tiêu đề mục tiêu bằng lệnh `store.sh read "file#heading"`, kết hợp với việc đóng gói toàn bộ chuỗi thao tác lặp lại vào các kịch bản thực thi sẵn như `store.sh snapshot`, `git-read.sh` và `context.sh`, cấu trúc đầu vào đã thay đổi rõ rệt như thể hiện trong bảng đối chiếu dưới đây.

| Chỉ Số Đo Lường | Trạng Thái Ban Đầu (Baseline) | Sau Khi Tối Ưu Hóa (Optimized) | Mức Độ Cải Thiện Tương Đối |
| --- | --- | --- | --- |
| Dung Lượng Văn Bản Tĩnh | 24,6 KB – 31,2 KB | 19,6 KB – 23,7 KB | Giảm xấp xỉ 20,3% – 24,0% dung lượng byte |
| Số Lệnh Khởi Tạo Ban Đầu | 4 – 6 lệnh | 1 lệnh duy nhất | Giảm 75,0% – 83,3% số vòng gọi lệnh |
| Phương Thức Đọc Tài Liệu | Nạp toàn bộ tệp tham chiếu | Trích xuất theo thẻ tiêu đề (`file#heading`) | Loại bỏ hoàn toàn phần hướng dẫn không liên quan |
| Tái Lập Hàm Trợ Giúp | Mô hình tự sinh lại mã helper mỗi lệnh | Đóng gói vào kịch bản snapshot hệ thống | Cố định hóa thao tác thực thi bằng mã nguồn |

### 2.2. Bằng Chứng Quy Mô Lớn Từ Các Hệ Sinh Thái Sản Xuất

Hiệu quả của kiến trúc ngữ cảnh tinh gọn không chỉ dừng lại ở một nhóm kỹ năng đơn lẻ mà còn được xác nhận trên các hệ thống quy mô lớn:

* Hệ thống OSForge: Theo báo cáo đo lường nền tảng từ kho lưu trữ mã nguồn mở OSForge (`scripts/measure-context.py`), hệ thống duy trì khả năng tiếp cận tới 177 kỹ năng chuyên biệt và 25 đại lý từ một nền tảng ngữ cảnh cố định chỉ khoảng 21.000 token (ước tính theo công thức `bytes/4` trên các tệp cốt lõi `CLAUDE.md`, `SKILLS.md`, `CONTEXT.md` và mô tả tóm tắt). Đặc biệt, nhờ lưu trữ trạng thái dự án trong cơ sở dữ liệu SQLite cục bộ (`osforge-db`), thao tác khôi phục phiên làm việc (`osforge-db resume`) chỉ tiêu tốn khoảng 50 token.
* Dự án Agent-Context: Nhật ký phát triển của lx-wnk/Agent-Context ghi nhận quá trình cắt giảm liên tục phần ngữ cảnh luôn bật (always-on baseline) thông qua việc tinh giản giao thức phân tầng. Trong phiên bản 0.8.0, ngưỡng nền tảng luôn bật giảm từ khoảng 186 dòng xuống còn khoảng 141 dòng hiệu dụng nhờ tách quy trình ủy quyền đại lý và bảo trì bộ nhớ sang chế độ nạp theo nhu cầu. Đến phiên bản 0.10.0, con số này tiếp tục thu gọn từ 145 dòng xuống còn 130 dòng hiệu dụng bằng cách loại bỏ chỉ dẫn trùng lặp giữa các tệp cấu hình.
* Hệ điều hành bộ nhớ MemOS: Theo danh mục tổng hợp trên Skills Hub, nền tảng bộ nhớ tự tiến hóa MemOS đạt mức tiết kiệm 35,24% token thông qua sự kết hợp giữa bộ nhớ siêu bền vững, cơ chế truy xuất lai (hybrid-retrieval) và tái sử dụng kỹ năng liên tác vụ (cross-task skill reuse).
* Mô hình định lượng chênh lệch 15 lần: Phân tích chuẩn hóa từ tài liệu hướng dẫn thiết kế kỹ năng cho thấy, nếu một tổ chức vận hành 20 quy trình nghiệp vụ với độ dài trung bình 3.000 token mỗi quy trình, phương pháp nhồi nhét toàn bộ vào câu lệnh hệ thống sẽ tiêu tốn 60.000 token cho mỗi lượt hỏi. Ngược lại, khi áp dụng cơ chế nạp theo tầng, đại lý chỉ cần khoảng 1.000 token cho phần mô tả danh mục kết hợp với 3.000 token của đúng kỹ năng đang kích hoạt, đưa tổng tải xuống mức xấp xỉ 4.000 token — tương đương mức giảm 15 lần lượng token khởi tạo.

### 2.3. Phân Biệt Phương Pháp Luận: Byte Tĩnh So Với Tổng Token Phiên Làm Việc

Một lưu ý phương pháp luận quan trọng khi diễn giải các số liệu thực nghiệm là không được đánh đồng dung lượng byte tĩnh với tổng chi phí token của cả phiên làm việc. Các giá trị từ 19,6 KB đến 23,7 KB được đo bằng công cụ `wc -c` chỉ phản ánh kích thước văn bản thuần của phần dữ liệu đầu vào tĩnh tại bước khởi tạo. Trong vận hành thực tế, tổng lượng token tiêu tốn của một phiên hoàn chỉnh (total session tokens) được cấu thành từ ba thành phần: dữ liệu đầu vào tĩnh (system prompt, skills, references), lịch sử hội thoại tích lũy qua nhiều lượt tương tác (multi-turn history), và chuỗi văn bản do mô hình sinh ra (completion output). Tuy nhiên, việc thu gọn phần đầu vào tĩnh và cắt giảm 75,0% – 83,3% số vòng gọi lệnh khởi tạo đóng vai trò hạ thấp điểm tựa chi phí cố định (fixed cost baseline), tạo hiệu ứng nhân tích cực cho toàn bộ các lượt tương tác tiếp theo trong phiên.

## 3. Các Phương Pháp Chuẩn Hóa Kiến Trúc Tối Ưu Hóa Ngữ Cảnh

Để giải quyết bài toán tràn ngân sách token một cách có hệ thống, cộng đồng phát triển Agentic AI — với cột mốc chuẩn hóa là việc Anthropic trao tặng đặc tả Agent Skills cho tổ chức Agentic AI Foundation (AAIF) thuộc Linux Foundation vào ngày 22 tháng 10 năm 2026 — đã thiết lập các phương pháp kiến trúc chuẩn mực dựa trên hai nguyên lý: chỉ nạp thông tin tối thiểu đúng thời điểm và chuyển giao mọi thao tác xác định cho mã nguồn thực thi.

### 3.1. Khám Phá Theo Tầng (Progressive Disclosure) Và Phân Tách Ngữ Cảnh Tĩnh/Động

Progressive Disclosure (bộc lộ dần) tuân theo triết lý thiết kế "vừa đúng lúc, không phải phòng hờ" ("just in time, not just in case"), được Cole Medin và Vercel tổng kết nhằm giải quyết tình trạng phình đại ngữ cảnh do nạp sẵn toàn bộ định nghĩa công cụ (MCP tool bloat). Kiến trúc này yêu cầu phân tách rõ ràng không gian ngữ cảnh của đại lý thành hai miền biệt lập:

1. Ngữ cảnh thụ động (Passive Context): Lưu trữ trong tệp `AGENTS.md` (hoặc `CLAUDE.md`), chỉ chứa các quy tắc an toàn, bảo mật và định dạng bắt buộc áp dụng xuyên suốt mọi tác vụ.
2. Ngữ cảnh chủ động (Active Context): Đóng gói trong từng thư mục kỹ năng độc lập, chỉ được nạp vào bộ nhớ khi phát sinh nhu cầu thực tế thông qua quy trình 3 tầng nối tiếp.

Ở Tầng 1 (Khám phá - Discovery), khi khởi chạy, đại lý chỉ tải siêu dữ liệu (frontmatter) gồm `name` và `description` của toàn bộ kỹ năng hiện có. Tiêu chuẩn kỹ thuật giới hạn mỗi mô tả ở mức khoảng 100 token hoặc dưới 250 ký tự, cho phép đại lý nhận diện hàng trăm năng lực mà không làm ô nhiễm bộ nhớ làm việc. Ở Tầng 2 (Kích hoạt - Activation), chỉ khi yêu cầu người dùng khớp với mô tả ngôn ngữ tự nhiên của một kỹ năng, đại lý mới đọc phần thân của tệp `SKILL.md` tương ứng; phần thân này được quy chuẩn nằm dưới 500 dòng văn bản (tương đương dưới 5.000 token). Ở Tầng 3 (Thực thi - Execution), các tài liệu tham khảo sâu trong thư mục `references/` hoặc kịch bản trong `scripts/` chỉ được mở rộng hoặc thực thi khi bước quy trình cụ thể đòi hỏi.

Cơ chế phân bổ sự chú ý của mô hình khi áp dụng kiến trúc 3 tầng này được giải thích thông qua mô hình xác suất toán học, trong đó tỷ lệ tập trung $P$ vào chỉ dẫn cốt lõi $T_{\text{relevant}}$ trên tổng ngữ cảnh đang hoạt động $C_{\text{active}}$ được biểu diễn như sau:

$$
P(T_{\text{relevant}} \mid C_{\text{active}}) = \frac{\exp(S(T_{\text{relevant}}))}{\exp(S(T_{\text{relevant}})) + \sum_{i \in C_{\text{noise}}} \exp(S(i))}
$$

Trong biểu thức trên, $S(i)$ đại diện cho điểm tương quan ngữ nghĩa của thành phần $i$. Khi loại bỏ hoàn toàn các hướng dẫn và tài liệu không liên quan ($C_{\text{noise}} \rightarrow 0$), giá trị mẫu số tiến về mức tối thiểu, giúp xác suất tập trung sự chú ý vào chỉ dẫn tác vụ đạt đỉnh.

### 3.2. Chuyển Giao Tác Vụ Xác Định Sang Kịch Bản Mã Nguồn (Deterministic Script Offloading)

Nguyên tắc thiết kế bắt buộc trong chuẩn kỹ năng hiện đại (như quy tắc B7) là tuyệt đối không giao các tác vụ mang tính xác định (deterministic operations) cho LLM tự suy luận và sinh lại mã lệnh. Các thao tác như kiểm tra khóa tài nguyên, xác thực nhật ký giao dịch (journal), đóng gói trạng thái hệ thống hoặc truy vấn lịch sử Git nếu để mô hình tự viết lại hàm trợ giúp ở mỗi lượt gọi sẽ gây lãng phí nghiêm trọng token đầu ra và kéo theo nguy cơ sinh sai cú pháp.

Phương pháp chuẩn hóa yêu cầu đóng gói các chuỗi thao tác phức tạp vào các kịch bản shell hoặc Python độc lập như `store.sh`, `git-read.sh` hay `context.sh`. Một lệnh duy nhất như `store.sh snapshot` có thể thực hiện tuần tự việc khóa tệp, kiểm tra tính toàn vẹn, chụp trạng thái và xuất chỉ mục trả về cho đại lý, chuyển dịch hoàn toàn độ phức tạp tính toán từ mô hình xác suất sang môi trường thực thi của hệ điều hành.

Để bảo vệ giới hạn này trong quy trình phát triển phần mềm liên tục, các dự án tiên tiến như Agent-Context triển khai cổng kiểm soát ngân sách token tự động (Token-Budget CI Gate) thông qua công cụ `check-token-budget.sh`. Công cụ này theo dõi toàn bộ cây tham chiếu `@ imports` và danh sách tệp khởi tạo `SESSION_START_FILES`, áp dụng hai ngưỡng kiểm soát: ngưỡng cảnh báo mềm (`MAX_EFFECTIVE_LINES`) và ngưỡng chặn cứng (`MAX_EFFECTIVE_LINES_HARD`, mặc định 250 dòng hiệu dụng) khiến quy trình CI thất bại ngay lập tức nếu ngữ cảnh luôn bật bị phình to quá mức. Song song đó, các móc chặn xác định (deterministic hooks) tại môi trường chạy như chặn ghi bí mật bảo mật, tự động định dạng mã và kiểm tra phạm vi của đại lý con (subagent) giúp thực thi kỷ luật mà không tiêu tốn thêm token suy luận.

### 3.3. Trích Xuất Phân Đoạn Mục Tiêu Và Con Trỏ Tệp Ảo

Nạp nguyên một tệp tài liệu dài hàng nghìn dòng khi chỉ cần tra cứu một quy trình nhỏ là nguyên nhân trực tiếp gây tràn ngữ cảnh. Phương pháp chuẩn hóa áp dụng hai kỹ thuật bổ trợ cho hai loại dữ liệu khác nhau:

* Đọc phân đoạn theo tiêu đề (Sectional Reading): Sử dụng cú pháp định vị tiêu đề như `store.sh read "file#heading"` để đại lý chỉ trích xuất đúng đoạn Markdown cần thiết. Trong nhóm kỹ năng Memory & Knowledge, kỹ năng `knowledge-validation` loại bỏ hoàn toàn việc đọc hướng dẫn ghi change set khi chỉ thực hiện kiểm tra tính hợp lệ, còn kỹ năng `memory-management` chỉ nạp mục quy trình phục hồi (Recovery) khi phát hiện tiến trình ghi trước đó bị ngắt quãng.
* Con trỏ tệp ảo (Virtual File Access): Đối với các tệp dữ liệu lớn hoặc định dạng nhị phân phức tạp như PDF, DOCX hay log hệ thống, kiến trúc do Will Larson thiết kế chỉ đưa vào ngữ cảnh ban đầu phần siêu dữ liệu nhẹ gồm mã định danh (`id`), tên tệp, kích thước và trạng thái (`preloaded: false`). Đại lý sử dụng mã định danh này để gọi bộ ba công cụ chuyên biệt: công cụ trích xuất (`extract_file`) chuyển tệp phức tạp thành văn bản thuần giản lược để hạ dung lượng từ megabyte xuống kilobyte; công cụ xem trước (`peek_file`) chỉ đọc một khoảng dòng cụ thể theo vị trí tiêu đề; và công cụ tải toàn bộ (`load_file`) chỉ được kích hoạt khi việc xem trước xác nhận toàn bộ tệp là bắt buộc.

### 3.4. Lọc Theo Chỉ Mục Và Giới Hạn Mẫu Phân Tích

Khi kho tri thức hoặc không gian làm việc chứa hàng trăm tệp tin và gói phần mềm, việc duyệt tuần tự toàn bộ nội dung sẽ đẩy chi phí tìm kiếm tăng tuyến tính theo quy mô $O(N)$. Chiến lược chuẩn hóa thiết lập quy trình truy xuất hai bước dựa trên chỉ mục (Index-Driven Filtering): đại lý quét qua tệp chỉ mục gọn nhẹ như `INDEX.md`, cấu trúc điều hướng `map.json` (được kiểm soát kích thước bởi `check-map-budget.sh`), kết quả tóm tắt dự án từ `discovery-digest.sh`, hoặc trường frontmatter ở đầu mỗi tệp để lọc ứng viên trước khi đọc nội dung chi tiết. Cách tiếp cận này giữ chi phí khám phá ở độ phức tạp tiệm cận $O(1)$.

Kết hợp với lọc chỉ mục là cơ chế giới hạn mẫu phân tích (Data Sampling Limits) nhằm ngăn chặn sự bùng nổ dữ liệu trả về khi kích thước không gian làm việc mở rộng. Thực nghiệm chuẩn hóa ghi nhận kỹ năng `project-analysis` chỉ báo cáo tổng số lượng và lấy mẫu tối đa 5 tên gói đại diện thay vì liệt kê toàn bộ danh sách; tương tự, kỹ năng `knowledge-maintenance` kiểm tra dấu hiệu thay đổi trước và giới hạn tối đa 20 mục được phép nạp chi tiết trong mỗi chu kỳ xử lý.

### 3.5. Quản Lý Vòng Đời Bộ Nhớ Và Suy Giảm Ngữ Cảnh Tự Động (Memory Decay & TTL Archiving)

Đối với các đại lý hoạt động dài ngày qua hàng trăm phiên làm việc, dữ liệu ghi nhớ tạm thời và bài học kinh nghiệm cũ sẽ tích tụ thành rác ngữ cảnh, gây ra hiện tượng suy thoái bộ nhớ (context rot). Chuẩn hóa quản trị bộ nhớ áp dụng cơ chế suy giảm tự động dựa trên chỉ số thời gian sống (Time-to-Live - TTL).

Trong hệ thống Agent-Context, kịch bản `memory-prune.sh` định kỳ quét các mục ghi nhớ có gắn nhãn ngày tháng theo cấu hình `MEMORY_TTL_DEFAULTS` (ví dụ: tệp bài học `lessons.md` có mặc định `90d`, trong khi tệp cấu hình sở thích và nhân sự `preferences.md`, `people.md`, `user.md` mang giá trị `infinite`). Bất kỳ mục dữ liệu có chỉ số `ttl:Nd` nào quá hạn đều được tự động di chuyển ra khỏi ngữ cảnh hoạt động sang kho lưu trữ tĩnh theo tuần (`memory/archive/<ISO-week>.md`). Cơ chế này bảo toàn lịch sử để tra cứu khi cần nhưng giữ cho bộ nhớ làm việc luôn sạch sẽ và ổn định qua thời gian dài.

### 3.6. Bảng Tổng Hợp So Sánh Các Kỹ Thuật Chuẩn Hóa

Để hỗ trợ việc lựa chọn và phối hợp các giải pháp trong thực tế thiết kế hệ thống, bảng dưới đây tổng hợp cơ chế cốt lõi, hiệu quả tiết kiệm định lượng, rủi ro triệt tiêu và phạm vi áp dụng của 7 kỹ thuật chuẩn hóa.

| Kỹ Thuật Tối Ưu Hóa | Cơ Chế Vận Hành Cốt Lõi | Hiệu Quả Tiết Kiệm Token | Rủi Ro Kỹ Thuật Được Triệt Tiêu | Trường Hợp Sử Dụng Tiêu Chuẩn |
| --- | --- | --- | --- | --- |
| Progressive Disclosure | Phân tầng nạp ngữ cảnh 3 bước: Metadata → `SKILL.md` → `references/`. | Giảm 10 đến 15 lần token ở giai đoạn khởi tạo. | Triệt tiêu ô nhiễm ngữ cảnh và nhiễu chỉ dẫn chéo giữa các kỹ năng. | Toàn bộ các quy trình nghiệp vụ đa bước và hệ thống đa kỹ năng. |
| Deterministic Script Offloading | Đóng gói chuỗi thao tác shell lặp lại vào kịch bản mã nguồn độc lập. | Giảm số vòng gọi lệnh từ 4–6 xuống 1 lệnh và cắt giảm token sinh mã. | Loại bỏ rủi ro mô hình sinh sai cú pháp shell và ảo giác tên hàm. | Kiểm tra trạng thái, chụp snapshot, đọc lịch sử Git, kiểm tra CI. |
| Sectional Reading (`file#heading`) | Trích xuất chính xác phân đoạn văn bản dựa trên thẻ tiêu đề Markdown. | Giảm 20% – 40% dung lượng văn bản nạp vào cửa sổ ngữ cảnh. | Ngăn chặn sự phân tán chú ý do tài liệu tham khảo quá dài. | Đọc quy trình xử lý sự cố, phục hồi dữ liệu, tài liệu kỹ thuật lớn. |
| Virtual File Access (`peek_file`) | Dùng con trỏ tệp ảo, trích xuất văn bản thuần và xem trước theo phạm vi dòng. | Cắt giảm dung lượng nạp tệp từ mức Megabyte xuống Kilobyte. | Tránh lỗi tràn cửa sổ ngữ cảnh khi xử lý dữ liệu thô kích thước lớn. | Phân tích tệp nhật ký (log), báo cáo PDF, tài liệu DOCX lớn. |
| Index-Driven Filtering | Duyệt qua frontmatter, `INDEX.md` hoặc `map.json` trước khi đọc chi tiết tệp. | Giữ chi phí tìm kiếm ở mức $O(1)$ thay vì mở rộng tuyến tính theo $O(N)$. | Tránh nạp các tập dữ liệu không liên quan vào bộ nhớ ngắn hạn. | Khám phá kỹ năng (`skill-discovery`), truy vấn kho tri thức dài hạn. |
| Giới Hạn Mẫu Phân Tích | Thiết lập trần dữ liệu trả về (tối đa 5 package, 20 mục thay đổi). | Cố định hóa dung lượng đầu vào bất kể kích thước workspace. | Triệt tiêu nguy cơ quá tải thông tin khi dự án mở rộng quy mô. | Phân tích cấu trúc dự án, kiểm tra thay đổi tài nguyên tri thức. |
| Memory Decay & TTL Archiving | Tự động di chuyển dữ liệu hết hạn `ttl:Nd` sang lưu trữ tĩnh bằng kịch bản. | Duy trì ngân sách ngữ cảnh ổn định qua hàng trăm phiên làm việc. | Ngăn chặn hiện tượng suy thoái bộ nhớ (context rot) theo thời gian. | Quản lý nhật ký bài học, bộ nhớ hội thoại và trạng thái dài hạn. |

Những kỹ thuật chuẩn hóa này không chỉ mang lại lợi ích trực tiếp về mặt dung lượng lưu trữ mà còn tạo ra những chuyển biến sâu sắc về chất lượng suy luận của mô hình ngôn ngữ.

## 4. Phân Tích Tác Động Tầng Sâu: Từ Tiết Kiệm Token Đến Độ Tin Cậy Lý Luận

Việc áp dụng đồng bộ các chuẩn hóa ngữ cảnh không chỉ là bài toán cắt giảm hóa đơn API mà còn đóng vai trò điều kiện tiên quyết để đưa các hệ thống Agentic AI từ giai đoạn thử nghiệm (prototype) vào vận hành sản xuất ổn định (production-grade).

### 4.1. Chuỗi Tác Động Nhân Quả Ba Bậc Lên Năng Lực Suy Luận

Khi dung lượng dữ liệu tĩnh đầu vào được thu gọn thông qua Progressive Disclosure và đọc phân đoạn, hệ thống kích hoạt một chuỗi phản ứng dây chuyền tích cực qua ba cấp độ:

* Tác động bậc một (Nâng cao tỷ lệ tín hiệu trên nhiễu): Mật độ thông tin hữu ích trong cửa sổ ngữ cảnh tăng mạnh khi các chỉ dẫn thừa bị loại bỏ, cho phép cơ chế chú ý của mô hình tập trung tối đa vào các ràng buộc cốt lõi của tác vụ hiện hành.
* Tác động bậc hai (Giảm ảo giác và vi phạm quy tắc): Khi mô hình không còn phải phân giải các quy tắc xung đột từ hàng chục kỹ năng không liên quan cùng nằm trong một prompt, tỷ lệ ảo giác và lỗi tuân thủ định dạng giảm xuống rõ rệt, tạo ra chuỗi phản hồi nhất quán hơn.
* Tác động bậc ba (Khả năng mở rộng quy mô kiến trúc): Hệ thống cho phép tích hợp hàng trăm kỹ năng chuyên biệt vào cùng một kho lưu trữ (như 177 kỹ năng trong OSForge) mà không làm suy giảm hiệu năng xử lý. Đại lý vận hành như một bộ điều phối tổng quát nhẹ nhàng và chỉ tự chuyển hóa thành chuyên gia sâu khi kích hoạt đúng kỹ năng mục tiêu.

### 4.2. Cố Định Hóa Chi Phí Và Độ Trễ Nhờ Loại Bỏ Vòng Lặp Thử Lại

Trong kiến trúc cũ nơi đại lý tự sinh câu lệnh thao tác môi trường, số lượng vòng tương tác (turns) giữa đại lý và hệ điều hành thường xuyên biến động do lỗi cú pháp lệnh hoặc hiểu nhầm trạng thái tệp. Mỗi vòng thử lại (retry loop) buộc hệ thống phải gửi lại toàn bộ lịch sử hội thoại và ngữ cảnh trước đó qua API, khiến lượng token tiêu thụ thực tế tăng theo cấp số nhân và làm độ trễ phản hồi mất kiểm soát.

Bằng cách chuyển giao các chuỗi lệnh lặp lại cho kịch bản xác định một bước (`store.sh snapshot`, `git-read.sh`), hệ thống loại bỏ triệt để nguyên nhân gây lỗi cú pháp từ mô hình. Số lượt gọi lệnh được cố định ở mức tối thiểu (1 lệnh duy nhất), giúp đường cong chi phí và độ trễ trở nên có thể dự báo chính xác trước khi triển khai ở quy mô lớn.

### 4.3. Kiểm Soát Chất Lượng Kích Hoạt Kỹ Năng Để Ngăn Ô Nhiễm Ngữ Cảnh

Một điểm nghẽn tinh vi trong kiến trúc Progressive Disclosure nằm ở chất lượng kích hoạt ở Tầng 1. Như tài liệu kỹ thuật từ Infinity News và OSForge phân tích, nếu phần mô tả ngắn (`description`) của một kỹ năng viết quá chung chung, kỹ năng đó sẽ bị kích hoạt sai thời điểm (false positive), kéo hàng nghìn token hướng dẫn không cần thiết vào bộ nhớ và gây ô nhiễm ngữ cảnh ở mọi phiên làm việc. Ngược lại, nếu mô tả quá hẹp, đại lý sẽ bỏ sót kỹ năng khi cần (false negative).

Để giải quyết triệt để rủi ro này, các hệ thống chuẩn hóa sử dụng quy trình kiểm thử kích hoạt định lượng dựa trên hai chỉ số Recall (tỷ lệ kỹ năng được kích hoạt đúng khi cần) và Precision (tỷ lệ thực thi chính xác theo quy tắc), kết hợp đánh giá tự động bằng mô hình giám khảo (LLM-as-a-Judge). Trong OSForge, kịch bản kiểm thử `scripts/run-trigger-eval.sh` thực thi tự động 5 truy vấn bắt buộc kỹ năng phải kích hoạt và 5 truy vấn tuyệt đối không được kích hoạt (mỗi truy vấn lặp lại 3 lần) để xác thực tính chính xác của siêu dữ liệu trước khi đưa kỹ năng vào kho lưu trữ chính thức.

## 5. Phương Pháp Luận Đo Lường Và Chuẩn Hóa Đánh Giá Ngân Sách Token Toàn Phiên

Như đã phân tích ở Mục 2.3, việc đo dung lượng byte tĩnh ở bước khởi tạo chưa đủ để kết luận về hiệu quả kinh tế của toàn bộ vòng đời một phiên làm việc. Để đánh giá chính xác mức độ tối ưu hóa trong môi trường sản xuất, các nhóm kỹ thuật cần áp dụng khung đo lường toàn phiên có tính đến tương tác đa vòng và cơ chế lưu bộ nhớ đệm (Prompt Caching).

### 5.1. Mô Hình Hóa Tổng Token Phiên Làm Việc Có Tính Đến Prompt Caching

Trong vận hành thực tế, tổng chi phí token quy đổi của một phiên làm việc gồm $N$ lượt tương tác ($T_{\text{session}}$) được xác định theo công thức:

$$
T_{\text{session}} = \sum_{k=1}^{N} \left( T_{\text{input}, k}^{\text{uncached}} + \gamma \cdot T_{\text{input}, k}^{\text{cached}} + T_{\text{output}, k} \right)
$$

Trong công thức này, $T_{\text{input}, k}^{\text{uncached}}$ biểu thị lượng token đầu vào mới chưa được lưu đệm tại lượt thứ $k$; $T_{\text{input}, k}^{\text{cached}}$ là phần tiền tố ngữ cảnh tĩnh (như system prompt và danh mục kỹ năng ổn định) được tái sử dụng từ bộ nhớ đệm với hệ số chi phí giảm thiểu $\gamma \approx 0{,}1$; và $T_{\text{output}, k}$ là lượng token đầu ra do mô hình sinh ra tại lượt $k$. Mô hình này chỉ ra một nguyên tắc tối ưu quan trọng: giữ cho phần ngữ cảnh thụ động ở đầu phiên thật ổn định giúp tối đa hóa tỷ lệ trúng bộ nhớ đệm (Cache Hit Ratio), trong khi giữ cho phần ngữ cảnh chủ động và đầu ra gọn nhẹ giúp giảm trực tiếp hai thành phần chi phí đắt đỏ nhất là $T_{\text{input}, k}^{\text{uncached}}$ và $T_{\text{output}, k}$.

### 5.2. Quy Trình Kiểm Thử Chuẩn Hóa Và Chỉ Số Hiệu Quả Thuần (NER)

Để định lượng chính xác tỷ lệ phần trăm token tiết kiệm được giữa kiến trúc nền (Baseline) và kiến trúc tối ưu hóa (Optimized), quy trình đánh giá cần được triển khai tuần tự theo bốn bước chuẩn hóa:

1. Thiết lập bộ ca kiểm thử chuẩn (Benchmark Test Suite): Xây dựng tập hợp các kịch bản tác vụ thực tế bao phủ đầy đủ các nhóm kỹ năng mục tiêu (ví dụ toàn bộ 7 kỹ năng trong nhóm Memory & Knowledge), bảo đảm sự đa dạng về độ phức tạp và số lượt tương tác.
2. Kiểm soát biến số môi trường: Thực thi toàn bộ bộ ca kiểm thử trên cùng một phiên bản mô hình ngôn ngữ cố định, thiết lập tham số nhiệt độ `temperature = 0` nhằm triệt tiêu biến thiên ngẫu nhiên trong chuỗi văn bản sinh ra.
3. Thu thập dữ liệu đo lường API thực tế: Sử dụng các nền tảng giám sát như LangSmith hoặc công cụ ghi nhận trace của hệ thống để thống kê chính xác ba chỉ số ở từng lượt gọi: Prompt Tokens, Completion Tokens và Prompt Cache Hit Ratio.
4. Tính toán Chỉ Số Hiệu Quả Thuần (Net Efficiency Ratio - NER): Tổng hợp tổng lượng token quy đổi của toàn phiên để xác định mức tiết kiệm thực tế theo công thức:

   $$
   \text{NER} = \left( 1 - \frac{T_{\text{session, optimized}}}{T_{\text{session, baseline}}} \right) \times 100\%
   $$

Chỉ số NER đóng vai trò là thước đo khách quan cuối cùng, giúp kiến trúc sư hệ thống cân bằng giữa ba mục tiêu: tốc độ phản hồi (latency), độ chính xác lý luận và chi phí vận hành dài hạn.

## 6. Khuyến Nghị Kiến Trúc Và Lộ Trình Chuẩn Hóa Cho Doanh Nghiệp

Từ các bằng chứng thực nghiệm và phân tích cơ chế trên, các tổ chức xây dựng và vận hành hệ thống Agentic AI có thể áp dụng lộ trình chuẩn hóa bốn trụ cột để kiểm soát ngân sách token và bảo toàn chất lượng suy luận ở quy mô lớn:

* Chuẩn hóa tri thức quy trình theo đặc tả mở Agent Skills: Chuyển đổi toàn bộ quy trình vận hành chuẩn (SOP), hướng dẫn kỹ thuật và danh mục kiểm tra từ dạng prompt rời rạc sang cấu trúc thư mục chứa tệp `SKILL.md` tuân thủ chuẩn mở của Agentic AI Foundation. Giới hạn chặt chẽ phần mô tả kích hoạt dưới 250 ký tự và phần thân quy trình dưới 500 dòng để đảm bảo khả năng tương thích chéo giữa các nền tảng như Claude Code, Codex, Cursor và Gemini CLI.
* Áp dụng kiến trúc hai tầng kết hợp định tuyến mô hình: Tách biệt rạch ròi tệp ngữ cảnh thụ động (`AGENTS.md`) với kho kỹ năng nạp động, giữ phần ngữ cảnh luôn bật cố định ở đầu prompt để tận dụng tối đa mức chiết khấu của Prompt Caching ($\gamma \approx 0{,}1$). Đồng thời, áp dụng chiến lược định tuyến mô hình (Model Routing) dựa trên bằng chứng thực nghiệm từ bộ kiểm thử Ollama của Pooya Golchian: điều phối các mô hình gọn nhẹ cỡ 7B (như Qwen 3.5, đạt tỷ lệ thành công 78% ở tác vụ gọi công cụ đơn lẻ nhưng chỉ đạt 52% ở vòng lặp ReAct) cho các tác vụ gọi công cụ đơn giản, và chỉ kích hoạt mô hình từ 32B trở lên (vượt ngưỡng tin cậy 70%) cho các quy trình lập kế hoạch đa bước hoặc đa đại lý, kết hợp cổng giới hạn chi tiêu ở tầng API Gateway.
* Triển khai bắt buộc Script Offloading và Token-Budget CI Gate: Di chuyển toàn bộ thao tác hệ thống mang tính lặp lại (kiểm tra trạng thái, đọc Git, quản lý bộ nhớ, trích xuất phân đoạn tài liệu) vào các kịch bản mã nguồn xác định. Tích hợp công cụ kiểm tra ngân sách token tự động vào quy trình CI/CD với ngưỡng chặn cứng (`MAX_EFFECTIVE_LINES_HARD`) và kiểm thử kích hoạt tự động (Recall/Precision) để ngăn ngừa tình trạng phình đại ngữ cảnh âm thầm theo thời gian.
* Thiết lập vòng đời bộ nhớ có suy giảm (TTL) và đánh giá bằng chỉ số NER: Áp dụng cơ chế gán nhãn thời gian sống (`ttl:Nd` và `ttl:infinite`) cùng tác vụ dọn dẹp tự động (`memory-prune.sh`) cho các hệ thống đại lý chạy dài ngày nhằm triệt tiêu hiện tượng context rot. Cuối cùng, chuẩn hóa việc đo lường bằng chỉ số NER trên tập ca kiểm thử cố định mỗi khi thay đổi khung điều phối hoặc cấu trúc kỹ năng để đảm bảo hiệu suất tài nguyên luôn nằm trong ngưỡng kiểm soát.
