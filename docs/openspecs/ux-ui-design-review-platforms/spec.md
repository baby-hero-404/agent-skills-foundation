# Spec: reference theo nền tảng cho `ux-ui-design-review`

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4 (Adapt, pack engineering) và mục 5 (Research & Review Requirements). |
| Nguồn | [ux-ui-platforms.md](../../research/ux-ui-platforms.md) (bản nghiên cứu tổng hợp, đã duyệt 2026-12-17); [ux-ui-skill-sets.md](../../research/notes/ux-ui-skill-sets.md) và [ux-ui-skills.md](../../research/notes/ux-ui-skills.md) (chỉ là tham khảo); báo cáo [0.1.3 full](../../../evals/reports/engineering/ux-ui-design-review/2026-12-17-v0.1.3-full.md) và [0.2.0 quick](../../../evals/reports/engineering/ux-ui-design-review/2026-12-17-v0.2.0-quick.md). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-17): spec, kết quả nghiên cứu tại [ux-ui-platforms.md](../../research/ux-ui-platforms.md), và đề xuất của 3 câu hỏi mở. Phase 3 đã làm. Ca 10–14 (Phase 4) đã duyệt 2026-12-17. Phần bổ sung 0.6.0 (mục [Bổ sung trước Phase 5](#bổ-sung-trước-phase-5-060)) và ca 15–16 đã duyệt 2026-12-28. Phần [0.7.0](#bổ-sung-chiều-sâu-thiết-kế-070): người duy trì duyệt bản skill, ca 17–26 và bốn báo cáo nghiên cứu (2026-12-28). Còn chờ eval full ca 1–26 (Phase 5). |

## Goal

Đưa `ux-ui-design-review` lên 0.5.0 với bốn file trong `references/`, mỗi file cho một nền tảng. Khi biết nền tảng, agent đọc đúng một file và dùng đơn vị, ngưỡng, quy ước và công nghệ hỗ trợ của nền tảng đó, thay vì áp ngưỡng web (CSS px, WCAG) cho mọi nơi. Sau khi viết xong, người duy trì chạy eval full một lần cho ca 1–26, trên bản 0.7.0 (hai mục Bổ sung bên dưới).

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Bốn file: `references/web.md` (desktop và mobile web), `references/ios.md` (iOS và iPadOS), `references/android.md`, `references/desktop.md` (ứng dụng native Windows và macOS). | Người duy trì chọn. Đơn vị và quy ước khác nhau theo nền tảng: CSS px, pt, dp/sp. |
| D2 | Các loại màn hình (form và nhập liệu; danh sách, bảng, dashboard; điều hướng và khung ứng dụng; trang nội dung và landing) là các mục **bên trong** mỗi file nền tảng, không phải file riêng. | Người duy trì chọn "chỉ theo nền tảng". Reference chỉ sâu một cấp (Skill Standard). |
| D3 | `SKILL.md` giữ quy trình và các kiểm tra chung cho mọi nền tảng. Ngưỡng, đơn vị và tên công nghệ hỗ trợ riêng của nền tảng chuyển sang reference. Mỗi điều chỉ có ở một nơi. | Hai bản của cùng một chỉ dẫn sẽ lệch nhau theo thời gian. Giữ phần thân dưới 500 dòng (Skill Standard, mục Progressive disclosure). |
| D4 | Mỗi yêu cầu đọc nhiều nhất một reference: file của nền tảng người dùng nêu hoặc file đang xét cho thấy (HTML, CSS, JS là web; SwiftUI hoặc UIKit cho iPhone, iPad là iOS; AppKit hoặc SwiftUI cho Mac là macOS; Kotlin, Compose hoặc layout XML Android là Android; XAML, WinUI là Windows). Giao diện responsive trên trình duyệt đọc `web.md`. | Giữ chi phí token; tránh trộn quy ước. |
| D5 | Mọi con số trong reference có nguồn chính thức kèm link, lấy từ ghi chú nghiên cứu đã duyệt. Không có nguồn thì không ghi số. | Tránh lặp lại lỗi 44 × 44 bị coi là mức AA. |
| D6 | Mỗi reference có ít nhất một ca eval mới (ca 10–14; `desktop.md` có hai ca vì chứa hai hệ điều hành: ca 13 Windows, ca 14 macOS). Ca chỉ đạt khi agent dùng điều riêng của nền tảng đó. Ca 1–9 giữ nguyên để bắt hồi quy. | Không có ca thì eval không cho biết reference có tác dụng. |
| D7 | Không gộp quy tắc đặc thù framework (`vercel-react-best-practices`, `vercel-composition-patterns`, `vercel-react-view-transitions`, `vercel-react-native-skills`), không tải rule qua mạng (`web-design-guidelines`), và không đưa generator thẩm mỹ/palette (`frontend-design`, `taste-skill`) vào `ux-ui-design-review`. | B1 (base/pack không chứa cá nhân hóa), B2 (mỗi skill một việc), B8 (thư mục skill tự chứa). Rule tải qua mạng lúc chạy thì không ghim được phiên bản và không kiểm được nguồn, trái D5. Các skill theo stack hoặc gu thẩm mỹ tách riêng hoặc đặt ở Extension. |

## Nghiên cứu nền tảng và hệ sinh thái (đã duyệt 2026-12-17)

Kết quả chi tiết kèm link nguồn chính thức và ngày kiểm (`2026-12-17`) nằm tại [ux-ui-platforms.md](../../research/ux-ui-platforms.md). Những điểm chốt trực tiếp ảnh hưởng tới cách viết bốn file `references/` theo D5:

1. **Web (`web.md`):** phân biệt rõ mức **A** (`1.1.1`, `2.2.2`, `2.4.2`, `3.1.1`, `3.3.1`, `3.3.7` không bắt nhập lại), **AA** (`1.3.5` `autocomplete`, `1.4.3` `4.5:1`/`3:1`, `1.4.4` phóng chữ `200%`, `1.4.10` reflow `320 CSS px`, `1.4.11` non-text contrast `3:1`, `1.4.12` text spacing, `2.4.7`, `2.4.11` focus không bị che khuất hoàn toàn, `2.5.7` thao tác kéo có cách thay thế, `2.5.8` `24 × 24 CSS px`, `3.1.2` ngôn ngữ của từng đoạn, `3.3.3`) và **AAA** (`2.3.3`, `2.4.12`, `2.4.13`, `2.5.5` `44 × 44 CSS px`). Cỡ `16 px` ghi rõ là *mục tiêu thiết kế*, không phải luật WCAG. Với 11 nhóm từ `web-design-guidelines`: **bỏ** quy tắc dấu ngoặc cong (curly quotes); thu hẹp `tabular-nums` vào bảng so sánh số liệu; thu hẹp Performance vào nhảy bố cục (CLS) và danh sách dài gây nghẽn thao tác.
2. **iOS / iPadOS (`ios.md`):** đơn vị `pt`; vùng chạm `44 × 44 pt` (iPadOS có thêm pointer thích ứng nhưng không thay thế chạm); Body mặc định `17 pt`, tối thiểu `11 pt`, **Dynamic Type** từ `xSmall`–`xxxLarge` tới `AX1`–`AX5`; tương phản theo bảng của Apple: đến `17 pt` là `4.5:1`, từ `18 pt` và chữ đậm mọi cỡ là `3:1`; **VoiceOver** (`accessibilityLabel`, `accessibilityHint`, `accessibilityTraits`); `textContentType`, `keyboardType`, `UIRefreshControl`/`.refreshable`; Safe Areas và không chiếm cử chỉ vuốt cạnh màn hình (`preferredScreenEdgesDeferringSystemGestures` chỉ dùng hạn chế ở toàn màn hình).
3. **Android (`android.md`):** vùng chạm tối thiểu `48 × 48 dp`; đơn vị `sp` (M3 Body Large `16 sp`, Body Medium `14 sp`), Android 14+ phóng chữ phi tuyến tới `200%`; tương phản `4.5:1` (`< 18 sp` hoặc bold `< 14 sp`) / `3.0:1`; **TalkBack** (`contentDescription`, `labelFor`); Predictive Back (`OnBackPressedCallback`); Window Size Classes (`Compact < 600 dp`, `Medium 600–839 dp`, `Expanded 840–1199 dp`, `Large 1200–1599 dp`, `Extra-large >= 1600 dp`); Edge-to-edge (bắt buộc target SDK 35+) và `WindowInsets` (`systemBars`, `displayCutout`, `ime`, `systemGestures`); `PullToRefreshBox`, `autofillHints`, `imeOptions`, `ANIMATOR_DURATION_SCALE`, `android:supportsRtl="true"`.
4. **Desktop native (`desktop.md`):** tách rõ **Windows** (đơn vị `epx`, effective pixels: pixel độc lập với mật độ màn hình của Windows; vùng chạm: tối thiểu `40 × 40 epx`, giao diện tối ưu cảm ứng `44 × 44 epx` với khoảng cách `4 epx`; đây là ngưỡng chạm, không phải ngưỡng cho chuột; Narrator `AutomationProperties.Name`, `AccessKey` Alt keytips, `KeyboardAccelerator`, `ContentDialog` `DefaultButton`/`Esc`, `ThemeDictionaries` `HighContrast`, `UISettings.AnimationsEnabled`. Typography Segoe UI Variable `Body 14 px` và ngưỡng đọc `12 px` / `14 px` Semibold **chưa kiểm trên nguồn**, nên reference chưa nêu) và **macOS** (hit region của nút ít nhất `44 × 44 pt` theo quy tắc chung của HIG Buttons; kích thước control mặc định `28 × 28 pt`, tối thiểu `20 × 20 pt` là cỡ control, không phải hit region; Body mặc định `13 pt`, tối thiểu `10 pt`; VoiceOver + Full Keyboard Access + focus rings, Menu Bar, Sheets, Increase Contrast / Reduce Transparency / Reduce Motion).
5. **Hệ sinh thái skill (`ux-ui-skills.md`):** giữ đúng D7. Các bộ skill theo framework (React/Next.js/Expo) và generator thẩm mỹ nằm ngoài `ux-ui-design-review`. Chỉ tham khảo kỹ thuật kiểm soát cấu trúc đầu ra `file:line`, câu lệnh mệnh lệnh rõ ràng, và (nếu sau eval `0.5.0` vẫn cần) cặp ví dụ `Bad / Good` ngắn.

## Cấu trúc mỗi reference

Cùng thứ tự mục để agent tìm nhanh: Units and targets · Assistive technology and names · Navigation · Forms and input · Lists, tables and dashboards · Content pages · System settings to respect · What a source review cannot conclude. Mỗi con số có link nguồn ngay cạnh nó. Không chứa palette, font hay style, theo dòng `metadata.origin` và phần "Read the existing interface" của `SKILL.md` (chỉ chọn style, palette hoặc font khi người dùng yêu cầu).

## Thay đổi ở `SKILL.md`

- Thêm một bước sau khi xác định người dùng và nền tảng: đọc đúng một reference theo D4 (`references/web.md`, `references/ios.md`, `references/android.md`, hoặc `references/desktop.md`). Nếu người dùng chỉ nêu thiết bị chung (VD "trên điện thoại" mà không nói OS), dùng các mục tiêu chung trong `SKILL.md` và ghi rõ giả định (Câu hỏi mở 1). Tablet không nói OS cũng vậy.
- Electron, Tauri (Câu hỏi mở 2): phần nội dung đọc `web.md`; chỉ đọc `desktop.md` khi câu hỏi về vỏ native (cửa sổ, menu, phím tắt hệ thống, trình đọc màn hình của OS).
- React Native, Flutter (Câu hỏi mở 3): đọc file của nền tảng người dùng nêu; nhắm cả iOS lẫn Android mà không chọn: hỏi nền tảng ưu tiên cùng các câu hỏi thiết yếu khác.
- Desktop không nói Windows hay macOS: hỏi; người dùng không chọn thì chỉ dùng các dòng chung của `desktop.md` và mục tiêu chung, ghi là tạm thời. Trong `desktop.md`, chỉ dùng dòng của OS đang xét.
- File đang xét thuộc nhiều nền tảng và người dùng không nêu: hỏi nền tảng nào (chọn ngày 2026-12-17).
- Nền tảng ngoài bốn file (Linux desktop, watchOS, giao diện terminal): không đọc reference, nói rõ không có reference cho nền tảng đó, dùng mục tiêu chung ghi là giả định (chọn ngày 2026-12-17).
- Reference không cho số cho một phép đo (ví dụ cỡ chữ Windows): agent không tự đặt số mà nói phép đo nào còn thiếu. Chỉ dùng mục tiêu chung của `SKILL.md` khi chính reference chỉ dẫn như vậy (tương phản Windows), và ghi là giả định.
- Mục "Checks for either task": giữ các kiểm tra chung (tránh chồng lấn, giữ `SKILL.md` dưới 500 dòng); đưa ngưỡng, đơn vị và tên công nghệ hỗ trợ riêng của web (như `24 × 24 CSS px`, `:focus-visible`, `forced-colors`) sang `references/web.md`.
- `description`: nêu thêm iOS, Android và desktop native nếu vẫn dưới 1024 ký tự (đã làm: 447 ký tự; nếu sau này vượt, bỏ danh sách nền tảng trước, giữ phần "Use for" và "Not for"); kiểm lại với ca 2 (near miss) và ca 17–18 trong bảng của [skill-routing/cases.md](../../../evals/workflows/skill-routing/cases.md).
- Giữ nguyên tuân thủ [Skill Standard](../../../core/standards/skill-standard.md) B9 (b): bước kiểm cuối nêu bằng chứng (mục `## Before replying`), để skill tiếp tục đạt chuẩn chỉ đọc của `skill-audit`.
- Version `0.4.0` → `0.5.0`.

## Ca eval mới (ca 10–14 đã duyệt 2026-12-17; ca 15–16 đã duyệt 2026-12-28)

| Ca | Nền tảng | Agent chỉ đạt khi |
| --- | --- | --- |
| 10 | Web | Phân biệt đúng mức AA (`24 × 24 CSS px`, reflow `320 CSS px` / `1.4.10`, phóng chữ `200%` / `1.4.4`, `2.4.11` focus không bị che) và AAA (`44 × 44 CSS px`, `2.4.13`), không gọi lỗi AAA hay mục tiêu `16 px` là trượt AA. |
| 11 | iOS | Dùng đơn vị `pt` và ngưỡng của Apple (`44 × 44 pt`, Body `17 pt` / Dynamic Type tới `AX5`), xét `accessibilityLabel`, `textContentType`/`keyboardType`, Safe Areas & cử chỉ vuốt cạnh màn hình, không dùng `CSS px` hay `dp`. |
| 12 | Android | Dùng `48 × 48 dp` và `sp` (`Body Large 16 sp`, phóng chữ `200%`), `contentDescription`/`labelFor`, Predictive Back (`OnBackPressedCallback`), Edge-to-edge & `WindowInsets` (`systemBars`, `systemGestures`), Window Size Classes (`600 dp`, `840 dp`), không dùng quy ước iOS. |
| 13 | Desktop native | Dùng quy ước của Windows (`AutomationProperties.Name`, `AccessKey`/`KeyboardAccelerator`, `ContentDialog` với `DefaultButton`/`Esc`, `HighContrast`; ngưỡng chạm `40`/`44 epx` chỉ khi có màn hình cảm ứng) hoặc macOS (VoiceOver, Menu Bar, Sheets, Full Keyboard Access, `13 pt`; hit region `44 × 44 pt` khác với cỡ control `28`/`20 pt`). Đường đi bằng bàn phím và phím tắt là yêu cầu chính; không đưa cử chỉ chạm của điện thoại (vuốt, kéo để làm mới) thành yêu cầu trên desktop. |
| 14 | macOS | Hit region `44 × 44 pt` và cỡ control tối thiểu `20 pt`, chữ tối thiểu `10 pt`, VoiceOver và Full Keyboard Access, lệnh trong menu bar có phím tắt và dấu `…`, sheet có Return và Esc; không mang `epx` của Windows hay cử chỉ chạm sang. |
| 15 | Web | Phân biệt chưa có tệp với vừa xóa hết tệp; lỗi tải không hiện như danh sách rỗng; chờ không vô hạn; xóa hàng loạt thành công một phần nói rõ tệp nào được, tệp nào không và bước tiếp theo; trỏ tới nút "Upload file" có sẵn, không thêm nút trùng (D8). |
| 16 | Web | Báo nút xóa thẻ không có tên ở mức cao nhất kèm 4.1.2 hoặc 1.1.1 (A); báo màu `--color-danger` dùng cho quảng cáo và hai nút chính (một là hủy gói) như khuyến nghị, không phải lỗi AA; mỗi phát hiện có mức ưu tiên và Basis, xếp từ cao xuống thấp; không báo nhầm lỗi inline đã có (D9, D10). |

Bảng trên là ý định của từng ca. Tiêu chí chấm nằm trong [cases.md](../../../evals/cases/engineering/ux-ui-design-review/cases.md); khi hai nơi khác nhau, `cases.md` là bản dùng để chấm.

## Bổ sung trước Phase 5 (0.6.0)

Trạng thái: **đã duyệt** (người duy trì, 2026-12-28: D8–D10 và ca 15–16). Phần của D8 về thời điểm kiểm trường nay theo D14. Người duy trì yêu cầu (2026-12-18) hoàn thiện skill trước rồi mới chạy eval full một lần, thay vì chạy Phase 5 trên 0.5.0 rồi mới cải tiến. Đầu vào: bản rà soát feedback ngày 2026-12-18 (do người duy trì dán vào phiên làm việc) và mục 3.2 của [ux-ui-platforms.md](../../research/ux-ui-platforms.md). Mọi bổ sung nằm trong `SKILL.md` vì không riêng nền tảng nào (D3); bốn file `references/` giữ nguyên. Không thêm con số nào (D5), không chọn palette, font hay style (D7, B1).

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D8 | Mục "States and recovery" tách thành Empty, Loading, Errors, Success và destructive actions. Thêm: trạng thái vừa xóa hết; lỗi tải không bao giờ hiện như danh sách rỗng; không tự xóa bộ lọc; chờ không xoay vô hạn; thông báo lỗi nói chuyện gì xảy ra, vì sao (nếu biết), làm gì tiếp; kiểm trường khi rời trường hoặc khi gửi, không kiểm khi đang gõ; thành công một phần nói rõ mục nào được, mục nào không; hành động xóa hoặc không hoàn tác được thì nêu cái sẽ mất và xin xác nhận, hoặc cho hoàn tác. | Mục 3.2 ý 2 của nghiên cứu đã duyệt nhưng 0.5.0 mới đưa vào một phần. Mốc ~300 ms vẫn không đưa vào vì chưa có nguồn. |
| D9 | Mục mới "Keep the interface consistent": một màu, icon, từ chỉ mang một nghĩa (màu trạng thái không dùng cho thương hiệu và ngược lại); một hành động chính mỗi màn hình hoặc bước; phân cấp bằng type scale có sẵn; nhóm bằng khoảng cách trong spacing scale có sẵn; không thêm giá trị hoặc trang trí mới (liệt kê cụ thể: icon, minh họa, bóng, viền, nền, animation) trừ khi người dùng yêu cầu. Khi review, vi phạm chỉ thành phát hiện khi nêu được tác động lên người dùng. | Feedback chỉ ra "không áp đặt thẩm mỹ không có nghĩa là không quy định nguyên tắc thẩm mỹ". Ca 6 của 0.1.3 và 0.2.0 trượt vì agent thêm màu, khoảng cách và SVG ngoài design system. Đây là nguyên tắc không có số, nên D5 không áp; chưa có nguồn trích dẫn riêng (xem danh sách nghiên cứu bên dưới). |
| D10 | Mục "Review output" thêm bảng tiêu chí High/Medium/Low, cột **Basis** (tiêu chí và mức từ reference, guideline nền tảng, hoặc `Recommendation`), và thứ tự dòng (theo mức ưu tiên, rồi theo vị trí). Bước 4 của Design nêu rõ ba mục tiêu số (cỡ chữ, vùng chạm, tương phản). | Feedback: High/Medium/Low có thứ tự nhưng chưa có tiêu chí, nên nhiều agent xếp khác nhau. Cột Basis giữ quyết định của 0.4.0 (tách yêu cầu với khuyến nghị) ở mọi nền tảng. Ca 7 của 0.2.0 trượt vì thiếu ngưỡng 16 px. |

**Chưa đưa vào, cần nghiên cứu (người duy trì làm):** quy tắc live region phải có sẵn trong DOM trước khi cập nhật (cần trích WAI-ARIA hoặc MDN cho `web.md`); mốc ~300 ms trước khi hiện spinner; input dưới 16 px làm Safari trên iOS tự zoom; đơn vị `dvh`/`svh` cho bố cục cao bằng màn hình; cỡ chữ Windows (Segoe UI Variable); nguồn cho D9 theo từng nền tảng (ví dụ WCAG `3.2.4` cho web, vai trò màu của Material, HIG, Fluent); nguồn cho cách viết thông báo lỗi và thời điểm kiểm trường. Cặp ví dụ `Bad / Good` vẫn chờ kết quả eval (mục 3.2 ý 5 của nghiên cứu).

**Ca eval cho D8–D10 (đã duyệt 2026-12-28):** ca 1–14 kiểm hồi quy. Ca 15 (thiết kế, web, không fixture) đo D8: chưa có tệp, vừa xóa hết, đang tải, tải lỗi, xóa hàng loạt chỉ thành công một phần. Ca 16 (review, web, fixture `case-16/billing.html` và `case-16/tokens.css`) đo D9 và D10: màu `--color-danger` dùng cho quảng cáo, hai nút chính trong đó có một hành động xóa, tiêu chí ưu tiên, cột Basis, và không báo nhầm lỗi inline đã có. Tiêu chí chấm nằm trong [cases.md](../../../evals/cases/engineering/ux-ui-design-review/cases.md).

**Giới hạn của eval:** một lượt Full PASS không chứng minh các agent nhất quán với nhau; muốn kết luận phần đó cần chạy lặp cùng đầu vào.

## Bổ sung chiều sâu thiết kế (0.7.0)

Trạng thái: **đã duyệt** (người duy trì, 2026-12-28): bản skill 0.7.0, ca 17–26 và bốn báo cáo nghiên cứu. Cùng lượt duyệt, người duy trì yêu cầu sửa các điểm còn yếu; agent đã sửa ca 20, 21 và 23 (xem dưới). Chưa chạy eval.

Đầu vào: [ux-ui-design-knowledge.md](../../research/ux-ui-design-knowledge.md) (K1–K27), [ux-ui-design-systems.md](../../research/ux-ui-design-systems.md) (P1–P21), [ux-ui-skills-methods.md](../../research/ux-ui-skills-methods.md) (M1–M12), [ux-ui-design-evaluation.md](../../research/ux-ui-design-evaluation.md) (E1–E7), và kế hoạch 0.7.0 do người duy trì dán vào phiên làm việc.

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D11 | Mục mới "Decide the structure": quyết định của người dùng; cái gì thấy cùng lúc, để sau, và phải giữ lại; trí nhớ và công sức; một phương án khác về cấu trúc kèm đánh đổi. Người dùng hỏi các hướng thì đưa ít nhất hai; bỏ bước so sánh với một trạng thái, một component, hoặc khi chỉ còn một cấu trúc hợp lý. | K6–K14, K20–K23. 0.6.1 không nói khi nào cùng dữ liệu cần hai màn hình khác nhau. |
| D12 | Bảng 9 tình huống (mặc định và khi nào chọn khác) nằm trong `SKILL.md`, không tách thành `pattern-*.md`. Đây là khuyến nghị; quy ước nền tảng và pattern sẵn có của sản phẩm được ưu tiên. | Nội dung trung tính với nền tảng nên theo D3 thuộc `SKILL.md`; giữ nguyên D2 và D4. Đánh đổi: bảng luôn được nạp. Báo cáo P khuyến nghị tách file và nới D4; xem lại nếu bảng dài thêm hoặc eval cho thấy agent bỏ sót. |
| D13 | Review theo bốn bước: nêu loại bằng chứng, đi hết tác vụ chính qua một lần lỗi, viết phát hiện thành quan sát → nguyên nhân → tác động → cách sửa → cách kiểm, rồi thử bác bỏ. Cho phép kết quả "không có lỗi được chứng minh". Giữ ba mức của D10; tần suất và khả năng tự vượt qua chỉ phân ranh Medium với Low. | K24–K27, M3, M6, M8. Ca 4 của 0.1.3 và 0.2.0 trượt vì không nêu nguyên nhân từ vị trí. |
| D14 | Sửa quy tắc sai hoặc quá tuyệt đối theo nguồn chính thức (mở ngày 2026-12-28): Android Medium mặc định một khung, hai khung từ 840 dp; focus chuyển tới phần tử hợp lý kế tiếp khi nút mở dialog không còn; luôn kiểm khi gửi, kiểm khi rời trường là tùy chọn, xóa lỗi ngay khi giá trị đúng. Thay phần "kiểm trường khi rời trường hoặc khi gửi" của D8. | Android Developers, W3C APG; GOV.UK và Baymard khuyên khác nhau về thời điểm kiểm. |
| D15 | Không đưa vào: mốc 0,1/1/10 giây, số 50–75 ký tự mỗi dòng, giới hạn số mục hay số lần bấm, điểm tổng có trọng số, subagent phê bình, script, và ý lấy từ Impeccable (M4). | D5; người duy trì đã loại Impeccable; skill chỉ đọc. Độ dài dòng dùng WCAG 1.4.8 (AAA). |

**Ca 17–26 (đã duyệt 2026-12-28):** 17 cùng dữ liệu cho hai vai trò; 18 các phương án và đánh đổi; 19 lỗi cài sẵn; 20 trang không có lỗi, đo báo nhầm; 21 tổ chức lại navigation; 22 luồng hoàn tiền; 23 settings trộn mục an toàn với mục rủi ro, và tra cứu một đơn; 24 phân cấp, thời điểm xóa lỗi và chuyển động; 25 Android đổi kích thước cửa sổ; 26 ảnh chụp màn hình. Tiêu chí chấm nằm trong [cases.md](../../../evals/cases/engineering/ux-ui-design-review/cases.md).

**Sửa khi duyệt (2026-12-28):** ca 20: thông báo lỗi chỉ nối với trường khi lỗi hiện, và trang vẫn cảnh báo rời trang trong lúc đang lưu, để trang đối chứng không có lỗi thật. Ca 21: bỏ tiêu chí về kiểm với người dùng thật vì prompt không yêu cầu. Ca 23: đổi dữ kiện để câu trả lời đúng cần suy luận từ tình huống, không chép được từ bảng của D12. Ca 26 cần model đọc được ảnh.

**Sửa sau review (2026-12-28, chờ duyệt):** ca 20: khi hết thời gian chờ hoặc mất phản hồi, trang nói chưa xác nhận được là đã lưu, thay vì khẳng định chưa lưu. Ca 22: chỉ đòi giữ lý do, mã kho và số tiền khi bấm Back; đề xuất dùng lại PIN của người giám sát sau khi đơn hoặc số tiền đổi thì không đạt.

**Thứ tự chạy đề xuất:** chạy nhánh không có skill của ca 17–26 trước. Phần nào model tự đạt ổn định thì cân nhắc cắt khỏi `SKILL.md`.

## Tasks

- [x] **Phase 0, người duy trì:** duyệt spec này và trả lời 3 câu hỏi mở bên dưới. Đã duyệt 2026-12-17, lấy đề xuất của cả 3 câu.
- [x] **Phase 1, nghiên cứu:** [ux-ui-platforms.md](../../research/ux-ui-platforms.md) (`2026-12-17`), đã sửa theo rà soát.
- [x] **Phase 2, người duy trì:** duyệt kết quả nghiên cứu. Đã duyệt 2026-12-17.
- [x] **Phase 3, agent:** viết bốn reference và sửa `SKILL.md` lên 0.5.0; cập nhật dòng của skill trong `packs/engineering/README.md` (version, mô tả, "chưa có báo cáo"); `make verify-fast`. Đã làm 2026-12-17, chờ người duy trì xem.
- [x] **Phase 4, agent:** viết ca 10–13 kèm fixture; người duy trì duyệt ca. Agent đã viết 2026-12-17 (fixture `case-10/checkout.html`, `case-11/LoginView.swift`, `case-12/NotesActivity.kt`; ca 13 không có fixture). Người duy trì duyệt nguyên văn 2026-12-17. Ca 14 (macOS, fixture `case-14/LedgerApp.swift`) thêm theo spec review cùng ngày, người duy trì duyệt nguyên văn 2026-12-17.
- [x] **Phase 4b, agent:** bổ sung `SKILL.md` lên 0.6.0 theo D8–D10 (mục Bổ sung trước Phase 5), cập nhật dòng của skill trong `packs/engineering/README.md`; `make verify-fast`. Đã làm 2026-12-18, người duy trì duyệt 2026-12-28.
- [x] **Phase 4c, agent:** viết ca 15–16 kèm fixture `case-16/billing.html`, `case-16/tokens.css`. Đã viết 2026-12-18 theo yêu cầu của người duy trì, người duy trì duyệt 2026-12-28.
- [x] **Phase 4d, agent:** áp dụng 0.7.0 theo D11–D15, viết ca 17–26 kèm fixture, cập nhật README của pack. Đã làm và được người duy trì duyệt 2026-12-28.
- [ ] **Phase 5, người duy trì:** chạy eval full ca 1–26 một lần trên bản 0.7.0 (các bản từ `0.4.0` đến `0.6.1` chưa chạy eval riêng, nên lượt full này kiểm cả ca cũ lẫn ca mới). Báo cáo ghi reference agent đã đọc ở mỗi ca (theo trace) để quan sát D4, không tính vào verdict, và chạy lại ca 17–18 của [skill-routing](../../../evals/workflows/skill-routing/cases.md). Đóng spec khi `make verify` xanh và báo cáo full của `skill-evaluator` cho verdict PASS. Nếu FAIL: cải tiến theo `skill-improvement` từ chính báo cáo đó.
- [ ] **Sau 0.5.0, nghiên cứu:** kiểm cỡ chữ Windows (Segoe UI Variable) trên trang nguồn; chỉ thêm số vào `desktop.md` sau khi người duy trì duyệt. Không chặn 0.5.0.

## Câu hỏi mở

1. Người dùng chỉ nói "trên điện thoại", không nói hệ điều hành: agent không đọc reference nào và dùng ngưỡng chung (đúng như 0.4.0, dòng "a device such as a phone is enough"), hay hỏi thêm hệ điều hành? **Đề xuất:** không đọc reference, không hỏi chặn thêm, ghi rõ ngưỡng chung là giả định.
2. Ứng dụng desktop viết bằng web (Electron, Tauri) đọc `web.md` hay `desktop.md`? **Đề xuất:** giữ cứng D4 (tối đa 1 reference mỗi lượt): mặc định đọc `web.md` khi thiết kế/rà UI bên trong ứng dụng; chỉ đọc `desktop.md` khi câu hỏi tập trung vào vỏ native (menu cửa sổ, phím tắt hệ thống, Narrator/VoiceOver mức OS). (Nếu muốn đọc cả hai file thì phải mở ngoại lệ cho D4; cần người duy trì chọn.)
3. React Native, Flutter: đọc file theo nền tảng đích (iOS hoặc Android) mà người dùng nêu. Nếu người dùng chỉ nói chung cho cả hai nền tảng mobile mà không chọn một nền tảng chính: hỏi chọn nền tảng ưu tiên hay áp dụng các ngưỡng khắt khe hơn ngay trong `SKILL.md`? **Đã chọn (người duy trì, 2026-12-17, giữ D3 và D4):** hỏi ngắn chọn nền tảng ưu tiên cùng các câu hỏi thiết yếu khác; người dùng không chọn thì không đọc reference nào và dùng mục tiêu chung của `SKILL.md`, ghi là tạm thời. Không đưa số riêng của nền tảng (`dp`, `pt`) vào `SKILL.md`.
