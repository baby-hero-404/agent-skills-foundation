# Research: Quyết định UI pattern từ 6 design system lớn cho `ux-ui-design-review`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4 (Adapt, `packs/engineering/`) và mục 5 (Research & Review Requirements; Core vs Extension Boundary) |
| Đầu vào | [SKILL.md](../../packs/engineering/ux-ui-design-review/SKILL.md) (0.6.1), 4 file `references/`, [spec.md](../openspecs/ux-ui-design-review-platforms/spec.md) (D1–D10), [ux-ui-platforms.md](ux-ui-platforms.md), [ux-ui-design-knowledge.md](ux-ui-design-knowledge.md) (chờ duyệt; không lặp lại `K1–K27`) |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-28) |
| Ngày kiểm nguồn | `2026-12-28` |
| Nguồn đã mở | 50 trang/JSON chính thức đọc được nội dung đầy đủ từ 6 hệ thống (một số mục trong mục 5 gộp 2–3 trang cùng họ; các trang JS SPA không đọc được ghi riêng ở mục 4 và cuối mục 5) |

> **Ranh giới:** Chỉ rút **lý do và điều kiện quyết định** (không lấy màu, font, spacing hay phong cách thương hiệu). Điều chỉ có 1 nguồn ghi rõ *"quy ước của X"*. Nội dung theo ngành (bán hàng/merchant admin, e-commerce...) đánh dấu **extension**. Không lặp lại ngưỡng accessibility/đơn vị đã có ở `ux-ui-platforms.md` hay quy tắc nhận thức `K1–K27`.

---

## 1. Kết luận và trạng thái 6 design system

**Trả lời ngắn:** Cả 6 hệ thống **đồng thuận mạnh** về ranh giới giữa modal/overlay và trang riêng (không lồng modal, không nhồi bảng/luồng phức tạp vào modal), về *progressive disclosure* trong form dài và onboarding tùy chọn có thể bỏ qua. **Bất đồng rõ nhất** rơi vào 4 điểm mang dấu ấn nền tảng và loại sản phẩm: (1) **lưu tự động vs thanh Save/Discard** ở Settings (Windows áp ngay vs Polaris dùng Save Bar), (2) **số phận Drawer/Side panel** (Atlassian lên kế hoạch deprecate `Drawer` sang `Modal`, trái với Carbon/Fluent/Apple nonmodal sheet), (3) **thứ tự nút chính/phụ trong dialog** (Windows đặt nút *"do it"* bên trái, Atlassian cấm đặt nút chính bên trái), và (4) **đánh dấu *required* vs *optional* trên form** (Carbon tùy độ phức tạp form; Atlassian luôn gắn dấu sao đỏ cho trường bắt buộc). Đáng chú ý: **không design system nào trong 6 bộ có hướng dẫn chuẩn cho landing page marketing** (Polaris chỉ có `homepage` cho màn hình chính của ứng dụng admin).

| Design system | Phiên bản / mốc ghi nhận ngày `2026-12-28` | Trang đã ngừng cập nhật / chuyển chỗ đã kiểm | Khả năng đọc tĩnh |
| --- | --- | --- | --- |
| **Material Design (Google)** | M3 (`m3.material.io`); tài liệu Compose M3 trên `developer.android.com` | `m2.material.io` là thế hệ cũ (chưa đọc được nội dung vì JS SPA) | `m3.material.io` & `m2.material.io`: **JS SPA**; chỉ đọc được tài liệu M3 trên `developer.android.com` |
| **Apple HIG** | Bản sống trên `developer.apple.com` (đọc qua JSON chính thức của HIG) | Không ghi nhận trang ngừng trong 7 mục mở | Đầy đủ qua endpoint JSON chính thức |
| **IBM Carbon** | Core Stable (nhiều trang `Last updated Aug–Sep 2026`; Data table AI label đã stable) | `/patterns/*` và `/components/*` chuyển hướng sang `/building-blocks/core/...`; `/data-visualization/dashboards/` → `/building-blocks/data-visualization/dashboards`; `/patterns/dialogs-pattern/` → `dialogs` (`404` URL cũ `create-flows`) | Core đầy đủ; Carbon IBM Products (`tearsheet`) **JS SPA** (Storybook) |
| **Atlassian DS** | Bản sống trên `atlassian.design` | **`Drawer`**: cảnh báo kế hoạch **deprecate**, khuyên dùng `Modal`, không dùng với Navigation mới. **`Onboarding (spotlight)`**: **deprecated**, chuyển sang `@atlaskit/spotlight` | Đầy đủ HTML tĩnh |
| **Shopify Polaris** | **Polaris App Home v2.0 latest** (có v2.1 RC), Web Components | **`polaris.shopify.com/patterns`** chuyển hướng về `shopify.dev/docs/api/polaris`; di chuyển từ Polaris React (`IndexTable`, `IndexFilters`) sang App Home compositions | Đầy đủ HTML tĩnh |
| **Microsoft Fluent** | **Fluent 2** (`fluent2.microsoft.design`) + WinUI / Windows Learn | `windows/apps/design/controls/*` chuyển hướng sang `windows/apps/develop/ui/controls/*` | `Onboarding`/`List`/`Dialog`/`Drawer` và WinUI docs đầy đủ; `DataGrid`/`TeachingPopover` trên Fluent 2 **JS shell** |

---

## 2. Quyết định UI pattern (P1–P21)

### 2.1. Dashboard (và navigation cấp trang chủ/lọc chéo)

| ID | Điều kiện | Lựa chọn | Đánh đổi | Nguồn |
| --- | --- | --- | --- | --- |
| **P1** | Người xem chỉ cần theo dõi nhanh KPI/trạng thái, ít tương tác | **Presentation dashboard**: ưu tiên số chỉ số giới hạn, độ tương phản và diện tích tỷ lệ với mức quan trọng | Rõ tổng quan nhưng không tự trả lời được câu hỏi *"vì sao?"* | Carbon `Dashboards`; Polaris `Metrics card` *(quy ước merchant admin — extension)* |
| **P2** | Người dùng cần tự đào sâu nguyên nhân, so sánh đa chiều | **Exploration dashboard**: bật search/sort/filter, roll-up/drill-down và **linked charts** (lọc/zoom 1 biểu đồ phản chiếu sang biểu đồ liên quan) | Mạnh cho phân tích nhưng tăng tải nhận thức & nguy cơ rối bố cục | Carbon `Dashboards` *(quy ước của Carbon)* |
| **P3** | Dashboard vừa chứa số liệu vừa chứa việc cần làm/onboarding (app home) | Tách card theo `section` có tiêu đề + status/action nằm ở **header card**, không trộn vào body; danh sách dùng divider thay vì bọc viền từng dòng (giữ viền cho tile độc lập trong grid) | Rõ quét dọc và giảm lồng khung (khớp `K2`), nhưng hạn chế cá nhân hóa layout | Polaris `Homepage` *(phần "merchant attention" thuộc extension e-commerce)* |

