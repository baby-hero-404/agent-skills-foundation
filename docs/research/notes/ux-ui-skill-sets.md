# UX/UI: từ tài liệu tham khảo đến tiêu chí kiểm thử

> Phục vụ [VISION](../../VISION.md) mục 4 (Adopt → Adapt → Build) và mục 5 (Research & Review Requirements). Ghi chú cho người duy trì [ux-ui-design-review](../../../packs/engineering/ux-ui-design-review/SKILL.md), không phải quyết định chọn hay cài skill.

**Cách dùng:** bắt đầu từ việc người dùng cần làm và bằng chứng có thể kiểm tra. Một danh sách dài quy tắc hoặc số lượt cài không cho biết agent có phân biệt được lỗi thật với một cách triển khai hợp lệ hay không.

## Từ ý tưởng đến hành vi quan sát được

| Ý tưởng trong bản gốc | Áp dụng cho pack engineering | Cách phát hiện câu trả lời sai |
| --- | --- | --- |
| Design system và phân cấp thị giác (§2.1, §2.3) | Mô tả thông tin cần thấy trước, hành động chính và cách phục hồi. Đọc token, component và nhãn đã có. | Hai nút khác nhãn dẫn đến cùng thao tác vẫn là hai nút. Đề xuất vị trí đặt nội dung không tự nó tạo ra style mới. |
| Rà source có vị trí (§2.2) | Gắn mỗi nhận xét với phần tử, tác động và cách sửa. Kiểm cả trường hợp có giải pháp thay thế hợp lệ. | `outline: none` chưa đủ để kết luận mất focus nếu có `:focus-visible` thay thế. Nút có tên truy cập không cần đọc lại hình trang trí. |
| Trạng thái và kiểm thử đầu ra (§3.3, §4.3) | Phân biệt chưa có dữ liệu, lọc không ra kết quả và tải thất bại. | Khi bộ lọc không khớp, người dùng cần thấy điều kiện đã chọn và cách đổi chúng, không phải một lời mời tạo dữ liệu. |
| Phân chia trách nhiệm (§4.3) | Thiết kế trả lời bằng đề xuất; review tĩnh chỉ kết luận từ tài liệu được cung cấp. Dùng [webapp-audit](../../../packs/engineering/webapp-audit/SKILL.md) khi cần quan sát ứng dụng chạy. | Có vùng báo lỗi trước form không chứng minh đường xử lý khi submit. CSS có thể cắt nhãn dịch dài không phải bằng chứng đã thấy nhãn bị cắt. |

## Đối chiếu nguồn gốc của các ngưỡng

Các ngưỡng dưới đây áp dụng cho web. Không dùng một nhận xét về kích thước để chứng nhận toàn bộ trang đạt WCAG, hoặc áp đơn vị CSS cho ứng dụng native.