- **Đồng thuận (≥ 3 DS):** Giới hạn số chỉ số hiển thị; giữ nhất quán gán màu và hệ đơn vị trên cùng màn hình/tập biểu đồ; tách rõ trạng thái trống (*first-use* / *no results* / *lỗi*) kèm hướng dẫn bước tiếp (Carbon `Dashboards` + `Empty states`, Apple `Charts`, Polaris `Homepage` + `Metrics card`).
- **Bất đồng & lý do:** Carbon hướng người dùng doanh nghiệp phân tích chuyên sâu nên tách hẳn *presentation* vs *exploration*; Polaris gắn sản phẩm bán hàng SMB nên gộp metric + setup checklist + action card vào 1 `Homepage`; Apple `Charts` tập trung vào đọc 1 biểu đồ đơn rõ nghĩa trên màn hình cá nhân/mobile hơn là dashboard nhiều ô.
- **Không nên dùng khi:** Người dùng chỉ cần xử lý 1 danh sách tác vụ tuần tự (dùng table/index view), hoặc không có chỉ số định lượng nào gắn với hành động cụ thể. *(Lưu ý: Carbon `Dashboards` khuyên đặt KPI theo F-pattern — đối chiếu phản biện `K5` trong `ux-ui-design-knowledge.md` trước khi áp dụng!)*
- **Lỗi thường gặp (dấu hiệu → sửa):**
  1. *Nhồi quá nhiều KPI cùng cỡ* → dấu hiệu: mọi card ngang nhau về kích thước/màu → sửa: chọn chỉ số trọng tâm và tách chi tiết sang drill-down (`P1`, `P2`).
  2. *Lọc 1 biểu đồ không đồng bộ các biểu đồ khác* → dấu hiệu: đổi khoảng thời gian nhưng KPI card đứng yên → sửa: đồng bộ filter hoặc ghi phạm vi riêng rõ ràng (`P2`).
  3. *Đổi màu/đơn vị giữa các widget* → dấu hiệu: cùng metric đổi màu hoặc pha trộn đơn vị đo → sửa: khóa bảng ánh xạ metric→màu và một hệ đơn vị.
  4. *Thẻ trống không nói bước tiếp hoặc bọc khung lồng khung* → dấu hiệu: "No data" trơ trọi / viền nằm trong viền → sửa: dùng empty state có hành động (`Carbon Empty states`) và divider cho dòng danh sách (`Polaris Homepage`).
- **Kiểm từ source vs runtime:** Source tĩnh thấy cấu trúc section/border, có `filter` state chung hay không, empty state và mapping màu; **cần ảnh chụp/app chạy** để đánh giá phân cấp thị giác thực, mật độ biểu đồ và khả năng đọc nhãn trục.
- **Skill `0.6.1` đã có:** `SKILL.md:47-50` (màu/phân cấp/grouping), `SKILL.md:62` (empty state), `web.md:35-39` / `ios.md:31-34` / `android.md:28-32` / `desktop.md:30-33` (chỉ nhắc chung Lists/tables/dashboards). **Chưa có:** phân biệt presentation vs exploration dashboard (`P1–P2`), linked charts, và đặt action ở header section (`P3`).

### 2.2. Data table (và chọn container xem/sửa chi tiết)

| ID | Điều kiện | Lựa chọn | Đánh đổi | Nguồn |
| --- | --- | --- | --- | --- |
| **P4** | Tập dữ liệu lớn, cần kiểm soát vị trí trang, tổng số mục hoặc tải nặng | **Pagination** (có items-per-page, range/tổng, prev/next); **không** dùng pagination cho tiến trình tuyến tính như form nhiều bước | Đổi trang thêm thao tác, nhưng dễ quay lại vị trí cũ và kiểm soát tải | Carbon `Pagination` + `Data table`; Atlassian `Dynamic table` + `Pagination`; Polaris `Index table` |
| **P5** | Dữ liệu có cấu trúc phân cấp cha–con nhiều cấp | **Outline / tree view** (mở rộng nhánh ở cột đầu, các cột sau là thuộc tính) thay vì bảng phẳng | Dễ duyệt cây, nhưng kém hiệu quả khi sort phẳng toàn cục | Apple `Outline views` *(quy ước của Apple)*; Atlassian `Table tree` (nhắc qua index) |
| **P6** | Sửa nhanh 1 giá trị đơn trên dòng, không cần bối cảnh ngoài dòng | **Inline edit** (giữ kiểu chữ/kích thước read và edit khớp nhau); **không lồng** inline edit vào trong `<form>` chuẩn | Nhanh và giữ nguyên vị trí bảng, nhưng khó xác thực chéo nhiều trường | Atlassian `Inline edit` *(quy ước của Atlassian; Carbon ghi **chưa có** hướng dẫn hợp nhất cho inline edit)* |
| **P7** | Xem/chỉnh sửa chi tiết 1 dòng từ bảng | **Ngắn, độc lập, không cần nhìn bảng:** Modal/Dialog. **Cần đối chiếu bảng chính:** non-modal side panel / *inline drawer* / pane *list-detail* (cửa sổ rộng). **Phức tạp/nhiều phần:** Dedicated page kèm breadcrumb | Side panel/pane giữ bối cảnh nhưng chật; modal chặn nền; trang riêng rộng nhưng rời danh sách | Carbon `Dialogs` + `Modal`; Fluent 2 `Drawer` (inline vs overlay); M3 Compose `list-detail`; Apple `Sheets` (iOS nonmodal) + `Outline views`; Polaris `Details`; **ngược chiều:** Atlassian deprecate `Drawer` |

- **Đồng thuận (≥ 3 DS):** Dùng bảng cho dữ liệu dạng cột/chữ dễ so sánh (không thay bằng bảng nếu dữ liệu chủ yếu là ảnh/thẻ khác kích thước); đặt search/filter/batch action ở toolbar trên bảng; dùng **pagination** cho tập lớn; **không** nhồi bảng lớn vào modal; khi rỗng do lọc thì hiện empty state thay thân bảng (Carbon, Atlassian, Polaris, Apple).
- **Bất đồng & lý do:**
  - *Side panel / Drawer:* **Atlassian** lên kế hoạch **deprecate `Drawer`** (đẩy sang `Modal` để hợp Navigation mới); trong khi **Fluent 2** tách rõ `inline drawer` (không chặn nền) vs `overlay drawer` (chặn nền mặc định), **Carbon** dùng side panel/tearsheet, và **Apple** cho phép sheet *nonmodal* trên iOS/iPadOS nhưng *luôn modal* trên macOS. Lý do: kiến trúc khung navigation từng hãng + mô hình đa nhiệm của OS.
  - *Độ mật độ & sửa dòng:* **Carbon** cung cấp 5 mức chiều cao hàng (tới `xs = 24 px`) cho dashboard doanh nghiệp nặng; **Apple** ưu tiên hàng gọn, cho đổi cỡ cột và *alternating rows* trên macOS, edit mode riêng trên iOS; **Polaris** lộ row action khi hover (cần cẩn thận với cảm ứng/bàn phím — xem `SKILL.md:78`!).
  - *Phân trang vs cuộn vô hạn:* Cả Carbon, Atlassian, Polaris đều nghiêng về **pagination** cho data table quản trị (trừ khi *duyệt nội dung không có cấu trúc đích*); `infinite scroll` không được khuyến nghị cho bảng tác nghiệp có tổng mục.
- **Không nên dùng khi:** Thay thế ứng dụng bảng tính (spreadsheet) có công thức/kéo ô phức tạp (Carbon `Data table`), hoặc danh sách ít mục dạng card media kích thước khác nhau (Apple `Lists and tables`).
- **Lỗi thường gặp:**
  1. *Chỉ lộ hành động dòng khi hover* → dấu hiệu: button ẩn bằng CSS hover → sửa: đảm bảo truy cập được bằng bàn phím/touch (`SKILL.md:78`, lưu ý ngoại lệ ở Polaris `Index table`).
  2. *Inline edit lệch style với view mode hoặc lồng trong `<form>`* → dấu hiệu: nhảy dòng khi bấm sửa / submit sai form → sửa: khớp typography/box và tách khỏi form cha (Atlassian `Inline edit`).
  3. *Bộ lọc ẩn trong drawer mà không báo số bộ lọc đang bật* → dấu hiệu: user quên mình đang lọc nên tưởng mất dữ liệu → sửa: gắn badge số filter hoặc giữ chip filter hiển thị (`Carbon Filtering`, `SKILL.md:62`).
  4. *Dùng pagination cho wizard nhiều bước* → dấu hiệu: `1 2 3 Next` thay nhãn bước → sửa: dùng *progress tracker / stepper* (`Carbon Pagination`).
  5. *Cắt chữ giữa mã dài bằng dấu `...` cuối dòng* → dấu hiệu: các dòng đầu giống nhau khó phân biệt → sửa: cân nhắc middle ellipsis hoặc cho resize cột (`Apple Lists and tables`).
- **Kiểm từ source vs runtime:** Source tĩnh thấy pagination vs infinite scroll, toolbar/badge filter, hover-only action, lồng `<form>`, sort handler; **cần ảnh/app chạy** để kiểm tràn ngang, độ dễ dò hàng khi bảng rộng, cắt chữ thực và độ mượt virtual list.
- **Skill `0.6.1` đã có:** `SKILL.md:62` (empty/filter), `SKILL.md:78` (hover alt), `web.md:37-39` (layout shift, pagination/incremental cho danh sách dài, `tabular-nums`), `android.md:31` (list-detail từ `Medium`), `desktop.md:31-32` (keyboard row/cell). **Chưa có:** bảng quyết định modal vs inline side panel vs trang riêng (`P7`), `inline edit` (`P6`), `outline/tree` (`P5`), và dấu hiệu *pagination vs progress tracker*.

### 2.3. Form (gồm form dài và nhiều bước)

| ID | Điều kiện | Lựa chọn | Đánh đổi | Nguồn |
| --- | --- | --- | --- | --- |
| **P8** | Form ngắn, độc lập, không cần xem trang nền | **Modal / dialog** (nhỏ–vừa); **không** lồng modal thứ 2 để xác nhận (Carbon), **không** kéo modal thành full-page | Giữ ngữ cảnh không chuyển trang, nhưng hạn chế độ dài & tra cứu ngoài | Carbon `Dialogs` + `Forms`; Atlassian `Modal dialog`; Fluent 2 `Dialog`; Apple `Modality` + `Sheets`; M3 Compose `Dialog` |
| **P9** | Form dài, nhiều nhóm logic có thể tách tuyến tính hoặc lưu nháp | **Multistep / Wizard** kèm *progress indicator* (Atlassian: dùng khi `≥ 3` bước, cân nhắc rút gọn nếu `> 6` bước; `< 3` bước chỉ cần nút Next) | Giảm tải mỗi màn hình & hỗ trợ lưu tiến độ, nhưng khó rà toàn bộ cùng lúc | Carbon `Forms`; Atlassian `Progress tracker` *(ngưỡng 3–6 bước là quy ước của Atlassian)* |
| **P10** | Form dài, các phần có thể điền không tuần tự, không nằm trong modal | **Single-column** + **progressive disclosure** hoặc **accordion sections** (tránh accordion trong dialog; thận trọng nhầm phạm vi nút Primary) | Giữ toàn cảnh trên 1 trang, nhưng Carbon ghi rõ *accordion forms vẫn cần test thêm* | Carbon `Forms` |
| **P11** | Đánh dấu *required* vs *optional* | Theo Carbon: form đơn giản (đa số bắt buộc) → chỉ ghi `(optional)`; form phức tạp doanh nghiệp (đa số tùy chọn) → chỉ ghi `(required)`. Theo Atlassian: dùng dấu `*` đỏ + chú thích legend | Nhất quán nội bộ giảm nhiễu nhãn, nhưng phải chọn **một** quy ước theo sản phẩm | Carbon `Forms` vs Atlassian `Form` (bất đồng bên dưới) |
| **P12** | Đặt vị trí nút Submit/Cancel (trong page vs dialog vs wizard) | Xem bất đồng **Atlassian vs Microsoft vs Carbon** bên dưới — luôn bám quy ước nền tảng/design system đang dùng | Đúng kỳ vọng nền tảng tránh bấm nhầm Save/Cancel | Carbon `Forms`; Atlassian `Modal` + `Form`; MS Learn `Dialog controls` |