| Chủ đề | Điều có thể kết luận | Nguồn đối chiếu |
| --- | --- | --- |
| Vùng bấm | Mức AA là 24 × 24 CSS px, có ngoại lệ như khoảng cách giữa các mục tiêu. Mốc 44 × 44 là tiêu chí nâng cao AAA, cũng có ngoại lệ. Vẫn có thể khuyến nghị tăng vùng bấm vì thao tác khó. | W3C [2.5.8](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html), [2.5.5](https://www.w3.org/WAI/WCAG22/Understanding/target-size-enhanced.html) |
| Chữ | Mức AA thông thường là 4,5:1, chữ lớn là 3:1; có ngoại lệ. Mốc 16 px cho chữ nội dung là mục tiêu thiết kế của skill, không phải cỡ chữ tối thiểu rút ra từ tiêu chí tương phản. | W3C [1.4.3](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) |
| Control | Mức 3:1 với màu liền kề áp dụng cho dấu hiệu thị giác cần thiết để nhận biết control hoặc trạng thái, không phải mọi đường viền trang trí. | W3C [1.4.11](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) |
| Cấu trúc skill (§4.1–4.2) | `description` dài 1–1.024 ký tự. Khoảng 100 token là hướng dẫn cho metadata lúc khám phá, không phải giới hạn 250 ký tự. Đối chiếu quy tắc riêng của repository trước khi thêm thư mục. | [Agent Skills Specification](https://agentskills.io/specification), [Skill Standard A2–A3, B8](../../../core/standards/skill-standard.md) |

## Bản gốc do người duy trì cung cấp ngày 2026-12-17

Giữ nguyên văn bên dưới để tra cứu. Các con số về lượt cài, quy mô, điểm chất lượng, khảo sát và mức tiết kiệm token chưa được kiểm chứng. Danh sách nguồn là đầu mối để chạy `skill-discovery`, không phải khuyến nghị cài đặt. Khung nghề nghiệp, CV và portfolio ở phần 3 và 5 không thuộc phạm vi pack.

Tổng Hợp Các Bộ Skills UX/UI Tiêu Chuẩn Và Phương Pháp Luận Viết Bộ Skill UX/UI Hiệu Quả

Sự hội tụ giữa thiết kế sản phẩm số và các tác nhân trí tuệ nhân tạo (AI Agents) đã mở rộng khái niệm "bộ skill UX/UI tốt" ra ngoài phạm vi năng lực cá nhân đơn thuần. Trong thực tiễn phát triển phần mềm hiện đại, một đội ngũ thiết kế và kỹ thuật hiệu suất cao cần nắm vững đồng thời hai hệ quy chiếu: các bộ AI Agent Skills UX/UI được đóng gói sẵn theo chuẩn SKILL.md để điều hướng AI sinh giao diện đạt chuẩn sản xuất, và các khung năng lực UX/UI chuẩn mực định hình cấu trúc kỹ năng của chuyên gia thiết kế trên thị trường lao động. Song song với việc lựa chọn đúng bộ công cụ, năng lực tự viết và tinh chỉnh một bộ skill UX/UI — từ cách cấu trúc tệp chỉ dẫn cho AI Agent đến cách trình bày bộ kỹ năng thuyết phục trong hồ sơ năng lực — quyết định trực tiếp chất lượng đầu ra của sản phẩm số.

Báo cáo này tổng hợp có hệ thống hai mảng tri thức trọng tâm từ hệ sinh thái skills.sh, kho tài nguyên của Vercel, Anthropic, OpenAI cùng các tổ chức nghiên cứu UX hàng đầu như Nielsen Norman Group (NN/g), Interaction Design Foundation (IxDF), UX Design Institute và LogRocket. Nội dung được tổ chức thành sáu phần: định vị hai chiều của bộ skill UX/UI, phân tích chi tiết các bộ AI Agent Skills UX/UI xuất sắc nhất, tổng hợp khung năng lực UX/UI chuẩn ngành cho con người, phương pháp luận viết AI Agent Skill UX/UI từ các bài hướng dẫn chuyên sâu, kỹ thuật viết và trình bày bộ kỹ năng UX/UI trên CV/Portfolio, và danh mục tổng hợp các liên kết nguồn tham khảo.

1. Bức Tranh Hai Chiều Về "Bộ Skill UX/UI Tốt" Trong Kỷ Nguyên Thiết Kế Tích Hợp AI

Trước đây, tri thức UX/UI chỉ tồn tại dưới dạng tài liệu hướng dẫn đọc hiểu cho con người hoặc các mẫu thiết kế tĩnh trong Figma. Khi các trợ lý lập trình AI như Claude Code, Cursor, Codex hay Gemini CLI tham gia trực tiếp vào quá trình dựng giao diện, khoảng trống ngữ cảnh ("blank slate problem") xuất hiện: mô hình ngôn ngữ lớn biết cú pháp HTML, CSS hay React, nhưng không tự biết hệ thống thiết kế (Design System), quy chuẩn truy cập WCAG hay ngôn ngữ thẩm mỹ riêng của từng sản phẩm. Tài liệu hướng dẫn của Vercel Knowledge Base nhấn mạnh rằng Agent Skills đóng vai trò như "khoảnh khắc npm của ngữ cảnh" — thay vì lặp lại các câu lệnh dài dòng trong mỗi phiên làm việc, đội ngũ đóng gói chuẩn mực UX/UI thành các gói kỹ năng tái sử dụng được.

Ở chiều ngược lại, các khảo sát từ Interaction Design Foundation (IxDF) ghi nhận rằng trí tuệ nhân tạo không thay thế tư duy thiết kế nền tảng mà làm tăng giá trị của các kỹ năng nhân bản và năng lực kết nối liên ngành. Do đó, đánh giá một "bộ skill UX/UI tốt" đòi hỏi phải xem xét cả hai trụ cột bổ trợ lẫn nhau được đối chiếu trong bảng dưới đây.

Chiều Phân Tích	Bộ AI Agent Skills UX/UI (SKILL.md)	Bộ Khung Năng Lực UX/UI Cho Chuyên Gia
Đối tượng thực thi	AI Coding Agents (Claude Code, Cursor, OpenAI Codex, Gemini CLI)	Nhà thiết kế sản phẩm, UI/UX Designer, Design Lead
Vấn đề cốt lõi cần giải quyết	Chống giao diện rập khuôn ("AI slop"), rò rỉ hiệu năng render và vi phạm chuẩn truy cập	Tránh học vẹt công cụ, định hình chiều sâu chuyên môn và chứng minh tác động kinh doanh
Cấu trúc đóng gói chuẩn	Thư mục chứa SKILL.md (YAML frontmatter + Markdown) kèm rules/, references/	Mô hình hình học (I/T/M/X-Shaped) kết hợp 6 nhóm kỹ năng cứng, mềm và sản phẩm
Cơ chế đánh giá chất lượng	Bộ quy tắc kiểm toán tĩnh (file:line), ngưỡng đo lường khách quan (Objective Gates)	Công thức tuyên bố thành tựu có số liệu định lượng và Case Study theo quy trình thực tế
Nguồn chuẩn mực tiêu biểu	skills.sh, vercel-labs/agent-skills, anthropics/skills, ux-ui-agent-skills	Nielsen Norman Group (NN/g), IxDF, UX Design Institute, LogRocket

Sự phân tách nhưng tương hỗ này cho thấy một nguyên lý quan trọng: chính những nguyên lý nền tảng về phân cấp thị giác, tâm lý học nhận thức và quy chuẩn truy cập của con người là chất liệu đầu vào để biên soạn nên các bộ AI Agent Skills UX/UI có độ chính xác cao. Phần tiếp theo sẽ đi sâu phân tích các bộ AI Agent Skills UX/UI đang được cộng đồng kỹ thuật đánh giá cao nhất.

2. Tổng Hợp Các Bộ AI Agent Skills UX/UI Hàng Đầu Trên Hệ Sinh Thái Mở

Dựa trên dữ liệu từ thư mục skills.sh, danh mục Skills Hub (skills-hub.ai), mdskills.ai và hệ sinh thái tổng hợp osforge, các bộ AI Agent Skills UX/UI hiệu quả nhất hiện nay được phân thành bốn nhóm chuyên biệt tùy theo mục tiêu từ định hình hệ thống thiết kế, kiểm toán mã nguồn đến hoàn thiện thẩm mỹ và tích hợp Figma.

2.1. Nhóm Bộ Skill Toàn Diện Về Design System Và Kiểm Định Tự Động

Đại diện tiêu biểu nhất cho nhóm này là ux-ui-agent-skills (được giới thiệu trên Skills Hub), một bộ sưu tập gồm 26 kỹ năng (với 19 kỹ năng nòng cốt trong gói cài đặt) được thiết kế để chuyển đổi AI Agent thành một kiến trúc sư thiết kế cấp cao. Điểm đột phá của bộ skill này nằm ở việc mã hóa tri thức thiết kế thành các tham số có thể kiểm chứng tự động: tích hợp chuẩn DTCG design tokens, thư viện 50 components, bộ quy chuẩn truy cập WCAG 2.2 từ mức AA đến AAA, kho tham chiếu 138 hệ thống thiết kế (design systems) và hỗ trợ sinh mã cho mọi framework frontend. Đặc biệt, ux-ui-agent-skills thiết lập 38 cổng kiểm định khách quan (objective gates) buộc quá trình build phải dừng và báo lỗi nếu vi phạm tiêu chuẩn thay vì để AI tự tuyên bố hoàn thành.

Cùng định hướng hệ thống hóa tri thức thiết kế dựa trên dữ liệu lớn, bộ ui-ux-pro-max (từ kho nextlevelbuilder/ui-ux-pro-max-skill, được tích hợp làm động cơ UI Design Intelligence trong osforge) cung cấp một hệ thống suy luận thiết kế đồ sộ gồm 161 quy tắc suy luận theo ngành hàng (industry reasoning rules), 161 bảng màu, 84 phong cách thiết kế và 73 cặp phông chữ (typographic pairs). Việc trang bị sẵn các ma trận lựa chọn này giúp AI Agent tránh việc chọn ngẫu nhiên bảng màu tím gradient đại trà mà đưa ra quyết định thị giác phù hợp với đặc thù từng lĩnh vực sản phẩm.

2.2. Nhóm Bộ Skill Kiểm Toán Giao Diện Và Kiến Trúc Frontend Của Vercel

Hệ sinh thái chính thức từ Vercel Labs (vercel-labs/agent-skills) và tài liệu Agent Skills của Vercel cung cấp nhóm kỹ năng tập trung vào tính đúng đắn kỹ thuật, khả năng truy cập và hiệu năng thực thi của giao diện web và di động:

* web-design-guidelines (skills.sh, ~941.6K lượt cài đặt): Đóng vai trò chuyên gia kiểm toán UI/UX tự động với hơn 100 quy tắc thuộc 11 danh mục gồm Accessibility (thuộc tính ARIA, HTML ngữ nghĩa, điều hướng bàn phím), Focus States (focus-visible), Forms (autocomplete, validation), Animation (prefers-reduced-motion), Typography (curly quotes, tabular-nums), Images (kích thước, alt, lazy loading), Performance (virtualization, layout thrashing), Navigation & State (deep-linking), Dark Mode & Theming, Touch & Interaction (touch-action) và Locale/i18n. Kỹ năng này được đánh giá đạt chỉ số 87/QI trên QAI, tách phần quy tắc chi tiết vào references/command.md và xuất kết quả rà soát ngắn gọn theo định dạng file:line.
* vercel-react-best-practices (skills.sh, ~959.0K lượt cài đặt): Đóng gói hơn 45 quy tắc phân loại theo 8 mức độ tác động nhằm loại bỏ waterfalls khi tải dữ liệu, tối ưu dung lượng bundle và ranh giới Server/Client Components trong React và Next.js.
* vercel-composition-patterns (~489.3K lượt cài đặt): Ngăn chặn tình trạng bùng nổ prop boolean (boolean prop proliferation) bằng cách hướng dẫn AI áp dụng mô hình Compound Components, nâng trạng thái (state lifting) và API thành phần có khả năng mở rộng.
* building-components (skills.sh): Tập trung chuyên sâu vào xây dựng UI component chuẩn khả năng truy cập, API lắp ghép (composable APIs) và hệ thống chủ đề (theming).
* ai-elements (được Nimble xếp vào nhóm khuyên dùng cho giao diện AI): Xây dựng trên nền shadcn/ui, cung cấp các thành phần giao diện chuẩn cho trải nghiệm hội thoại AI và Generative UI như streaming markdown, thẻ gọi công cụ (tool calls), hiển thị quá trình suy luận (reasoning) và tự động cuộn lịch sử tin nhắn.
* shadcn: Giúp AI Agent nhận thức được cấu trúc component, cấu hình và quy ước sẵn có trong dự án sử dụng shadcn/ui để sinh mã đồng bộ với design system nội bộ.
* vercel-react-view-transitions (~214.2K lượt cài đặt) và vercel-react-native-skills (~300.2K lượt cài đặt, 16 quy tắc): Hoàn thiện mảng hoạt họa chuyển trang theo View Transitions API (React 19) và tối ưu giao diện di động native trên React Native/Expo (FlashList, Reanimated, SafeAreaProvider).

2.3. Nhóm Bộ Skill Định Hình Thẩm Mỹ Thị Giác Và Chống "AI Slop"

Một trong những điểm yếu lớn nhất của AI khi thiết kế giao diện là tạo ra bố cục nhạt nhẽo, lặp lại. Ba bộ skill tiêu biểu giải quyết trực diện bài toán thẩm mỹ này gồm:

* frontend-design (anthropics/skills, ~1.2M lượt cài đặt): Được phát triển bởi Anthropic, đây là bộ quy tắc "gu thẩm mỹ được mã hóa" ("don't let the AI ship ugly UI"). Như bài phân tích của Vercel Academy chỉ ra, cấu trúc của frontend-design rất gọn nhẹ (chỉ gồm SKILL.md và tệp license, không dùng thư mục references/), tập trung ép AI định hình bảng màu, tỷ lệ chữ (typography scaling), nhịp điệu khoảng trắng và phân cấp thị giác trước khi viết mã CSS/Tailwind.
* taste-skill / design-taste-frontend (Leonxlnx/taste-skill, ~862.2K lượt cài đặt): Cung cấp hệ thống kiểm soát thẩm mỹ định lượng thông qua ba nút vặn điều chỉnh (three adjustable dials): DESIGN_VARIANCE, MOTION_INTENSITY và VISUAL_DENSITY. Bộ skill này thiết lập ba chế độ thẩm mỹ theo dự án (Editorial Minimalist, Industrial Brutalist và Soft Premium), đi kèm các quy tắc chống "AI slop", kỹ thuật scrollytelling bằng GSAP, bố cục Bento 2.0, thẻ viền kép (double-bezel cards) và hiệu ứng vật lý vi mô (micro-physics).
* ui-design (uxpilot-ai/frontend-design-skill, ~239.9K lượt cài đặt): Một trong những kỹ năng thiết kế UI độc lập có lượng cài đặt cao trên bảng xếp hạng skills.sh, hỗ trợ AI Agent cấu trúc màn hình giao diện người dùng hoàn chỉnh.

2.4. Nhóm Bộ Skill Tích Hợp Figma, Hệ Sinh Thái UI Và Ứng Dụng Apple

Đối với quy trình chuyển đổi thiết kế từ công cụ đồ họa sang mã nguồn hoặc phát triển trên các nền tảng chuyên biệt, thư mục Agent Skill Index và Skills Hub ghi nhận các bộ skill nổi bật sau:

* Bộ đôi Figma của OpenAI (Codex): Bao gồm openai/figma (kết nối máy chủ Figma MCP để trích xuất ngữ cảnh thiết kế trực tiếp) và openai/figma-implement-design (chuyển hóa bản thiết kế Figma thành mã nguồn giao diện sẵn sàng cho sản xuất).
* Preline UI (Skills Hub): Bộ gồm 2 kỹ năng chính chủ giúp tạo, xem trước và kiểm định các chủ đề Preline Tailwind CSS (light/dark tokens và khớp màu thương hiệu).
* Web Quality Skills (Skills Hub): Bộ 6 kỹ năng kiểm toán hiệu năng, khả năng truy cập, SEO và Core Web Vitals dựa trên tiêu chuẩn Lighthouse.
* Nhóm UI Di động Native (iOS): Gồm ShipSwift (Skills Hub, bộ 3 kỹ năng kèm thư viện component SwiftUI tích hợp hoạt họa, Metal shaders và biểu đồ) và SwiftUI Agent Skill (Skills Hub, bộ 2 kỹ năng của Antoine van der Lee về thực hành chuẩn SwiftUI cho iOS 26+ và ngôn ngữ thiết kế Liquid Glass).

Bảng dưới đây tổng hợp các bộ AI Agent Skills UX/UI xuất sắc nhất để đội ngũ kỹ thuật đối chiếu và lựa chọn theo nhu cầu dự án.

Tên Bộ Skill / Skill Tiêu Biểu	Kho Nguồn / Tác Giả	Quy Mô & Thông Số Cốt Lõi	Điểm Mạnh Khác Biệt	Kịch Bản Áp Dụng Tối Ưu
ux-ui-agent-skills	ux-ui-agent-skills (Skills Hub)	26 skills, 50 components, 138 design systems, 38 objective gates	Chuẩn DTCG tokens, WCAG 2.2 AA–AAA, chặn build nếu lỗi	Dự án cần Design System chặt chẽ và kiểm định tự động cao
ui-ux-pro-max	nextlevelbuilder/ui-ux-pro-max-skill	161 industry rules, 161 palettes, 84 styles, 73 cặp font	Hệ thống suy luận thẩm mỹ theo từng ngành hàng cụ thể	Khởi tạo giao diện mới cần phối màu và phong cách có cơ sở
frontend-design	anthropics/skills	~1.2M installs; cấu trúc tối giản chỉ gồm SKILL.md	Ép AI thiết kế hệ thống thị giác trước khi viết mã UI	Tạo landing page, web prototype có bản sắc, tránh rập khuôn
taste-skill (design-taste-frontend)	Leonxlnx/taste-skill	~862.2K installs; 3 dials, 3 aesthetic modes	Điều chỉnh trực tiếp độ biến thiên, mật độ và chuyển động	Thiết kế giao diện cao cấp (Brutalist, Editorial, Soft Premium)
web-design-guidelines	vercel-labs/agent-skills	~941.6K installs; 100+ rules (11 nhóm); 87/QI	Quét tĩnh WCAG, focus, form, typography theo chuẩn file:line	Kiểm toán UI/UX và khả năng truy cập trước khi merge code
vercel-react-best-practices & composition-patterns	vercel-labs/agent-skills	~959K & ~489K installs; 45+ rules hiệu năng	Tối ưu RSC, loại bỏ waterfall, áp dụng Compound Components	Phát triển và tái cấu trúc ứng dụng React/Next.js quy mô lớn
ai-elements & building-components	Vercel (ai-elements, components.build)	Tích hợp shadcn/ui, Vercel AI SDK	Sẵn giao diện streaming markdown, tool calls, reasoning UI	Xây dựng sản phẩm AI Chat và Generative UI
openai/figma & figma-implement-design	openai/skills (Codex)	Kết nối Figma MCP Server	Đọc trực tiếp design context từ Figma để sinh code	Quy trình Design-to-Code đồng bộ từ tệp thiết kế Figma
Web Quality Skills & ShipSwift	Skills Hub (web-quality, shipswift)	6 kỹ năng Lighthouse; 3 kỹ năng SwiftUI	Kiểm toán Core Web Vitals và dựng giao diện iOS/Shaders	Tối ưu chất lượng web tổng thể hoặc phát triển app iOS native

Tuy nhiên, các bộ skill cho AI Agent chỉ thực sự phát huy tối đa giá trị khi được dẫn dắt bởi những chuyên gia nắm vững nguyên lý thiết kế cốt lõi. Phần tiếp theo chuyển sang hệ quy chiếu thứ hai: cấu trúc bộ kỹ năng UX/UI chuẩn mực dành cho con người.

3. Tổng Hợp Khung Năng Lực & Bộ Kỹ Năng UX/UI Chuẩn Mực Cho Chuyên Gia Thiết Kế

Dựa trên tài liệu tổng hợp chuyên ngành cùng các nghiên cứu của LogRocket, IxDF và NN/g, năng lực của một chuyên gia UX/UI không phải là danh sách rời rạc các phần mềm mà là một cấu trúc cân bằng giữa chiều sâu chuyên môn, kỹ năng mềm và tư duy sản phẩm.

3.1. Bốn Mô Hình Hình Học Định Hình Bộ Kỹ Năng (Skillset Archetypes)

Theo phân tích của LogRocket, năng lực của một nhà thiết kế được phân bổ theo chiều sâu và chiều rộng qua bốn mô hình hình học sau:

* I-Shaped (Chuyên gia ngách): Đào sâu tuyệt đối vào một kỹ năng đơn lẻ (ví dụ: chỉ thiết kế UI thị giác hoặc chỉ làm nghiên cứu định lượng). Mô hình này đạt tốc độ và chất lượng thực thi ngách rất cao nhưng gặp khó khăn khi phối hợp liên ngành hoặc lấp khoảng trống cho nhóm.
* T-Shaped (Chuẩn mực vàng tại các công ty sản phẩm): Sở hữu chiều sâu chuyên môn ở một lĩnh vực nòng cốt (như Interaction Design hoặc Visual Design) kết hợp với nền tảng vững chắc ở các kỹ năng phụ trợ như User Research, Kiến trúc thông tin, Tâm lý học hành vi và hiểu biết kỹ thuật cơ bản. Cả MindX và các tập đoàn công nghệ đều coi đây là mô hình tiêu chuẩn để phối hợp hiệu quả với lập trình viên và Product Manager trong quy trình Agile.
* M-Shaped / N-Shaped / Comb-Shaped (Đa chuyên môn): Phát triển trình độ trên mức trung bình ở từ 2 đến 4+ lĩnh vực (ví dụ: vừa giỏi nghiên cứu, vừa vững thiết kế thương hiệu và dựng prototype). Mô hình này đặc biệt phù hợp với các startup hoặc nhóm sản phẩm nhỏ nơi một người cần đảm nhiệm nhiều vai trò, dù tiềm ẩn rủi ro phân tán năng lượng nếu thiếu kiểm soát.
* X-Shaped (Nhà kết nối chiến lược): Có nền tảng tốt ở mọi khâu nhưng thế mạnh vượt trội nằm ở khả năng kết nối các điểm chạm (connecting the dots) — biết khi nào cần dùng phương pháp nghiên cứu nào, cách chia sẻ tri thức giữa dữ liệu và thiết kế, và tối ưu quy trình DesignOps ở cấp độ lãnh đạo.

3.2. Tỷ Trọng Kỹ Năng Thực Tế Theo Khảo Sát Tuyển Dụng Toàn Cầu Của IxDF

Một dữ liệu thực nghiệm có giá trị định hướng cao từ khảo sát toàn cầu của Interaction Design Foundation (IxDF) cho thấy sự khác biệt rõ rệt giữa kỳ vọng của nhà tuyển dụng và sự tập trung của người học. Khi được hỏi về 3 kỹ năng quan trọng nhất ở ứng viên UX, 73% nhà quản lý tuyển dụng lựa chọn Kỹ năng Giao tiếp (Communication) và Giải quyết vấn đề (Problem Solving), 61% lựa chọn Hiểu biết về Nguyên lý Thiết kế (Gestalt, HCI, Usability Heuristics), trong khi chỉ có 13% chọn Sự thành thạo công cụ thiết kế (Figma, XD) và 0% xếp lập trình hay phân tích dữ liệu vào nhóm 3 ưu tiên hàng đầu. Ngoài ra, 74% nhà tuyển dụng sử dụng bài kiểm tra giải quyết vấn đề thực tế (design challenges) để đánh giá tư duy ứng viên thay vì chỉ nhìn vào thao tác phần mềm.

3.3. Cấu Trúc 6 Nhóm Kỹ Năng UX/UI Công Nghiệp Và Lộ Trình Thực Hành Nền Tảng

Tổng hợp từ chuẩn ngành và chương trình đào tạo chuyên sâu như UI Design Foundation & Practice (6 module thực hành) và UX Design Institute, một bộ kỹ năng UX/UI hoàn chỉnh được phân rã thành sáu nhóm cụ thể trong bảng dưới đây.

Nhóm Kỹ Năng	Thành Phần Kỹ Năng Cốt Lõi	Trọng Tâm Thực Hành & Ứng Dụng
1. Core UI Skills (Thị giác & Hệ thống)	Visual Hierarchy, Typography Scale, Functional Color Systems, 4/8-pt Grid & Spacing, Component States (hover, active, disabled, loading, empty), Responsive Breakpoints	Thiết kế dựa trên lý do và tâm lý học nhận thức (scanning patterns), kiểm soát ánh sáng, chiều sâu và tính nhất quán trên web/mobile
2. Core UX Skills (Nghiên cứu & Cấu trúc)	Qualitative/Quantitative User Research, Information Architecture, Personas, Customer Journey Map, User Flows, Wireframing, Prototyping, Usability Testing	Phát hiện đúng điểm đau người dùng, kiểm định giả định bằng dữ liệu thực và chuyển hóa yêu cầu phức tạp thành Use Cases
3. Design System & Ops	Figma Auto-layout, Variables, Design Tokens, Component Libraries, Documentation, Developer Handoff, No-code/Low-code (Framer)	Chuẩn hóa thư viện dùng lại, thu hẹp khoảng cách giữa thiết kế và kỹ sư phần mềm, tăng tốc độ bàn giao sản phẩm
4. Accessibility & Standards	WCAG 2.1/2.2 AA/AAA, Color Contrast, Touch Targets, Keyboard Navigation, Screen Reader Compatibility	Bảo đảm mọi đối tượng người dùng đều tiếp cận được sản phẩm số và đáp ứng quy chuẩn pháp lý
5. Soft & Human Skills	Communication, Storytelling, Problem Solving, Collaboration, Empathy, Presentation & Design Rationale	Lắng nghe không định kiến khi phỏng vấn, bảo vệ giải pháp thiết kế trước stakeholders và cộng tác đa chức năng
6. Product & AI Alignment	Product Thinking, Data Analytics, A/B Testing, ROI Assessment, AI Design Tools & Workflows	Gắn kết quyết định thiết kế với chỉ số chuyển đổi/giữ chân và tận dụng AI tăng tốc nghiên cứu, tạo mẫu thử

Khi đã xác định rõ những kỹ năng UX/UI cốt lõi cần có, câu hỏi tiếp theo đặt ra là làm thế nào để viết và đóng gói bộ kỹ năng đó một cách hiệu quả nhất — trước hết là dưới dạng SKILL.md để dạy AI Agent thực thi chuẩn xác.

4. Phương Pháp Luận & Bài Viết Hướng Dẫn Cách Viết Bộ Agent Skill UX/UI Chuẩn SKILL.md

Để tự xây dựng hoặc tùy biến (adapt) một bộ skill UX/UI cho AI Agent hoạt động ổn định, không gây tràn ngữ cảnh và không bị AI phớt lờ, các bài hướng dẫn chuyên sâu từ Vercel Academy (Explore Real Skills), Vercel Knowledge Base, Agent Skills Specification, Creative Tim, Viblo và bài viết What Is Progressive Disclosure in AI Agent Design? trên MindStudio đã đúc kết một hệ thống quy chuẩn viết skill chặt chẽ.

4.1. Kiến Trúc Nạp Động Tăng Dần (Progressive Disclosure) 3 Tầng Và Phân Tách AGENTS.md

Nguyên lý sống còn khi viết Agent Skill là không bao giờ nạp toàn bộ hàng nghìn dòng hướng dẫn vào bộ nhớ ngay từ đầu. Kiến trúc Progressive Disclosure chia kỹ năng thành ba tầng tiếp cận nối tiếp, giúp giảm từ 10 đến 15 lần lượng token ở giai đoạn khởi tạo:

1. Tầng Khám Phá (Discovery Layer — Metadata): Chỉ chứa name và description trong khối YAML frontmatter (giới hạn khoảng 100 token hoặc dưới 250 ký tự để tối ưu). Toàn bộ danh mục skill có thể nằm sẵn trong ngữ cảnh hệ thống mà không gây tốn kém.
2. Tầng Thực Thi (Activation Layer — SKILL.md): Chỉ được tải vào ngữ cảnh khi câu lệnh của người dùng khớp với phần mô tả của skill. Chuẩn kỹ thuật quy định phần thân SKILL.md phải dưới 500 dòng (tương đương dưới 5.000 token).
3. Tầng Tài Nguyên (Execution Layer — references/, rules/, scripts/): Các tài liệu tham khảo dài, bảng kiểm tra WCAG, mẫu Design Tokens hoặc script kiểm định chỉ được đọc khi bước thực thi cụ thể trong SKILL.md yêu cầu, và chỉ nên liên kết ở độ sâu một cấp thư mục bằng đường dẫn tương đối.

Cần phân biệt rõ vai trò giữa Skills và AGENTS.md theo khuyến nghị của Vercel: những quy chuẩn mang tính bất biến của dự án (như cấu trúc thư mục cố định, quy tắc an ninh luôn áp dụng) thuộc về AGENTS.md (tầng ngoài luôn bật); trong khi các quy trình UX/UI theo tác vụ (như kiểm toán WCAG, sinh component theo Design System) nên được đóng gói thành SKILL.md để nạp theo điều kiện.

Cấu trúc thư mục chuẩn của một bộ skill UX/UI theo khuyến nghị của Anthropic và Vercel được tổ chức như sau:

my-ux-ui-skill/
├── SKILL.md              # Bắt buộc: YAML frontmatter + quy trình cốt lõi (< 500 dòng)
├── rules/                # Tùy chọn: từng tệp quy tắc nhỏ (ví dụ: color-contrast.md)
├── references/           # Tùy chọn: tài liệu dài, checklist WCAG, bảng mẫu tokens
├── scripts/              # Tùy chọn: script kiểm tra tĩnh tự động (lint, token validator)
└── assets/               # Tùy chọn: mẫu cấu hình, bảng màu, template mẫu


Về an toàn vận hành, Vercel lưu ý cần coi skill như mã nguồn thực thụ: luôn đọc kỹ nội dung trước khi cài đặt, đặc biệt kiểm tra thư mục scripts/ vì các kịch bản tại đây có thể thực thi trực tiếp lệnh hệ thống.

4.2. Thiết Kế YAML Frontmatter Và "Routing Hook" Kích Hoạt Chính Xác

Theo đặc tả di động tại Agent Skills Specification, khối YAML đầu tệp hỗ trợ sáu trường chuẩn: name (bắt buộc, 1–64 ký tự chữ thường, số và dấu gạch ngang, phải trùng tên thư mục chứa), description (bắt buộc, 1–1.024 ký tự), cùng bốn trường tùy chọn là license, compatibility, metadata và allowed-tools. Để giữ skill chạy được trên mọi nền tảng (Claude Code, Cursor, Codex, Gemini CLI, OpenCode), tác giả nên giữ đúng sáu trường chuẩn này (tránh đưa các trường mở rộng độc quyền của riêng một công cụ vào skill dùng chung) và kiểm tra tính hợp lệ bằng thư viện skills-ref qua lệnh skills-ref validate.

Điểm quyết định việc AI có gọi đúng skill UX/UI hay không nằm ở trường description. Bài hướng dẫn của Vercel và Viblo nhấn mạnh: hãy viết description như một luật định tuyến (routing hook), không phải một tiêu đề chung chung. Một mô tả tốt phải nêu rõ skill làm gì và khi nào sử dụng (trigger phrases) để hỗ trợ cả lệnh gọi trực tiếp (explicit invocation) lẫn kích hoạt ngữ nghĩa tự động (implicit invocation). Ví dụ minh họa sự khác biệt giữa cách viết yếu và cách viết chuẩn:

* Cách viết kém (mơ hồ, dễ thất bại khi định tuyến): "Hỗ trợ thiết kế UX/UI và làm đẹp giao diện."
* Cách viết chuẩn (rõ phạm vi, chứa từ khóa kích hoạt): "Kiểm toán và thiết kế giao diện web theo hệ thống Design Tokens (8pt grid, typography scale) và chuẩn truy cập WCAG 2.2 AA. Kích hoạt khi người dùng yêu cầu 'thiết kế UI', 'review giao diện', 'check accessibility' hoặc xây dựng component React/Tailwind."

4.3. Tiêu Chuẩn Chất Lượng Và Phương Pháp Viết Phần Thân SKILL.md Cho UX/UI

Tổng hợp từ 4 tiêu chuẩn chất lượng của Agent Skill Index (Clarity & Precision, Focused Scope, Safety & Reliability, Proven Examples), bài viết Treat System Prompts as Code của MindStudio và các bộ skill UX/UI thành công (vercel-react-best-practices, web-design-guidelines, taste-skill, ux-ui-agent-skills), một tệp SKILL.md UX/UI chất lượng cao cần tuân thủ năm nguyên tắc biên soạn sau:

1. Thiết kế từ đầu ra (Design Around Outputs, Not Inputs): Thay vì nhồi nhét mọi lý thuyết UX vào prompt, hãy xác định chính xác đầu ra mong muốn (ví dụ: bảng báo cáo lỗi theo định dạng file:line, mã component kèm đủ 5 trạng thái UI, hoặc tệp tokens JSON chuẩn DTCG) rồi thiết kế các bước tối thiểu để đạt đầu ra đó.
2. Sử dụng câu lệnh mệnh lệnh (Imperative Instructions) và cấu trúc cứng: LLM là hệ thống xác suất, do đó tránh dùng các từ mơ hồ như "try to" (cố gắng) hay "maybe" (có thể). Hãy dùng động từ trực tiếp ("Audit", "Generate", "Verify") kết hợp danh sách đánh số từng bước (numbered checklist), cây quyết định (decision tree) và lược đồ đầu ra tường minh.
3. Đưa vào ít nhất hai ví dụ thực tế (Proven Examples) và cặp Bad / Good: Theo Vercel Academy và Agent Skill Index, mỗi quy tắc nên ghép cặp ví dụ mã sai (Bad) và mã chuẩn (Good). Với skill UX/UI, hãy kèm các ví dụ cụ thể về lỗi phổ biến (như dùng <div> làm nút bấm, thiếu prefers-reduced-motion, hoặc đặt sai tỷ lệ tương phản màu) cùng cách sửa chuẩn để neo hành vi của Agent.
4. Tích hợp cơ chế kiểm soát định lượng (Dials & Objective Gates): Học hỏi từ taste-skill và ux-ui-agent-skills, thay vì chỉ bảo AI "thiết kế cho đẹp", hãy định nghĩa các tham số cấu hình rõ ràng (như mật độ thông tin, phong cách thiết kế, hệ lưới 4/8-point) và một bảng kiểm nghiệm thu cuối quy trình (Done-When / Quality Checklist) bắt buộc AI tự rà soát hoặc hỏi xác nhận trước các thay đổi rủi ro.
5. Tránh Anti-Pattern "God Skill": Bài viết trên Viblo cảnh báo lỗi nghiêm trọng nhất là nhồi nhét mọi khâu (từ nghiên cứu người dùng, viết nội dung UX Writing, thiết kế hệ thống màu đến tối ưu hiệu năng React và kiểm thử Playwright) vào chung một tệp SKILL.md khổng lồ. Khi phần thân phình to, các chỉ dẫn sẽ triệt tiêu lẫn nhau. Giải pháp là chia thành các skill đơn nhiệm có thể xâu chuỗi (chain): ux-research-synthesis \rightarrow ui-design-system \rightarrow web-design-guidelines (audit).

Từ phương pháp viết skill cho AI Agent, phần tiếp theo chuyển sang cách viết và trình bày bộ kỹ năng UX/UI trong hồ sơ chuyên môn (CV và Portfolio) dành cho con người đánh giá.

5. Phương Pháp Luận & Bài Viết Hướng Dẫn Cách Viết Bộ Kỹ Năng UX/UI Trên CV Và Portfolio

Ở góc độ nghề nghiệp chuyên gia, việc viết bộ skill UX/UI trên CV/Resume và Portfolio là bài toán tối ưu hóa nhận thức cho nhà tuyển dụng và hệ thống lọc hồ sơ tự động (ATS). Các bài viết chuẩn mực từ Nielsen Norman Group (NN/g), UX Design Institute, IxDF và tài liệu tổng hợp UX/UI chuyên ngành thiết lập các quy tắc thực thi cụ thể.

5.1. Nguyên Tắc Viết Kỹ Năng Trên CV/Resume: "Skills in Context"

Nghiên cứu theo dõi chuyển động mắt (eye-tracking) cho thấy nhà tuyển dụng chỉ dành 6 đến 7 giây để quét một bản Resume theo mô hình chữ F. Điều này dẫn đến hai yêu cầu bắt buộc: đặt các kỹ năng quan trọng nhất sát lề trái ở nửa trên trang, và tuyệt đối từ bỏ thói quen liệt kê từ khóa khô khan hoặc vẽ thanh phần trăm kỹ năng cảm tính (ví dụ: "Figma 90%").

Thay vào đó, phương pháp Ngữ cảnh hóa kỹ năng (Skills in Context) yêu cầu gắn chặt kỹ năng vào từng dòng mô tả thành tựu cụ thể theo công thức:

\text{Tuyên bố kỹ năng chuẩn} = [\text{Động từ hành động}] + [\text{Kết quả định lượng}] + [\text{Bối cảnh dự án}] + \text{bằng cách sử dụng} + [\text{Kỹ năng / Công cụ}]

Bên cạnh đó, hướng dẫn của UX Design Institute nhấn mạnh ba nguyên tắc bổ trợ khi viết CV UI Designer: luôn tùy biến danh sách kỹ năng khớp với mô tả công việc (JD) cụ thể, phân nhóm rõ ràng (Core UI Skills, UI Tools, Soft Skills, và nhóm kỹ năng cộng thêm như HTML/CSS/UX Writing), và sử dụng bố cục một cột sạch sẽ ở định dạng .docx hoặc PDF chuẩn để tránh làm lỗi hệ thống lọc tự động ATS.

5.2. Quy Trình 5 Bước Và Cấu Trúc 7 Thành Phần Viết Case Study Cho Portfolio

Bài viết 5 Steps to Creating a UX-Design Portfolio của Rachel Krause trên NN/g (dựa trên khảo sát 204 nhà quản lý tuyển dụng UX) chỉ rõ sai lầm phổ biến nhất là biến Portfolio thành bộ sưu tập ảnh chụp màn hình bóng bẩy ("shiny artifacts"). Nhà tuyển dụng muốn nhìn thấy quá trình tư duy thực tế (kể cả sự lộn xộn và các phương án bị loại bỏ) thông qua quy trình 5 bước: (1) Kiểm kê toàn bộ dự án theo giá trị mang lại và điểm khác biệt cá nhân, (2) Viết bài Case Study có cấu trúc, (3) Chọn định dạng phù hợp (Web-based dễ tìm kiếm, PDF/Slide dễ tùy biến theo từng công việc, hoặc bản cứng khi phỏng vấn), (4) Thiết kế khung mẫu đồng nhất, và (5) Thu thập phản hồi để lặp lại (iterate).

Theo NN/g, mỗi Case Study chứng minh bộ kỹ năng UX/UI cần hội đủ 7 thành phần cốt lõi:

1. Vấn đề hoặc giả thuyết ban đầu: Bài toán người dùng/kinh doanh xuất phát từ đâu (ví dụ: người dùng không nhận ra nơi cài đặt thông báo).
2. Vai trò cụ thể và cách phối hợp nhóm: Bạn là UI/UX duy nhất hay phối hợp trong nhóm Agile gồm bao nhiêu Dev, PO, QA.
3. Quá trình tìm ra giải pháp: Kỹ năng nghiên cứu nào (usability testing, phỏng vấn) đã dẫn tới quyết định thiết kế.
4. Cách giải pháp giải quyết vấn đề: Sự cải thiện về khả năng tìm thấy hoặc hoàn thành tác vụ trong vòng kiểm thử tiếp theo.
5. Thách thức và các phương án không được chọn: Giải thích rõ vì sao một ý tưởng mẫu thử bị loại bỏ (ví dụ: modal gây phiền toái cho tác vụ chính).
6. Tác động tới người dùng và doanh nghiệp: Các chỉ số đo lường thực tế (ví dụ: doanh số tăng 15%, điểm hài lòng tăng).
7. Bài học rút ra: Sự trưởng thành về phương pháp làm việc (ví dụ: kiểm thử prototype trước khi tốn công sức lập trình).

Bảng dưới đây đối chiếu sự khác biệt giữa cách trình bày bộ kỹ năng UX/UI thiếu hiệu quả và cách trình bày chuẩn mực theo khuyến nghị của các tổ chức chuyên ngành.

Tiêu Chí Trình Bày	Cách Viết Kém / Cần Loại Bỏ	Cách Viết Tối Ưu Theo Chuẩn Chuyên Ngành
Biểu diễn trình độ kỹ năng	Dùng thanh phần trăm (Figma 90%), biểu đồ sao hoặc chấm tròn cảm tính	Bỏ hoàn toàn thang điểm tự phong; chứng minh qua ngữ cảnh dự án và kết quả đầu ra
Mô tả kinh nghiệm trên CV	"Chịu trách nhiệm vẽ wireframe và thiết kế giao diện ứng dụng di động"	"Tái thiết kế luồng onboarding bằng Figma & Usability Testing, nâng tỷ lệ hoàn tất từ 48% lên 67%"
Cách sắp xếp từ khóa kỹ năng	Nhồi nhét danh sách dài 30–40 từ khóa không phân loại ở cuối trang	Chia nhóm mạch lạc (Core UI, Core UX, Design System, Accessibility, Soft Skills) ở nửa trên trang
Trình bày dự án Portfolio	Chỉ đăng ảnh màn hình UI hoàn chỉnh kèm vài dòng mô tả chung chung	Xây dựng Case Study 7 bước: Vấn đề \rightarrow Vai trò \rightarrow Quá trình & Thử nghiệm \rightarrow Phương án bị loại \rightarrow Kết quả định lượng
Xử lý dự án bảo mật (NDA)	Bỏ qua không đưa vào hoặc để trống hoàn toàn không giải thích	Tổng quát hóa thông tin nhận diện, ẩn dữ liệu nhạy cảm nhưng vẫn giữ nguyên quy trình tư duy và vai trò

Việc kết hợp cả hai năng lực — tự viết bộ skill chuẩn cho AI Agent và trình bày bộ kỹ năng thuyết phục cho nhà tuyển dụng — giúp chuyên gia UX/UI làm chủ trọn vẹn quy trình sản xuất sản phẩm số hiện đại. Phần cuối cùng tổng hợp đầy đủ các liên kết nguồn để phục vụ tra cứu trực tiếp.

6. Danh Mục Tổng Hợp Các Bộ Skills Và Bài Viết Tham Khảo Trọng Tâm

Bảng dưới đây phân loại toàn bộ các bộ skills UX/UI tiêu biểu và các bài viết phương pháp luận cốt lõi có trong hệ thống nguồn dữ liệu kèm đường dẫn truy cập trực tiếp.

Phân Nhóm Tài Nguyên	Tên Bộ Skill / Tiêu Đề Bài Viết	Nguồn / Tác Giả	Đường Dẫn Tham Khảo Chính Thức
Bộ AI Agent Skills UX/UI	ux-ui-agent-skills (26 skills, DTCG, WCAG 2.2)	Skills Hub	https://skills-hub.ai/sources/ux-ui-agent-skills
Bộ AI Agent Skills UX/UI	ui-ux-pro-max-skill (161 rules, 161 palettes)	nextlevelbuilder (GitHub)	https://github.com/nextlevelbuilder/ui-ux-pro-max-skill
Bộ AI Agent Skills UX/UI	frontend-design (Anthropic UI Aesthetics)	Anthropic (anthropics/skills)	https://skills.sh/anthropics/skills/frontend-design
Bộ AI Agent Skills UX/UI	taste-skill / design-taste-frontend	Leonxlnx (GitHub)	https://github.com/Leonxlnx/taste-skill
Bộ AI Agent Skills UX/UI	web-design-guidelines & vercel-react-best-practices	Vercel Labs (agent-skills)	https://github.com/vercel-labs/agent-skills
Bộ AI Agent Skills UX/UI	Agent Skills - Design & UI (building-components, json-render)	Vercel Docs	https://vercel.com/docs/agent-resources/skills
Bộ AI Agent Skills UX/UI	15 Best Vercel Skills by Use Case (ai-elements, shadcn)	Nimble	https://www.nimbleway.com/blog/vercel-skills-by-use-case
Bộ AI Agent Skills UX/UI	openai/figma & openai/figma-implement-design	OpenAI Codex (openai/skills)	https://github.com/openai/skills/tree/main/skills/.curated/figma
Bộ AI Agent Skills UX/UI	osforge (177 skills & Bundled UI Subsystems)	plocemourasouza (GitHub)	https://github.com/plocemourasouza/osforge/blob/main/claude-code/SKILLS.md
Bộ AI Agent Skills UX/UI	Web Quality Skills, Preline UI, ShipSwift, SwiftUI	Skills Hub	https://skills-hub.ai/sources
Hướng dẫn viết AI Agent Skill	Explore Real Skills (Phân tích SKILL.md thực tế)	Vercel Academy	https://vercel.com/academy/agent-friendly-apis/explore-real-skills
Hướng dẫn viết AI Agent Skill	Agent Skills: Creating, Installing, and Sharing Reusable Agent Context	Vercel Knowledge Base	https://vercel.com/kb/guide/agent-skills-creating-installing-and-sharing-reusable-agent-context
Hướng dẫn viết AI Agent Skill	What Are AI Agent Skills? A Practical Guide to SKILL.md	Creative Tim	https://www.creative-tim.com/blog/ai-agent/what-are-ai-agent-skills-a-practical-guide-to-skillmd
Hướng dẫn viết AI Agent Skill	Agent Skills là gì? Giải thích về các khung tác nhân AI dạng mô-đun	Infinity (Viblo)	https://viblo.asia/p/agent-skills-la-gi-giai-thich-ve-cac-khung-tac-nhan-ai-dang-mo-dun-infinity-bA468R99LKv
Hướng dẫn viết AI Agent Skill	Agent Skills Specification & skills-ref	Agent Skills Foundation	https://agentskills.io/specification
Hướng dẫn viết AI Agent Skill	skill-creator (Meta-skill viết kỹ năng chuẩn)	Anthropic (skills.sh)	https://skills.sh/anthropics/skills/skill-creator
Hướng dẫn viết AI Agent Skill	Skills Best Practices (by Minko Gechev)	Skills Hub	https://skills-hub.ai/sources/skills-best-practices
Khung kỹ năng & Viết CV/Portfolio	Defining your UX skillset: T-shaped vs. I-shaped vs. M-shaped vs. X-shaped	Bart Krawczyk (LogRocket)	https://blog.logrocket.com/ux-design/t-shaped-vs-i-shaped-vs-m-shaped-vs-x-shaped/
Khung kỹ năng & Viết CV/Portfolio	5 Steps to Creating a UX-Design Portfolio	Rachel Krause (NN/g)	https://www.nngroup.com/articles/ux-design-portfolios/
Khung kỹ năng & Viết CV/Portfolio	Key Soft Skills to Succeed as a UX Designer	Interaction Design Foundation (IxDF)	https://ixdf.org/literature/article/key-soft-skills-to-succeed-as-a-ux-designer
Khung kỹ năng & Viết CV/Portfolio	How to write a UI designer CV: Template and best practices	Louise Bruton (UX Design Institute)	https://www.uxdesigninstitute.com/blog/ui-designer-cv-template/
Khung kỹ năng & Viết CV/Portfolio	UX / UI Design Library: Master AI Design Tools and Methods	Interaction Design Foundation (IxDF)	https://ixdf.org/library
Khung kỹ năng & Viết CV/Portfolio	UI Design Foundation & Practice (6 Modules thực hành)	Trương Đình Huy	https://www.dinhhuy.design/ui-design-foundation
Khung kỹ năng & Viết CV/Portfolio	Khóa học UI/UX Design từ cơ bản đến nâng cao (Lộ trình T-shaped)	MindX	https://web.mindx.edu.vn/uiuxt-shape