- **Đồng thuận (≥ 3 DS):** Nhãn nằm **trên** ô nhập (`top-aligned`), súc tích (không dùng dấu hai chấm thừa ở Carbon); ưu tiên bố cục **1 cột** (nhiều cột dễ hiểu nhầm thứ tự quét — khớp Baymard trong `ux-ui-design-knowledge.md`); inline validation kích hoạt *on blur*/submit, không báo lỗi khi đang gõ (đã ghi ở `K16`); **không** dùng dialog cho form nhiều bước phức tạp cần cuộn dài; nút `Back` trong trang/wizard khác nút `Cancel` (Carbon `Forms`, Atlassian `Modal` + `Form`, Apple `Sheets`).
- **Bất đồng & lý do:**
  - *Đánh dấu required vs optional (`P11`):* **Carbon** đổi chiến lược theo tỷ lệ trường bắt buộc/tùy chọn (giảm nhiễu trên form enterprise nhiều trường tùy chọn); **Atlassian** chuẩn hóa `*` đỏ + legend bắt buộc trên mọi form (ưu tiên rõ ràng cố định giữa Jira/Confluence). *Lý do:* loại sản phẩm & độ phức tạp form.
  - *Vị trí/thứ tự nút chính (`P12`):* **Microsoft Windows `ContentDialog`** đặt nút *"do it"* (`PrimaryButton`/`SecondaryButton`) **bên trái**, nút an toàn/hủy (`CloseButton`) **bên phải**; **Atlassian `Modal dialog`** **cấm** đặt nút chính bên trái nút phụ/hủy (chính ở bên phải footer); **Carbon `Forms`** phân 3 kiểu theo khung: **trái** cho form trên trang, **phải** cho wizard đi tới, **full-width** cho dialog/side panel. *Lý do:* thói quen OS (Windows truyền thống) vs web app vs cấu trúc container.
- **Không nên dùng khi:** Bọc form 10+ trường hoặc cần đối chiếu dữ liệu ngoài modal vào trong modal (`P8`), hoặc dùng `accordion form` bên trong dialog (`P10`).
- **Lỗi thường gặp:**
  1. *Nhét nhiều bước + xác nhận hủy vào 2 modal lồng nhau* → dấu hiệu: modal mở tiếp modal → sửa: chuyển bước đầu thành trang riêng/tearsheet (`Carbon Dialogs`).
  2. *Form 2–3 cột trộn trường không liên quan* → dấu hiệu: mắt chạy zig-zag, bỏ sót trường bắt buộc → sửa: chuyển 1 cột, chỉ đặt cạnh nhau nhóm tự nhiên (VD ngày/tháng hoặc mã vùng/số theo `Carbon Forms`).
  3. *Nút `Back` đặt vai trò `Cancel` hoặc mất dữ liệu đã nhập* → dấu hiệu: chỉ có 1 nút phụ mơ hồ → sửa: tách điều hướng bước trước khỏi hủy bỏ (`Carbon Forms`, `Apple Sheets`).
  4. *Mọi trường đều có `*` hoặc pha trộn `(optional)` với `*`* → dấu hiệu: không rõ quy ước → sửa: chuẩn hóa theo `P11`.
  5. *Thiếu `Save Bar` / cảnh báo chưa lưu trên form dài hoặc thoát trang* → dấu hiệu: đổi route mất sạch dữ liệu → sửa: báo trạng thái dirty và cho Save/Discard (`Polaris Save bar`).
- **Kiểm từ source vs runtime:** Source tĩnh kiểm rất tốt container (`modal` vs `page`), lồng modal, số cột CSS grid, top-aligned label, thứ tự nút, quy ước `*`/`(optional)`, cảnh báo rời trang; **cần ảnh/app chạy** để kiểm cuộn thực của dialog trên màn hình thấp và hành vi focus/keyboard khi chuyển bước.
- **Skill `0.6.1` đã có:** `SKILL.md:60-64` (nhãn rõ, giữ input, lỗi `on blur`), `SKILL.md:72` (summary vs inline), `web.md:26-33` (WCAG forms). **Chưa có:** quyết định modal vs page vs wizard (`P8–P10`), ngưỡng số bước, quy ước `required`/`optional` (`P11`), và cảnh báo bất đồng vị trí nút (`P12`).

### 2.4. Onboarding

| ID | Điều kiện | Lựa chọn | Đánh đổi | Nguồn |
| --- | --- | --- | --- | --- |
| **P13** | Sản phẩm có thể hiểu qua trải nghiệm trực tiếp | **Không làm tour bắt buộc**; ưu tiên *interactive/learn-by-doing* hoặc **contextual tip** (*TeachingTip* / spotlight đơn lẻ) xuất hiện đúng lúc người dùng cần | Ít gây ngắt quãng & nhớ tốt hơn, nhưng có thể bỏ sót tính năng ẩn sâu | Apple `Onboarding`; Fluent 2 `Onboarding`; WinUI `Teaching tip` |
| **P14** | Thiết lập bắt buộc nhiều việc (tài khoản, kết nối, cấu hình ban đầu) | **Setup checklist** trên homepage/trang onboarding có tiến độ (`0/3 steps`), cho thu gọn/ẩn (**dismiss**) | Thấy rõ tiến trình & giá trị đạt được, nhưng chiếm chỗ trên dashboard | Polaris `Setup guide` *(bối cảnh merchant setup — phần cấu hình shop là extension)* |
| **P15** | Ra mắt tính năng mới / tour ngắn có chỉ dẫn trực tiếp trên UI | **Spotlight / TeachingTip** ngắn (Atlassian: tối đa 1 bước lý tưởng, **3–4 bước** tối đa; Fluent: luôn **optional**, nêu lợi ích trước, giữ chỗ mở lại sau) | Nhấn đúng vị trí, nhưng dễ cạnh tranh thông báo giữa nhiều team | Atlassian `Onboarding (spotlight)` *(deprecated → `@atlaskit/spotlight`)*; WinUI `Teaching tip`; Fluent 2 `Onboarding` |

- **Đồng thuận (≥ 3 DS):** Onboarding phải **tùy chọn / cho phép bỏ qua (`dismiss`) ở mọi bước**, **không nhắc lại** khi user đã bỏ qua (giữ đường tìm lại trong Help/Settings), **ngắn và theo ngữ cảnh tác vụ**, **không chặn** mục tiêu chính, và **nêu lợi ích** thay vì chỉ mô tả tên nút (Apple `Onboarding`, Fluent 2 `Onboarding`, Atlassian `Onboarding`, Polaris `Setup guide`).
- **Bất đồng & lý do:** **Apple** nhấn mạnh *"fast, fun, and optional"*, tránh tải nặng ban đầu và dạy bằng tương tác thay vì giải thích cách dùng OS; **Fluent 2** tập trung 5 mục tiêu (*welcome, orient, notify, explain, take action*) kèm `TeachingTip` bán bền vững (*semi-persistent*); **Polaris** dùng **checklist** có tiến độ vì sản phẩm B2B/merchant cần hoàn tất cấu hình thực mới tạo được giá trị.
- **Không nên dùng khi:** Bản thân UI đủ rõ để người dùng hoàn tất tác vụ đầu tiên, hoặc dùng spotlight để vá lỗi UX nền tảng (nhãn khó hiểu, nút giấu sâu).
- **Lỗi thường gặp:**
  1. *Tour modal bắt buộc không có nút Skip/Close hoặc bật lại mỗi lần vào app* → sửa: cho dismiss mọi bước, lưu cờ đã xem và đặt lại trong Help (`Apple`, `Fluent`, `Atlassian`).
  2. *Nhiều tooltip/spotlight từ nhiều nhóm nổ cùng lúc* → dấu hiệu: chồng popup khi mới đăng nhập → sửa: chỉ hiện 1 thông điệp mỗi thời điểm (`Atlassian`).
  3. *Hiệu ứng nhấp nháy (*pulse*) gây phân tâm hoặc không tôn trọng reduced motion* → sửa: bỏ/tắt khi `prefers-reduced-motion` (`Atlassian Onboarding`).
  4. *Slide giới thiệu giải thích tên tính năng thay vì lợi ích / chặn tải dữ liệu lớn trước khi dùng* → sửa: cho vào thẳng app, dạy tại ngữ cảnh (`Apple`, `Fluent 2`).
- **Kiểm từ source vs runtime:** Source tĩnh kiểm có nút dismiss, số bước, có cờ persist không, reduced-motion cho pulse, có chặn route không; **cần app chạy** để kiểm xung đột nhiều thông điệp đồng thời và cảm nhận bị làm phiền.
- **Skill `0.6.1` đã có:** `SKILL.md:62` (empty state lần đầu) và `SKILL.md:79` (reduced motion). **Chưa có:** toàn bộ quy tắc onboarding (`P13–P15`).

### 2.5. Landing page (và giới hạn phủ sóng của 6 design system)

| ID | Điều kiện | Lựa chọn | Đánh đổi | Nguồn |
| --- | --- | --- | --- | --- |
| **P16** | Trang chủ bên trong sản phẩm đã đăng nhập (app homepage, không phải marketing landing page) | Tổ chức bằng **status updates + metrics + items needing attention + onboarding** trong các `section` rõ ràng, mỗi card đặt tiêu đề/trạng thái/hành động ở header | Phục vụ tác nghiệp hằng ngày, **không** dùng như khuôn marketing thuyết phục mua hàng | Polaris `Homepage` *(quy ước của Polaris; thuộc ngữ cảnh app admin)* |
| **P17** | Trang đích quảng bá / marketing bên ngoài sản phẩm | **6 design system này không cung cấp decision table chuẩn cho marketing landing page** (chỉ áp các kiểm tra đọc, phân cấp, tương phản, 1 hành động chính và `K1–K5` ở `ux-ui-design-knowledge.md`) | Không gán sai quy tắc app dashboard lên trang tiếp thị | Khoảng trống đã kiểm ở mục 4 |

- **Đồng thuận (≥ 3 DS):** Chỉ ở mức nền tảng chung (phân cấp thị giác rõ, một hành động chính nổi bật, empty/loading không nhảy bố cục) — **không có** đồng thuận riêng về cấu trúc hero/pricing/testimonial vì nằm ngoài phạm vi 6 DS đã mở.
- **Bất đồng & lý do:** Chỉ có Polaris mô tả `Homepage` (cực kỳ gắn ngữ cảnh quản trị cửa hàng Shopify — **extension**); Apple/Carbon/Atlassian/Fluent/M3 tập trung vào *product UI*, còn tài liệu web marketing/brand thường nằm ở brand guidelines riêng chứ không nằm ở component system.
- **Không nên dùng khi:** Không áp mẫu `Homepage` của Polaris (metric + setup checklist) cho trang đích giới thiệu sản phẩm tới khách chưa đăng nhập.
- **Lỗi thường gặp:** (1) Gán quy tắc app/dashboard vào landing page; (2) Hai CTA chính ngang cấp tranh nhau (`SKILL.md:48`); (3) Tự thêm bảng màu/hero style/phong cách thương hiệu khi user chưa yêu cầu (`SKILL.md:39`, `D7`).
- **Kiểm từ source vs runtime:** Giống `Dashboard`/`K3–K5`: source kiểm CTA/semantic/layout shift/lang; ảnh/app chạy kiểm ấn tượng đầu và phân cấp thực.
- **Skill `0.6.1` đã có:** `SKILL.md:48-49` (1 CTA chính, hierarchy), `web.md:41-46` (Content pages). **Chưa có:** lưu ý phân tách *marketing landing page* vs *app homepage*.

### 2.6. Settings (và entry point trong navigation)

| ID | Điều kiện | Lựa chọn | Đánh đổi | Nguồn |
| --- | --- | --- | --- | --- |
| **P18** | Cài đặt đơn lẻ, an toàn, hoàn tác dễ (theme, toggle bật/tắt thông báo) trên app native/desktop | **Auto-save / immediate apply** (thể hiện thay đổi ngay) | Nhanh, không có trạng thái *"quên lưu"*, nhưng rủi ro đổi nhầm tùy chọn ảnh hưởng lớn | Microsoft Learn `Guidelines for app settings` *(quy ước của Microsoft)* |
| **P19** | Nhóm cài đặt phức tạp, liên quan lẫn nhau hoặc có tác động chi phí/tài khoản/bảo mật (web/SaaS admin) | **Explicit Save/Discard** (VD contextual **Save Bar** tự bật khi form *dirty*, kèm hỏi xác nhận nếu discard mất nhiều dữ liệu) | An toàn hơn, dễ hủy toàn bộ thay đổi, nhưng thêm bước xác nhận lưu | Shopify Polaris `Settings` + `Save bar` *(quy ước của Polaris; bối cảnh merchant admin)* |
| **P20** | Tùy chọn chỉ ảnh hưởng tới **tác vụ hiện tại** (ẩn/hiện cột, filter, sắp xếp, kích thước cọ) | Đặt **ngay tại màn hình tác vụ**, không đẩy vào trang Settings | Dễ khám phá và thấy kết quả ngay, tránh làm nặng trang Settings | Apple `Settings`; Microsoft Learn `Guidelines for app settings` |
| **P21** | Đặt lối vào Settings & tùy chọn hệ thống | Tùy OS/khung: **macOS** ở App Menu (`Cmd + ,`, **tránh** đặt nút Settings trên toolbar); **Windows** ghim đáy `NavigationView` hoặc overflow `Command bar`; **không** nhân bản cài đặt toàn hệ thống (Dark Mode, accessibility) vào Settings riêng của app | Đúng kỳ vọng nền tảng, tránh hiểu nhầm phạm vi tác động | Apple `Settings`; Microsoft Learn `Guidelines for app settings` |

- **Đồng thuận (≥ 3 DS):** Tối giản số cài đặt bằng **smart defaults**; chỉ đưa vào Settings tùy chọn **ít khi đổi** (không nhét lệnh thao tác thường ngày); nhóm logic bằng section có tiêu đề + mô tả ngắn cạnh control (Apple, Microsoft Learn, Polaris).
- **Bất đồng & lý do:**
  - *Áp dụng ngay vs nút Save/Discard (`P18` vs `P19`):* **Microsoft Learn** khuyên *"immediately reflect the change"* (native Windows app, phản hồi tức thì không độ trễ mạng); **Polaris** bắt buộc dùng `Save Bar` + `Discard` (web admin có nhiều trường liên kết, gọi API bất đồng bộ và ảnh hưởng cửa hàng đang chạy). Đây là bất đồng *đúng theo ngữ cảnh*, không phải ai sai.
  - *Lối vào (`P21`):* **Apple macOS** cấm/tránh nút Settings ở toolbar (dành chỗ cho lệnh chính); **Windows** đặt cuối `NavigationView` hoặc cho ra thẳng `Command bar` nếu cần độ dễ tìm cao; **Polaris** coi Settings là 1 route chuyên biệt (`app.settings.jsx`).
- **Không nên dùng khi:** Đẩy thao tác thường xuyên (`filter`, `sort`, `zoom`) vào Settings (`P20`), hoặc lặp lại cài đặt trợ năng/giao diện đã có sẵn ở mức OS (Apple `Settings`).
- **Lỗi thường gặp:**
  1. *Trộn auto-save và nút Save trên cùng trang không rõ dòng nào đã lưu* → dấu hiệu: 1 toggle gọi API ngay cạnh input chờ bấm Save → sửa: tách rõ nhóm hoặc chuẩn hóa 1 cơ chế kèm feedback (`P18–P19`).
  2. *Thoát trang Settings có thay đổi chưa lưu mà không cảnh báo* → dấu hiệu: mất cấu hình âm thầm → sửa: hiển thị dirty state / Save bar + xác nhận discard (`Polaris Save bar`).
  3. *Nhân bản toggle "Dark mode / Font size / Reduce motion" ngược hoặc đè lên cài đặt OS* → sửa: mặc định tôn trọng OS, chỉ thêm override nếu sản phẩm thật sự cần (`Apple Settings`).
  4. *Trang Settings trải quá rộng trên màn hình lớn* → dấu hiệu: toggle nằm cách xa nhãn cả màn hình → sửa: giới hạn độ rộng dễ đọc (tham khảo WinUI: khoảng `1000–1100 px`, đánh dấu *quy ước của Windows*, không phải luật chung).
  5. *Dùng toggle cho thao tác cần áp dụng hàng loạt hoặc dropdown dài cho `≤ 5` lựa chọn loại trừ nhau* → sửa: dùng radio button cho nhóm `≤ 5` lựa chọn liên quan (`MS Settings` — quy ước Windows).
- **Kiểm từ source vs runtime:** Source tĩnh thấy ngay toggle vs form có `Save`/dirty state, trùng cài đặt OS, lối vào toolbar/menu, độ rộng container; **cần app chạy** để kiểm lưu có phản hồi rõ, cảnh báo khi back/đổi tab và reset/discard đúng.
- **Skill `0.6.1` đã có:** `SKILL.md:65` (destructive confirm), `SKILL.md:47-50` (nhất quán/grouping), `web.md:48-52` / `ios.md:41-43` / `android.md:39-41` / `desktop.md:40-43` (tôn trọng system settings). **Chưa có:** `auto-save vs Save Bar` (`P18–P19`), tách tùy chọn *tác vụ vs toàn app* (`P20`), và lối vào Settings theo nền tảng (`P21`).

---

## 3. So sánh 3 phương án cấu trúc (liên quan D2 và D4)

Hiện tại **D2** đặt loại màn hình bên trong từng file nền tảng (`references/{web,ios,android,desktop}.md`, sâu 1 cấp theo Skill Standard) và **D4** chỉ cho đọc **tối đa 1 reference mỗi yêu cầu**. Dưới đây là so sánh 3 cách đưa `P1–P21` vào (ước lượng cho 5 pattern chính có nội dung đầy đủ — bỏ marketing landing page riêng):

| Tiêu chí | Phương án A: Giữ D2 và D4 | Phương án B: Thêm file pattern phẳng + nới D4 | Phương án C: Tách thành skill riêng |
| --- | --- | --- | --- |
| **Cách tổ chức** | Chèn mục `P1–P21` vào cả 4 file `references/{web,ios,android,desktop}.md` | Thêm 4–5 file **phẳng 1 cấp** `references/pattern-dashboard.md`, `pattern-table.md`, `pattern-form.md`, `pattern-onboarding.md`, `pattern-settings.md` (tránh thư mục con `patterns/` vì Skill Standard chỉ cho sâu 1 cấp). Nới D4 thành: **1 file nền tảng + tối đa 1 file pattern** | Tạo skill mới (VD `ui-pattern-design`) trong `packs/engineering/`; giữ `ux-ui-design-review` tập trung accessibility/nền tảng |
| **Ước lượng độ dài** | Mỗi file nền tảng phình từ ~46–59 dòng lên **~180–230 dòng** (tăng ~3–4×) | `SKILL.md` thêm ~10 dòng bảng chọn; mỗi file `pattern-*.md` **~50–70 dòng**; file nền tảng giữ nguyên ~46–59 dòng | `SKILL.md` mới ~150–250 dòng + `references/` hoặc ~400 dòng tổng |
| **Mức trùng lặp** | **Rất cao (4×):** cùng quyết định trung tính `P#` chép ở 4 nơi, vi phạm D3 (*"mỗi điều chỉ ở một nơi"*) và dễ lệch nhau | **Thấp (1×):** quyết định trung tính ở `pattern-*.md`; khác biệt OS (VD Windows nút trái vs macOS menu bar) chỉ ghi 1 dòng ở file nền tảng hoặc ghi rõ trong bảng bất đồng | **Trung bình:** phải lặp lại bối cảnh `For:`, nguyên tắc `D8–D10`, và bảng `Review output` (hoặc gọi chéo 2 skill) |
| **Chi phí context / yêu cầu** | Cao với mọi yêu cầu (kể cả khi chỉ rà nút bấm nhỏ trên 1 dialog vẫn nạp cả bảng/onboarding/settings) | **Nhỏ và đúng chỗ:** chỉ nạp 1 file nền tảng + 1 file pattern khớp (hoặc 0 file pattern khi không thuộc 5 loại) | Có thể gấp đôi nếu cả 2 skill cùng kích hoạt (hoặc trượt routing khi user chỉ hỏi *"review màn hình Settings"*) |
| **Rủi ro chính** | Lệch nội dung giữa 4 bản; tốn token; nhanh phình khi thêm pattern thứ 6–7 | Đổi **D4** (1→2 file/lượt) và phải cập nhật eval trace (`spec.md` Phase 5) để kiểm cả 2 tệp được đọc; màn hình hỗn hợp (VD Dashboard có Table + Form) cần luật ưu tiên chọn 1 pattern chính | **Sai routing** giữa 2 skill gần nghĩa (vi phạm B2 *"không trùng phạm vi"*); tăng chi phí bảo trì eval và phát hành; phá trải nghiệm *"1 skill cho design & review"* |
| **Tương thích `D1–D10`** | Giữ D2, D4; nhưng **mòn D3** (trùng lặp) | Giữ D3, D5, Skill Standard 1 cấp; **cần sửa D2 và nới D4** | Cần OpenSpec mới & ca routing mới; dễ xung đột D8–D10 |

**Khuyến nghị:** **Phương án B (dạng phẳng 1 cấp, nới D4 lên tối đa `1 platform + 1 pattern`)**. Lý do: giữ đúng tinh thần *progressive disclosure* (VISION §6.15) và D3 (*mỗi điều một nguồn duy nhất*), chi phí token chỉ tăng khi màn hình thật sự khớp pattern, không bị phình 4× như A và không gây đứt gãy routing như C. **Lưu ý:** *một số màn hình lai* (VD trang chi tiết có cả Form + Table) cần quy tắc rõ *"chỉ chọn 1 pattern theo tác vụ chính của yêu cầu"*. *Người duy trì quyết định chọn A, B hay C và có cập nhật D2/D4 hay không.*

---

## 4. Khoảng trống (chưa kiểm được)

- **Trang chỉ chạy bằng JavaScript (không đọc được bằng HTTP tĩnh, không đoán nội dung):**
  - **Material Design 3** (`m3.material.io/components/dialogs/guidelines`, `side-sheets/guidelines`, `lists/guidelines`, `tabs/guidelines`) chỉ trả shell HTML 24–31 byte; `m3.material.io/styles/expressive/overview` trả `404`.
  - **Material Design 2** (`m2.material.io/components/data-tables`) chỉ trả shell HTML 15 byte.
  - **Carbon for IBM Products** Storybook (`tearsheet`) chỉ trả shell 21 byte; không mở được đặc tả *Create flows* (`404` tại URL cũ).
  - **Fluent 2** `DataGrid` và `TeachingPopover` (`fluent2.microsoft.design/.../usage`) chỉ trả shell 314 byte (nhưng đã đọc được `Teaching tip` bên WinUI Learn và `List`/`Dialog`/`Drawer`/`Onboarding` bên Fluent 2).
- **Thiếu nguồn cho *Landing page marketing*:** Cả 6 DS chính thức tập trung vào UI ứng dụng/hệ thống; không có hướng dẫn chuẩn cho landing page tiếp thị (hero, pricing, social proof).
- **Mục không tồn tại / URL chết:** `shopify.dev/.../patterns/templates/index` trả `404`; `carbondesignsystem.com/patterns/dialogs-pattern/` và `create-flows/` trả `404`.
- **Tài liệu chính hãng tự ghi còn mở / chưa kiểm chứng nguồn thứ cấp:**
  - `Carbon Forms`: ghi rõ *"accordion forms"* cần thêm thiết kế lặp và user test, và *"Carbon does not have consolidated guidance around inline editing"*.
  - `Carbon Dashboards`: dẫn nghiên cứu *"Human Factors International: white space increases comprehension by almost 20 percent"* — **chưa truy về nguồn gốc HFI**, nên không trích như sự kiện đã kiểm trong báo cáo này.
- **Chưa kiểm chứng thực tế:** Không có usability test hoặc eval trên `ux-ui-design-review` 0.6.1 đối với các quyết định `P1–P21`.

---

## 5. Danh sách nguồn chính thức đã mở (ngày kiểm: `2026-12-28`)

**Apple HIG (JSON chính thức, `HTTP 200`, đầy đủ)**
1. *Settings*: https://developer.apple.com/design/human-interface-guidelines/settings (JSON: `/tutorials/data/.../settings.json`) — **P20, P21**
2. *Onboarding*: https://developer.apple.com/design/human-interface-guidelines/onboarding (JSON) — **P13**
3. *Lists and tables*: https://developer.apple.com/design/human-interface-guidelines/lists-and-tables (JSON) — **P5, P7**
4. *Outline views*: https://developer.apple.com/design/human-interface-guidelines/outline-views (JSON) — **P5, P7**
5. *Charts*: https://developer.apple.com/design/human-interface-guidelines/charts (JSON) — **P1–P3**
6. *Modality*: https://developer.apple.com/design/human-interface-guidelines/modality (JSON) — **P8**
7. *Sheets*: https://developer.apple.com/design/human-interface-guidelines/sheets (JSON) — **P7, P8**

**IBM Carbon (`HTTP 200`, URL đích sau redirect)**
8. *Forms* (Last updated Aug 11, 2026): https://www.carbondesignsystem.com/building-blocks/core/patterns/forms — **P8–P12**
9. *Data table* (Stable, Last updated Sep 30, 2026): https://www.carbondesignsystem.com/building-blocks/core/components/data-table/guidelines — **P4**
10. *Pagination* (Stable, Last updated Sep 30, 2026): https://www.carbondesignsystem.com/building-blocks/core/components/pagination/guidelines — **P4**
11. *Modal* (Stable, Last updated Sep 30, 2026): https://www.carbondesignsystem.com/building-blocks/core/components/modal/guidelines — **P7, P8**
12. *Dialogs* pattern: https://www.carbondesignsystem.com/building-blocks/core/patterns/dialogs — **P7, P8**
13. *Empty states* (Last updated Aug 11, 2026): https://www.carbondesignsystem.com/building-blocks/core/patterns/empty-states — **P1, P4**
14. *Filtering* pattern: https://www.carbondesignsystem.com/building-blocks/core/patterns/filtering — **P4**
15. *Notifications* / *Loading* / *Patterns overview*: `/building-blocks/core/patterns/{notifications,loading,overview}` — kiểm tra chéo
16. *Dashboards*: https://www.carbondesignsystem.com/building-blocks/data-visualization/dashboards — **P1, P2**

**Atlassian Design System (`HTTP 200`, HTML tĩnh)**
17. *Dynamic table*: https://atlassian.design/components/dynamic-table/usage — **P4**
18. *Pagination*: https://atlassian.design/components/pagination/usage — **P4**
19. *Form*: https://atlassian.design/components/form/usage — **P11, P12**
20. *Modal dialog*: https://atlassian.design/components/modal-dialog/usage — **P8, P12**
21. *Drawer* (planning deprecation): https://atlassian.design/components/drawer/usage — **P7**
22. *Onboarding (spotlight)* (deprecated → `@atlaskit/spotlight`): https://atlassian.design/components/onboarding/usage — **P15**
23. *Inline edit*: https://atlassian.design/components/inline-edit/usage — **P6**
24. *Progress tracker*: https://atlassian.design/components/progress-tracker/usage — **P9**
25. *Empty state* / *Tabs* / *Flag*: https://atlassian.design/components/{empty-state,tabs,flag}/usage — kiểm tra chéo

**Shopify Polaris — App Home v2.0 latest (`HTTP 200`, HTML tĩnh)**
26. *Polaris references* (redirect từ `polaris.shopify.com/patterns`): https://shopify.dev/docs/api/polaris — kiểm tra phiên bản
27. *Settings*: https://shopify.dev/docs/api/app-home/latest/patterns/templates/settings — **P19**
28. *Save bar*: https://shopify.dev/docs/api/app-home/latest/app-bridge-web-components/save-bar — **P19**
29. *Index table*: https://shopify.dev/docs/api/app-home/latest/patterns/compositions/index-table — **P4**
30. *Setup guide*: https://shopify.dev/docs/api/app-home/latest/patterns/compositions/setup-guide — **P14**
31. *Homepage*: https://shopify.dev/docs/api/app-home/latest/patterns/templates/homepage — **P3, P16**
32. *Details*: https://shopify.dev/docs/api/app-home/latest/patterns/templates/details — **P7**
33. *Metrics card*: https://shopify.dev/docs/api/app-home/latest/patterns/compositions/metrics-card — **P1**

**Microsoft Fluent 2 & Windows Learn (`HTTP 200`, URL đích sau redirect)**
34. *Onboarding* (Fluent 2): https://fluent2.microsoft.design/onboarding — **P13, P15**
35. *React List* / *React Dialog* / *React Drawer* (Fluent 2): https://fluent2.microsoft.design/components/web/react/core/{list,dialog,drawer}/usage — **P7, P8**
36. *Guidelines for app settings*: https://learn.microsoft.com/en-us/windows/apps/design/app-settings/guidelines-for-app-settings — **P18, P20, P21**
37. *Dialog controls*: https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/dialogs-and-flyouts/dialogs — **P8, P12**
38. *Teaching tips*: https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/dialogs-and-flyouts/teaching-tip — **P13, P15**
39. *List view and grid view* / *Navigation basics*: `/windows/apps/develop/ui/controls/listview-and-gridview`, `/windows/apps/design/basics/navigation-basics` — kiểm tra chéo
40. *DataGrid (Windows Community Toolkit)*: https://learn.microsoft.com/en-us/windows/communitytoolkit/controls/datagrid — kiểm tra chéo

**Google Material 3 trên Android Developers (`HTTP 200`, thay thế phần `m3.material.io` bị JS SPA)**
41. *Dialogs*: https://developer.android.com/develop/ui/compose/components/dialog — **P8**
42. *Bottom sheets*: https://developer.android.com/develop/ui/compose/components/bottom-sheets — kiểm tra chéo
43. *List-detail layout*: https://developer.android.com/develop/ui/compose/layouts/adaptive/list-detail — **P7**
44. *Adaptive navigation*: https://developer.android.com/develop/ui/compose/layouts/adaptive/build-adaptive-navigation — kiểm tra chéo

*Trang đã thử mở nhưng chỉ là JS SPA (không trích nội dung):* `m3.material.io` (`dialogs`, `side-sheets`, `lists`, `tabs`), `m2.material.io/components/data-tables`, `ibm-products.carbondesignsystem.com` (Storybook `tearsheet`), `fluent2.microsoft.design` (`datagrid`, `teachingpopover`).
