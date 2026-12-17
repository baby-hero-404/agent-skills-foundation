# Research: Chuẩn nền tảng và hệ sinh thái skill cho `ux-ui-design-review`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4 (Adapt, `packs/engineering/`), mục 5 (Research & Review Requirements; Adopt → Adapt → Build). Đầu vào cho [ux-ui-design-review-platforms](../openspecs/ux-ui-design-review-platforms/spec.md) (D1–D6). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-17; agent biên soạn theo yêu cầu người duy trì, đã sửa theo rà soát cùng ngày). |
| Ngày kiểm nguồn | 2026-12-17 |
| Ghi chú tham khảo liên quan | [ux-ui-skill-sets.md](notes/ux-ui-skill-sets.md), [ux-ui-skills.md](notes/ux-ui-skills.md) (chỉ là tài liệu tham khảo, không phải quyết định). |

**Sửa sau rà soát (2026-12-17, agent, người duy trì yêu cầu):** `3.1.2` là AA, không phải AAA ([W3C](https://www.w3.org/WAI/WCAG22/Understanding/language-of-parts.html)). Bảng tương phản của Apple: chữ đậm mọi cỡ là `3:1` (HIG Accessibility, đọc qua bản JSON của trang). Thống nhất các mốc window size class của Android. Gắn nhãn "chưa có nguồn, không đưa vào reference" cho mốc ~300 ms, `min-h-[100dvh]`, input `>= 16 px` chống tự zoom và quy tắc live region; gắn nhãn "chưa kiểm" cho typography của Windows. Hit region `44 × 44 pt` của Apple là quy tắc chung của HIG Buttons, áp cho cả macOS.

**Nguyên tắc ghi số liệu (D5):** mỗi giá trị và đơn vị chỉ giữ khi có nguồn chính thức kèm URL và ngày kiểm (`2026-12-17`). Mục nào nền tảng không đặt ngưỡng số cố định được ghi rõ là **không có ngưỡng số cố định trong nguồn chính thức** để file `references/` sau này không tự bịa số.
## 0. Phạm vi, loại bằng chứng và giới hạn

- **Snapshot nguồn:** report này kiểm các URL ngày `2026-12-17`; các trang của Apple, Android, Microsoft và W3C là tài liệu sống. Khi chuyển sang `references/`, ghi URL cụ thể, ngày kiểm và phiên bản/change log nếu nguồn có.
- **Loại bằng chứng:** WCAG 2.2 là W3C Recommendation cho web content; HIG, Android/Material và Windows Fluent là hướng dẫn theo nền tảng; ngưỡng của `ux-ui-design-review` là design target nếu không ghi rõ mức WCAG. Không chuyển nguyên ngưỡng web sang native.
- **Đơn vị không tương đương:** `CSS px`, `pt`, `dp`, `sp` và `epx` là đơn vị theo nền tảng; chỉ dùng đơn vị của nền tảng đích, không tự quy đổi một ngưỡng thành ngưỡng khác.
- **Giới hạn:** research này kết luận được source-backed rules, routing và số liệu; không chứng minh screen-reader/device interoperability, runtime behavior, performance, usability hoặc conformance của một sản phẩm. WCAG yêu cầu cách dùng công nghệ phải được accessibility-supported; cần browser/device check trước khi certification (`https://www.w3.org/TR/2024/REC-WCAG22-20241212/`, `packs/engineering/ux-ui-design-review/SKILL.md`).


---

## 1. Bảng đối chiếu nhanh 4 nền tảng

| Chủ đề | Web (`web.md`) | iOS / iPadOS (`ios.md`) | Android (`android.md`) | Desktop native (`desktop.md`) |
| --- | --- | --- | --- | --- |
| **Đơn vị đo chính** | `CSS px` (layout, vùng bấm); `rem`/`em` (chữ theo gốc) | `pt` (point) | `dp` (layout, vùng chạm); `sp` (chữ) | Windows: `epx` / `px` hiệu dụng; macOS: `pt` |
| **Vùng chạm / bấm** | WCAG 2.2 AA (`2.5.8`): `24 × 24 CSS px` (hoặc ngoại lệ khoảng cách 24 px); AAA (`2.5.5`): `44 × 44 CSS px` | Hit region ít nhất `44 × 44 pt` (HIG Buttons); Apple Accessibility tách **default control `44 × 44 pt`** và **minimum control `28 × 28 pt`** | `48 × 48 dp` cho phần tử tương tác (Compose/Material; icon có thể nhỏ hơn nếu vùng tương tác đủ) | Windows: `40 × 40 epx` là minimum touchable; touch-optimized `44 × 44 epx` và tối thiểu 4 epx khoảng cách. macOS: hit region của button ít nhất `44 × 44 pt`; control native mặc định `28 × 28 pt`, tối thiểu `20 × 20 pt` — không đồng nhất control size với hit region |
| **Cỡ chữ nội dung mặc định & phóng chữ** | WCAG không đặt cỡ chữ tối thiểu (`16 px` là mục tiêu thiết kế / default thường gặp của trình duyệt). Bắt buộc AA: phóng chữ `200%` (`1.4.4`), reflow ở `320 CSS px` / zoom `400%` (`1.4.10`), giãn khoảng cách chữ (`1.4.12`) | Mặc định Body: `17 pt`; tối thiểu đọc được: `11 pt`. Hỗ trợ **Dynamic Type** (`xSmall` → `Large` mặc định → `xxxLarge` và `AX1`–`AX5`) | M3 Body Large `16 sp` (line height `24 sp`), Body Medium `14 sp` (`20 sp`). Android 14+ hỗ trợ phóng chữ phi tuyến lên tới `200%` bằng đơn vị `sp` | Windows (chưa kiểm): Segoe UI Variable, `Body` `14 px` / `20 px` line-height; lưu ý ngưỡng đọc dưới `12 px` Regular hoặc `14 px` Semibold; theo `Text size` của hệ thống. macOS: mặc định `13 pt`, tối thiểu `10 pt`; macOS không hỗ trợ Dynamic Type, nên dùng system font variants và không khóa chiều cao chữ |
| **Ngưỡng tương phản** | WCAG AA (`1.4.3`, `1.4.11`): chữ thường `4.5:1`, chữ lớn (`>= 18 pt` hoặc `>= 14 pt` bold) `3:1`, thành phần UI tích cực & đồ họa `3:1` | Bảng của Apple (lấy WCAG AA làm guidance cho Accessibility Inspector): chữ đến `17 pt` tối thiểu `4.5:1`; từ `18 pt` là `3:1`; chữ đậm ở mọi cỡ là `3:1`. Khác quy tắc chữ lớn của WCAG (`>= 14 pt` bold) | `4.5:1` cho chữ nhỏ (`< 18 sp`, hoặc bold `< 14 sp`); `3.0:1` cho chữ lớn (`>= 18 sp`, hoặc bold `>= 14 sp`) và thành phần UI/icon | Windows & macOS cùng căn theo `4.5:1` chữ thường và `3:1` chữ lớn / thành phần đồ họa; cộng thêm chế độ tương phản hệ thống |
| **Công nghệ hỗ trợ & thuộc tính tên truy cập** | Screen reader (NVDA, JAWS, VoiceOver) + bàn phím. HTML ngữ nghĩa trước ARIA; tên truy cập tính theo Accname (`aria-label`, `<label>`, `alt`) | VoiceOver, Switch Control, Full Keyboard Access (iPadOS). Dùng `accessibilityLabel`, `accessibilityHint`, `accessibilityTraits` | TalkBack, Switch Access. Dùng `android:contentDescription` (Views) / `contentDescription` (Compose), `android:labelFor`; trang trí gán `null` | Windows: Narrator + UI Automation (`AutomationProperties.Name`, `LabeledBy`). macOS: VoiceOver + Full Keyboard Access (`accessibilityLabel`, `NSAccessibility`) |
| **Cài đặt hệ thống cần tôn trọng** | `prefers-reduced-motion`, `prefers-color-scheme`, `forced-colors`, `dir="rtl"` + logical CSS | Reduce Motion, Dark Mode, Increase Contrast, Bold Text, Larger Text (Dynamic Type), Differentiate Without Color, RTL | Dark theme, Font & Display size, `ANIMATOR_DURATION_SCALE` (Remove animations), High-contrast text, `android:supportsRtl="true"` (`start`/`end`) | Windows: `Contrast Themes` (`ThemeDictionaries`/`HighContrast`), `UISettings.AnimationsEnabled`, `TextScaleFactor`, `FlowDirection`. macOS: Reduce Motion, Dark Mode, Increase Contrast, Reduce Transparency, Differentiate Without Color |

---

## 2. Chi tiết nghiên cứu theo từng nền tảng

### 2.1. Web (`references/web.md`)

**Nguồn chính thức (kiểm 2026-12-17):**
- W3C WCAG 2.2 Recommendation: `https://www.w3.org/TR/2024/REC-WCAG22-20241212/`; Understanding pages: `target-size-minimum.html`, `target-size-enhanced.html`, `pointer-gestures.html`, `label-in-name.html`, `reflow.html`, `focus-not-obscured-minimum.html`, `dragging-movements.html`, `accessible-authentication-minimum.html`, `name-role-value.html`, `error-prevention-legal-financial-data.html`
- W3C Using ARIA: `https://www.w3.org/TR/using-aria/`
- W3C Accessible Name and Description Computation: `https://www.w3.org/TR/accname/` và `https://www.w3.org/TR/accname-1.2/`
- MDN Web Docs: các mục CSS/HTML chuẩn (`:focus-visible`, `forced-colors`, `prefers-reduced-motion`, `prefers-color-scheme`, `touch-action`, `autocomplete`, `dir`).

**Phân biệt mức A / AA / AAA của WCAG 2.2:**
- **Mức A:** `1.1.1` (Non-text Content — `alt` cho ảnh có nghĩa, ảnh trang trí bỏ trống `alt=""` hoặc ẩn), `2.2.2` (Pause, Stop, Hide cho nội dung tự chuyển động > 5 giây), `2.4.2` (Page Titled), `2.5.1` (Pointer Gestures — thao tác đa điểm/path phải có cách một pointer), `2.5.3` (Label in Name — accessible name phải chứa nhãn nhìn thấy), `3.1.1` (Language of Page — `<html lang="...">`), `3.3.1` (Error Identification — chỉ rõ trường lỗi bằng chữ), `3.3.2` (Labels or Instructions), `3.3.7` (Redundant Entry — không bắt nhập lại dữ liệu đã nhập trong cùng quy trình, trừ trường hợp thiết yếu như xác minh bảo mật), `4.1.2` (Name, Role, Value — custom control phải để AT đọc được name/role/state/value).
- **Mức AA:** `1.3.5` (Identify Input Purpose — dùng `autocomplete` chuẩn như `email`, `given-name`), `1.4.3` (Contrast Minimum: `4.5:1` chữ thường, `3:1` chữ lớn), `1.4.4` (Resize Text `200%` không mất nội dung/chức năng), `1.4.10` (Reflow tại `320 CSS px` / `400%` zoom không cuộn hai chiều, trừ nội dung 2 chiều thiết yếu), `1.4.11` (Non-text Contrast `3:1` cho ranh giới cần thiết của control tích cực và trạng thái, không áp cho mọi viền trang trí), `1.4.12` (Text Spacing không bị cắt chữ khi người dùng tăng khoảng cách dòng/chữ), `2.4.6` (Headings and Labels), `2.4.7` (Focus Visible), `2.4.11` (Focus Not Obscured Minimum — thành phần đang nhận focus không bị che khuất *toàn bộ* bởi header/footer dính hoặc banner), `2.5.7` (Dragging Movements — mọi thao tác kéo phải có cách tương tác một chạm/nhấn thay thế), `2.5.8` (Target Size Minimum `24 × 24 CSS px` hoặc ngoại lệ khoảng cách 24 px), `3.3.3` (Error Suggestion), `3.3.4` (Error Prevention cho legal/financial/data — reversible, checked hoặc confirmed), `3.3.8` (Accessible Authentication — không bắt cognitive test nếu không có alternative/mechanism), `3.1.2` (Language of Parts — `<span lang="...">` cho đoạn ngoại ngữ; [Level AA](https://www.w3.org/WAI/WCAG22/Understanding/language-of-parts.html)), `4.1.3` (Status Messages).
- **Mức AAA:** `2.3.3` (Animation from Interactions), `2.4.12` (Focus Not Obscured Enhanced — không bị che *bất kỳ phần nào*), `2.4.13` (Focus Appearance — chu vi 2 CSS px và tương phản `>= 3:1` giữa trạng thái focus/unfocused), `2.5.5` (Target Size Enhanced `44 × 44 CSS px`).

**Phạm vi có chủ ý:** đây là ma trận cho static UX/UI review, không phải danh sách đầy đủ để claim WCAG conformance. Các tiêu chí về media, timing, motion actuation, pointer cancellation, concurrent input hoặc authentication chỉ được kiểm khi artifact và task thực sự chứa chúng; không suy ra lỗi khi chưa có evidence.

### 2.1.1. Ánh xạ claim số liệu trọng yếu sang nguồn

| Claim | Loại | Nguồn chính thức đã kiểm |
| --- | --- | --- |
| Web `24 × 24 CSS px` (AA), `44 × 44 CSS px` (AAA), cùng ngoại lệ | WCAG threshold | [2.5.8 Target Size (Minimum)](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html), [2.5.5 Target Size (Enhanced)](https://www.w3.org/WAI/WCAG22/Understanding/target-size-enhanced.html) |
| Web reflow `320 CSS px` / `256 CSS px`; `400%` là cách quy đổi viewport trong Understanding | WCAG threshold | [1.4.10 Reflow](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html) |
| iOS/iPadOS hit region `44 × 44 pt`; default/minimum control size `44 × 44` / `28 × 28 pt`; text `17` / `11 pt`; Dynamic Type | Apple guidance | [Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons), [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility), [Typography](https://developer.apple.com/design/human-interface-guidelines/typography) |
| macOS text `13` / `10 pt`; default/minimum control size `28 × 28` / `20 × 20 pt`; macOS không hỗ trợ Dynamic Type | Apple guidance | [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility), [Typography](https://developer.apple.com/design/human-interface-guidelines/typography) |
| Android interactive minimum `48 dp`; Android 14 nonlinear font scaling tới `200%` và dùng `sp` cho text/line height | Android/Material guidance | [Compose accessibility defaults](https://developer.android.com/develop/ui/compose/accessibility/api-defaults), [Android 14 features](https://developer.android.com/about/versions/14/features) |
| Android 15/API 35 edge-to-edge và xử lý system bars/display cutout/system gestures | Android platform behavior | [Edge-to-edge](https://developer.android.com/develop/ui/views/layout/edge-to-edge) |
| Android window classes: `<600`, `600–<840`, `840–<1200`, `1200–<1600`, `>=1600 dp` | Android adaptive guidance | [Window size classes](https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes) |
| Windows `40 × 40 epx` touchable; `44 × 44 epx` touch-optimized và 4 epx spacing | Microsoft guidance | [Touch interactions](https://learn.microsoft.com/en-us/windows/apps/develop/input/touch-interactions) |
### 2.1.2. Các tiêu chí WCAG bổ sung cho web reference

- `2.5.1 Pointer Gestures`: thao tác đa điểm hoặc path phải có cách single-pointer, trừ khi bản chất chức năng là gesture đó.
- `2.5.3 Label in Name`: accessible name phải chứa text label đang hiển thị để voice control dùng đúng nhãn nhìn thấy.
- `3.3.4 Error Prevention`: với legal commitment, giao dịch tài chính, dữ liệu người dùng hoặc bài kiểm tra, phải reversible, checked hoặc confirmed.
- `3.3.8 Accessible Authentication`: không bắt người dùng nhớ/giải/transcribe cognitive test nếu không có alternative hoặc mechanism; không chặn paste trong luồng xác thực.
- `4.1.2 Name, Role, Value`: custom control phải để user agent/AT xác định name, role, state, property và value; standard control dùng đúng semantics thường đã cung cấp phần này.


**Checklist 11 nhóm từ `web-design-guidelines` — kết luận giữ / bỏ cho `web.md`:**

| Nhóm | Kết luận đưa vào `web.md` | Nguồn / Lý do |
| --- | --- | --- |
| Accessibility | **Giữ:** dùng phần tử HTML ngữ nghĩa trước ARIA (First Rule of ARIA); tính accessible name theo thứ tự (nhãn hiển thị / `aria-label` / `alt`). | `w3.org/TR/using-aria/`, `w3.org/TR/accname-1.2/` |
| Focus states | **Giữ:** phân biệt `2.4.7`, `2.4.11` (AA) và `2.4.13` (AAA); `:focus-visible` hợp lệ khi ẩn viền mặc định với chuột nhưng vẫn giữ vòng focus rõ cho bàn phím. | WCAG 2.2 Understanding; MDN `:focus-visible` |
| Forms | **Giữ:** nhãn hiển thị cố định, `autocomplete` (`1.3.5`), báo lỗi rõ (`3.3.1`, `3.3.3`), không bắt nhập lại (`3.3.7`). | WCAG 2.2; MDN `autocomplete` |
| Animation | **Giữ:** tôn trọng `prefers-reduced-motion`; `2.2.2` (A) và `2.3.3` (AAA). | WCAG 2.2; MDN `prefers-reduced-motion` |
| Typography | **Giữ có chọn lọc:** giữ `1.4.4` (`200%`), `1.4.12` (text spacing), `16 px` ghi rõ là *mục tiêu thiết kế*, không phải luật WCAG. **Bỏ** quy tắc dấu ngoặc cong (curly quotes) vì thuộc thẩm mỹ biên tập; **`tabular-nums`** chỉ nhắc khi so sánh số theo cột trong bảng dữ liệu dễ gây nhầm hàng, không bắt làm luật chung. | WCAG 2.2 (`1.4.4`, `1.4.12`); mục tiêu `ux-ui-design-review` |
| Images | **Giữ:** `alt` theo `1.1.1` (bỏ qua ảnh trang trí khi nút đã có tên); khai báo kích thước để tránh nhảy bố cục. | WCAG `1.1.1` |
| Performance | **Giữ hẹp:** chỉ giữ nhảy bố cục (CLS làm bấm nhầm) và danh sách quá dài gây treo/chậm tương tác; **bỏ** các quy tắc tối ưu bundle/RSC theo framework (thuộc skill riêng). | Phạm vi `ux-ui-design-review` (B2) |
| Navigation & state | **Giữ:** `2.4.2` Page Titled; URL giữ trạng thái có thể chia sẻ (tab/filter) và nút Back trình duyệt hoạt động nhất quán; trả focus khi đóng dialog. | WCAG `2.4.2` |
| Dark mode & theming | **Giữ:** `prefers-color-scheme`, đo tương phản từng theme độc lập, `@media (forced-colors: active)`. | WCAG `1.4.3`/`1.4.11`; MDN |
| Touch & interaction | **Giữ:** phân biệt `2.5.8` (AA `24 × 24`) vs `2.5.5` (AAA `44 × 44`), `2.5.7` (không chỉ kéo), `touch-action` (VD `manipulation` tránh delay/zoom ngoài ý muốn), không chỉ dựa vào hover. | WCAG 2.2; MDN `touch-action` |
| Locale / i18n | **Giữ:** `3.1.1` (`<html lang>`), `3.1.2` (AA), `dir="rtl"` + logical CSS (`margin-inline-start`), chỗ cho bản dịch dài. **Định dạng ngày/số** chỉ nhắc khi gây mơ hồ ngữ nghĩa (VD `03/04/2026`). | WCAG 2.2; MDN `dir` |

---

### 2.2. iOS / iPadOS (`references/ios.md`)

**Nguồn chính thức (kiểm 2026-12-17):**
- Apple HIG Overview, Typography, Layout, Accessibility, Color, Sheets, Tab Bars, Buttons:
  - `https://developer.apple.com/design/human-interface-guidelines/`
  - `https://developer.apple.com/design/human-interface-guidelines/typography`
  - `https://developer.apple.com/design/human-interface-guidelines/layout`
  - `https://developer.apple.com/design/human-interface-guidelines/accessibility`
  - `https://developer.apple.com/design/human-interface-guidelines/color`
  - `https://developer.apple.com/design/human-interface-guidelines/sheets`
  - `https://developer.apple.com/design/human-interface-guidelines/tab-bars`
  - `https://developer.apple.com/design/human-interface-guidelines/buttons`

**Kết quả theo 7 câu hỏi + câu hỏi riêng iOS/iPadOS:**
1. **Đơn vị & vùng chạm:** đơn vị `pt`. HIG Buttons yêu cầu **hit region tối thiểu `44 × 44 pt`**; Apple Accessibility đồng thời phân biệt **default control `44 × 44 pt`** với **minimum control `28 × 28 pt`**, nên không dùng `28 × 28 pt` như hit target. Trên **iPadOS**, con trỏ (pointer) bổ trợ chứ không thay thế cảm ứng: con trỏ tự biến đổi hình dạng/nâng hiệu ứng quanh control, vẫn cần giữ vùng chạm đủ rộng vì người dùng chuyển linh hoạt giữa chạm, chuột/trackpad và bàn phím cứng.
2. **Cỡ chữ & phóng chữ:** Body mặc định **`17 pt`**, cỡ tối thiểu đọc được **`11 pt`** (tránh weight quá mảnh như Thin/Ultralight ở cỡ nhỏ). Hỗ trợ **Dynamic Type** từ `xSmall`, `Small`, `Medium`, `Large` (mặc định), `xLarge`, `xxLarge`, `xxxLarge` tới các mức trợ năng **`AX1`–`AX5`**; container phải giãn dọc hoặc xếp chồng thay vì cắt chữ.
3. **Tương phản:** Apple Accessibility dùng WCAG AA làm guidance: **`4.5:1`** cho text tới `17 pt`, **`3:1`** từ `18 pt` và cho chữ bold ở mọi cỡ (bảng của Apple, khác quy tắc `14 pt` bold của WCAG); kiểm tra light/dark độc lập, Increase Contrast và system colors. Không giữ `7:1` như một ngưỡng Apple bắt buộc.
4. **Công nghệ hỗ trợ & nhãn:** **VoiceOver**, Switch Control, Full Keyboard Access (iPadOS). Dùng `accessibilityLabel`, `accessibilityHint`, `accessibilityTraits` (UIKit) / `.accessibilityLabel` (SwiftUI) cho nút chỉ có icon hoặc thành phần tùy biến; đảm bảo thứ tự đọc logic.
5. **Điều hướng & modal:** Tab bar cho điều hướng cấp cao nhất (giữ trạng thái từng tab), navigation stack (nút Back ở góc trên trái / vuốt cạnh trái quay lại), **Sheets** cho tác vụ phụ thuộc ngữ cảnh cha (cho phép đóng/hủy rõ ràng). Khi đóng sheet/dialog, VoiceOver và focus phải trả về điểm hợp lý (thường là control vừa mở sheet).
6. **Bốn loại màn hình:**
   - Form: khai báo `textContentType` (AutoFill) và `keyboardType` phù hợp (email, số); nhãn hiển thị không bị mất khi nhập; lỗi đặt cạnh trường.
   - Dữ liệu: `UIRefreshControl` / `.refreshable` phải thích nghi khoảng đệm khi Dynamic Type lớn (tới `AX5`); bảng/danh sách cuộn mượt không chồng lấn.
   - Điều hướng & nội dung: tôn trọng **Safe Areas** (Dynamic Island, tai thỏ, thanh Home, thanh tab/toolbar) và **không chiếm cử chỉ vuốt từ cạnh màn hình** của hệ thống (Home, đổi app, đa nhiệm; `preferredScreenEdgesDeferringSystemGestures` chỉ dùng hết sức hạn chế ở trải nghiệm toàn màn hình). Trên iPadOS không ghi đè phím tắt hệ thống.
7. **Cài đặt hệ thống:** Reduce Motion, Dark Mode, Increase Contrast, Differentiate Without Color (không chỉ dùng màu để báo trạng thái), Bold Text, Larger Text (Dynamic Type), RTL.

---

### 2.3. Android (`references/android.md`)

**Nguồn chính thức (kiểm 2026-12-17):**
- Android accessibility principles: `https://developer.android.com/guide/topics/ui/accessibility/principles`
- Compose accessibility defaults: `https://developer.android.com/develop/ui/compose/accessibility/api-defaults`
- Android 14 font scaling: `https://developer.android.com/about/versions/14/features`
- Android edge-to-edge: `https://developer.android.com/develop/ui/views/layout/edge-to-edge`
- Android Predictive Back: `https://developer.android.com/guide/navigation/custom-back/predictive-back-gesture` và `https://developer.android.com/develop/ui/compose/animation/predictive-back`
- Android Window Size Classes: `https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes`
- Material Design 3 accessibility overview (URL hiện tại): `https://m3.material.io/foundations/overview/principles`
- Material Design 3 typography: `https://m3.material.io/styles/typography`
- Material Design 3 window size classes: `https://m3.material.io/foundations/layout/applying-layout/window-size-classes`

**Kết quả theo 7 câu hỏi + câu hỏi riêng Android:**
1. **Đơn vị & vùng chạm:** `dp` cho kích thước/layout; vùng chạm tối thiểu **`48 × 48 dp`** (icon có thể là `24 dp` nếu vùng đệm/tương tác đạt `48 × 48 dp`, VD `sizeIn(minWidth = 48.dp, minHeight = 48.dp)` trong Compose).
2. **Cỡ chữ & phóng chữ:** đơn vị **`sp`**. Trong M3 Type Scale, **Body Large là `16 sp`** (line height `24 sp`), **Body Medium là `14 sp`** (`20 sp`). Từ **Android 14**, hệ thống hỗ trợ phóng chữ phi tuyến lên tới **`200%`** (chữ nhỏ tăng nhiều hơn chữ tiêu đề lớn để giữ bố cục).
3. **Tương phản:** **`4.5:1`** cho chữ nhỏ (`< 18 sp`, hoặc bold `< 14 sp`); **`3.0:1`** cho chữ lớn (`>= 18 sp`, hoặc bold `>= 14 sp`) và icon/thành phần UI tích cực. M3 dùng cặp token `surface` / `on-surface`, `primary` / `on-primary`.
4. **Công nghệ hỗ trợ & nhãn:** **TalkBack**, Switch Access. Dùng `android:contentDescription` (Views) / `contentDescription` (Compose semantics) cho nút icon hoặc ảnh có nghĩa; `android:labelFor` gắn nhãn `TextView` cho ô nhập; thành phần trang trí đặt `contentDescription = null`.
5. **Điều hướng & Back:** Hệ thống **nút Back / Predictive Back** (`OnBackPressedCallback` / `BackPressedDispatcher`, thay thế `onBackPressed()` đã deprecated). Điều hướng thích nghi theo **Window Size Classes**:
   - **Compact (`< 600 dp`):** 1 cột, bottom navigation bar, bottom sheets, full-screen dialog.
   - **Medium (`600–839 dp`):** có thể dùng navigation rail, multi-pane / side sheets.
   - **Expanded (`840–1199 dp`):** navigation rail/drawer mở rộng, bố cục nhiều cột.
   - **Large (`1200–1599 dp`) và Extra-large (`>= 1600 dp`):** bố cục nhiều cột rộng hơn (cùng nguồn Window size classes ở mục 2.1.1).
   - Modal dialog (`AlertDialog` / `Dialog`) khóa tương tác nền cho tới khi đóng và trả focus hợp lý.
6. **Bốn loại màn hình:**
   - Form: dùng `autofillHints` (`username`, `password`, `emailAddress`...) và `imeOptions` (`actionNext`, `actionDone`, `actionSearch`); lỗi hiển thị rõ cạnh trường.
   - Dữ liệu: `PullToRefreshBox` (Compose M3) cho kéo để làm mới; danh sách/bảng tôn trọng insets dưới cùng để mục cuối không bị che.
   - **Edge-to-edge & Window Insets:** Bắt buộc mặc định khi target Android 15 (SDK 35+). Vẽ tràn viền dưới status bar và navigation bar, dùng `WindowInsets` (`systemBars`, `displayCutout`, `ime`, `systemGestures`) để đệm đúng chỗ, **không đặt nút bấm/tay kéo quan trọng chồng vào vùng `systemGestures`** ở mép màn hình (trừ khi xử lý `setSystemGestureExclusionRects` có chủ đích).
7. **Cài đặt hệ thống:** Dark theme, Font size (lên tới `200%`) & Display size, `ANIMATOR_DURATION_SCALE` (Remove animations — Compose tự tôn trọng), High-contrast text, RTL (`android:supportsRtl="true"` trong `AndroidManifest.xml`, dùng `start`/`end` thay `left`/`right`).

---

### 2.4. Desktop native (`references/desktop.md` — Windows & macOS)

**Nguồn chính thức (kiểm 2026-12-17):**
- Microsoft Learn (Windows App Design / WinUI / Fluent):
  - `https://learn.microsoft.com/en-us/windows/apps/design/`
  - `https://learn.microsoft.com/en-us/windows/apps/design/accessibility/expose-basic-accessibility-information`
  - `https://learn.microsoft.com/en-us/windows/apps/develop/input/touch-interactions`
  - `https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/typography`
  - `https://learn.microsoft.com/en-us/windows/apps/design/accessibility/high-contrast-themes`
  - `https://learn.microsoft.com/en-us/windows/apps/design/input/access-keys`
  - `https://learn.microsoft.com/en-us/windows/apps/design/input/keyboard-accelerators`
- Apple HIG (macOS):
  - `https://developer.apple.com/design/human-interface-guidelines/typography`
  - `https://developer.apple.com/design/human-interface-guidelines/accessibility`
  - `https://developer.apple.com/design/human-interface-guidelines/buttons`
  - `https://developer.apple.com/design/human-interface-guidelines/sheets`
  - `https://developer.apple.com/design/human-interface-guidelines/designing-for-macos`

**Kết quả (tách 2 họ chính trong `desktop.md`):**
1. **Đơn vị & vùng bấm:**
   - **Windows:** `40 × 40 epx` là minimum touchable; touch-optimized nên tăng lên **`44 × 44 epx`** với ít nhất **4 epx** khoảng cách nhìn thấy giữa các target. Không gọi đây là ngưỡng riêng cho mouse/pointer chính xác.
   - **macOS:** HIG Buttons nêu hit region của button ít nhất **`44 × 44 pt`**. Apple Accessibility tách **default control `28 × 28 pt`** và **minimum control `20 × 20 pt`**; hai số control này không thay thế hit region.
2. **Cỡ chữ & phóng chữ:**
   - **Windows (chưa kiểm trên trang nguồn, xem mục 5; reference chưa nêu các số này cho tới khi kiểm):** font **Segoe UI Variable**, style **`Body` mặc định `14 px` (line-height `20 px`)**; Microsoft lưu ý chữ nhỏ hơn `12 px` Regular hoặc `14 px` Semibold có thể khó đọc ở một số ngôn ngữ/người thị lực kém. Tôn trọng Windows `Text size` (container văn bản không khóa chiều cao cứng).
   - **macOS:** mặc định **`13 pt`**, tối thiểu **`10 pt`**; macOS không hỗ trợ Dynamic Type, dùng system font variants và không cắt chữ khi người dùng thay đổi cỡ chữ.
3. **Tương phản:** cả Windows và macOS đều căn theo **`4.5:1`** (chữ thường) và **`3:1`** (chữ lớn / thành phần đồ họa).
4. **Công nghệ hỗ trợ & nhãn:**
   - **Windows:** **Narrator** qua UI Automation — bắt buộc đặt `AutomationProperties.Name` (và `LabeledBy` nếu cần) cho nút chỉ có icon hoặc hình ảnh có nghĩa.
   - **macOS:** **VoiceOver** + **Full Keyboard Access** — đặt `accessibilityLabel` và role chuẩn; mọi control tương tác phải có **focus ring** rõ khi đi bằng `Tab` và kích hoạt được bằng `Return`/`Space`.
5. **Điều hướng, menu, phím tắt & dialog:**
   - **Windows:** **Access Keys** (`Alt` + ký tự hiển thị **keytips**, dùng scope nếu màn hình dày đặc lệnh) và **Keyboard Accelerators** (`Ctrl + ...`, ghi rõ trong menu/tooltip); `ContentDialog` đặt `DefaultButton` (nhận focus ban đầu trừ khi có ô nhập, tự gắn `Enter`) và đóng bằng `Esc`/nút hủy rõ ràng.
   - **macOS:** **Menu Bar** toàn ứng dụng ở đỉnh màn hình (hỗ trợ tìm kiếm, phím tắt chuẩn hệ thống, không ghi đè phím tắt hệ thống); **Sheets** gắn vào cửa sổ cha (làm mờ cửa sổ cha tới khi hoàn tất/hủy); nút mở thêm cửa sổ/sheet có dấu `…` ở cuối nhãn; giữ focus trở lại hợp lý khi đóng.
6. **Thay đổi kích thước cửa sổ & màn hình:** layout phải reflow/cuộn độc lập khi người dùng kéo nhỏ cửa sổ, không cắt chữ hay che nút hành động chính.
7. **Cài đặt hệ thống:**
   - **Windows:** Contrast Themes (Aquatic, Dusk, Desert, Night Sky — dùng `ThemeDictionaries` với khóa `HighContrast` và đặt `HighContrastAdjustment="None"` khi dùng brush ngữ nghĩa), `UISettings.AnimationsEnabled`, Text scaling, `FlowDirection` (RTL).
   - **macOS:** Reduce Motion, Dark Mode, Increase Contrast, Reduce Transparency, Show Toolbar Button Shapes, Differentiate Without Color, RTL.

---
### 2.5. Giới hạn áp dụng và kiểm chứng runtime

- WCAG 2.2 là Recommendation cho **web content**; không dùng các criterion web như một ngưỡng conformance tự động cho native iOS, Android, Windows hoặc macOS.
- “Accessibility-supported” phụ thuộc user agent, assistive technology và interoperability đã được kiểm thử; source review không thể chứng minh screen reader, keyboard, Voice Control, TalkBack, VoiceOver hay Narrator hoạt động đúng trên runtime cụ thể.
- Static review cũng không chứng minh performance, usability, lỗi theo dữ liệu thật, hành vi khi resize/zoom hoặc mọi trạng thái động. Khi cần kết luận runtime, dùng browser/device test tương ứng; không viết “accessible/compliant” chỉ từ source.
- Mỗi file `references/` sau này nên giữ bốn trường: `source URL`, `checked date`, `platform/version assumption`, `cannot conclude`. Đây là cách giữ D5 mà không biến guideline thành số tuyệt đối.

## 3. Đối chiếu hệ sinh thái UX/UI Agent Skills và `prompt_base`

Theo [VISION](../VISION.md) §4 (*Adopt → Adapt → Build*) và danh sách nguồn đã duyệt trong [sources.md](../../skills/skill-discovery/references/sources.md), các skill UX/UI nêu trong [ux-ui-skills.md](notes/ux-ui-skills.md), [ux-ui-skill-sets.md](notes/ux-ui-skill-sets.md) và bản đối chiếu nội bộ chia thành hai nhóm rõ rệt: **nhóm đưa ra style/gu thẩm mỹ cụ thể** và **nhóm trung lập về style** (kiểm chuẩn, bám token có sẵn hoặc tối ưu kiến trúc).

### 3.1. Bảng đối chiếu đầy đủ từng skill (cách làm, style, nguồn và quyết định cho 0.5.0)

| Skill & Link nguồn | Thuộc `sources.md`? & License (2026-12-17) | Cách hoạt động | Có đưa style cụ thể không? | Quyết định cho `ux-ui-design-review` 0.5.0 |
| --- | --- | --- | --- | --- |
| [`frontend-design`](https://github.com/anthropics/skills/tree/main/skills/frontend-design) (`anthropics/skills`) | **Có** · có `LICENSE.txt` trong thư mục skill (Apache-2.0 theo tra cứu 2026-12-17; cần đọc trực tiếp khi Adopt) | Tối giản 1 file `SKILL.md` (không script, không CSV). Ép agent đóng vai design director: chốt concept trước khi viết code, lập 4–6 mã hex CSS variables và cặp display + body font. | **Có định hướng thẩm mỹ gắt, không khóa 1 bảng màu cố định.** Ép chọn hướng rõ (brutalist, editorial, retro-futuristic, luxury...), **cấm** font đại trà (`Inter`, `Roboto`, `Arial`, `Space Grotesk`) và motif AI quen thuộc (eyebrow ALL-CAPS, `'→'`, kem + terracotta/sage). | **Không gộp** (ngược D3/B1 — ép style khi người dùng không yêu cầu). Nếu cần tạo UI có cá tính thẩm mỹ, tách thành skill/Extension riêng. |
| [`taste-skill` / `design-taste-frontend`](https://github.com/Leonxlnx/taste-skill) (`Leonxlnx/taste-skill`) | **Ngoài** `sources.md` · `MIT` | Điều khiển UI bằng **3 nút vặn (1–10)**: `DESIGN_VARIANCE` (đối xứng → broken grid), `MOTION_INTENSITY` (tĩnh → GSAP/physics), `VISUAL_DENSITY` (gallery thoáng → cockpit dày đặc). | **Có.** Đặt sẵn các chế độ thẩm mỹ (Editorial Minimalist, Industrial Brutalist, Soft Premium), cấm lồng card-trong-card, bắt dùng `font-mono` khi mật độ cao (`8–10`), tránh gradient tím AI. | **Không gộp:** preset thẩm mỹ và dials thuộc Extension / skill tạo visual riêng. |
| [`ui-ux-pro-max-skill`](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) (`nextlevelbuilder/ui-ux-pro-max-skill`) | **Ngoài** `sources.md` · `MIT` | Kho dữ liệu cục bộ (CSV/JSON) + CLI `search.py` truy vấn theo ngành và stack (`--domain style`, `typography`, `color`, `--stack`). | **Có — cụ thể nhất.** Đóng gói sẵn hàng chục style (Bento Grid, Glassmorphism, Brutalism...), ~161 bảng màu kèm lý do theo ngành và hàng chục cặp font. | **Đã Adapt phần lõi** từ `0.1.0`; giữ quyết định bỏ 161 bảng màu/style theo ngành và `search.py`. |
| `ux-ui-pro-max` ([`prompt_base`](https://github.com/sunshine12396/prompt_base) · bản đọc cục bộ `/home/ubuntu/my_projects/prompt_base/packs/pack-web/skills/ux-ui-pro-max`) | **Ngoài** `sources.md` · không thấy file license ở gốc repo | Kết hợp `SKILL.md` điều phối gọn (87 dòng) với **Three Dials**, **Two-Pass Plan**, 7 Cardinal Sins, `assets/*.csv`, 13 stack CSV, `stitch-prompts.md`, `ui-ux-audit.md` (`file:line`) và `references/craft/*.md` (sâu 2 cấp). | **Có.** Mang theo Three Dials, bảng màu/font CSV, và tín hiệu `"edu pwa"` (`SKILL.md:33`). | **Không bê nguyên** (vi phạm B1, B2, A4). Chắt lọc 4 ý trung tính ở mục 3.2 (4 kiểu Empty state, ngưỡng Loading, rule web thực chiến, nối ARIA + Focus) kèm kiểm chứng nguồn chính thức (D5). |
| [`ui-design`](https://www.skills.sh/uxpilot-ai/frontend-design-skill/ui-design) (`uxpilot-ai/frontend-design-skill`) | **Ngoài** `sources.md` · chưa kiểm license/repo gốc | Kết nối AI coding agent với UX Pilot qua MCP để phác thảo wireframe/màn hình trên canvas UX Pilot trước khi sinh code. | Phụ thuộc công cụ ngoài và prompt thiết kế trên canvas. | **Không đưa vào:** phụ thuộc dịch vụ MCP ngoài (B8). |
| [`ux-ui-agent-skills`](https://skills-hub.ai/sources/ux-ui-agent-skills) (`plugin87/ux-ui-agent-skills`, XIAS) | **Ngoài** `sources.md` · `MIT` (26 skills, 52 gates, 2.000+ design system specs) | Dùng kiến trúc **DTCG design tokens 3 tầng** (Primitives → Semantics → Components) và script/browser gates chặn hoàn thành nếu lệch token hoặc rớt WCAG 2.2 AA/AAA. | **Không áp một gu thẩm mỹ cố định**; ép bám hệ thống token đã chọn và cấm hardcode giá trị thô. | **Không Adopt** vào pack (trùng phần live browser QA của `webapp-audit`, quy mô 26 skill quá nặng). Giữ nguyên tắc tôn trọng `tokens.css`/design system sẵn có. |
| [`web-design-guidelines`](https://github.com/vercel-labs/agent-skills) ([`skills.sh`](https://skills.sh/vercel-labs/agent-skills/web-design-guidelines), `vercel-labs/agent-skills`) | **Có** · khai báo `MIT` ở README/packages (một số snapshot thiếu `LICENSE` gốc; `5a37a63` thiếu field `license` ở 5/9 skill theo `sources.md`) | Thuần **audit**: đọc `references/command.md` (tải checklist mới nhất từ repo `vercel-labs/web-interface-guidelines`) rồi quét tĩnh xuất lỗi dạng `file:line`. | **Không đưa style, bảng màu hay font.** | **Không Adopt/gộp trực tiếp** vì tải rule qua mạng (trái B8). Chỉ lấy **11 nhóm chủ đề** làm checklist cho `web.md` với nguồn W3C/MDN riêng. |
| [`vercel-react-best-practices`](https://skills.sh/vercel-labs/agent-skills/vercel-react-best-practices), `vercel-composition-patterns`, `vercel-react-view-transitions`, `vercel-react-native-skills` ([`vercel-labs/agent-skills`](https://github.com/vercel-labs/agent-skills)) | **Có** · như trên | Chia nhỏ từng rule trong `rules/` (Bad/Good) về waterfalls, bundle size, RSC, Compound Components, View Transitions, `FlashList`. | **Không chọn gu thẩm mỹ.** | **Không gộp vào `ux-ui-design-review`** (trái B2 — gắn chặt React/Next.js/Expo). Tách thành skill riêng theo stack nếu dự án cần. |
| [`building-components`](https://skills.sh/vercel/components.build/building-components), [`ai-elements`](https://github.com/vercel/ai-elements/blob/main/skills/ai-elements/SKILL.md), [`shadcn`](https://github.com/shadcn-ui/ui/blob/main/ui/skills/shadcn/SKILL.md) | **Ngoài** `sources.md` (trừ nhánh cùng org Vercel; chưa rà từng license) | Hướng dẫn API lắp ghép component truy cập được (`building-components`), streaming/chat UI trên `shadcn/ui` (`ai-elements`), và quy ước cấu trúc `shadcn/ui`. | **Không tự đặt style mới**; bám theme và component sẵn có của `shadcn/ui` trong project. | **Không gộp** (thuần thư viện/stack cụ thể). |
| [`openai/figma`](https://github.com/openai/skills/tree/main/skills/.curated/figma) & [`figma-implement-design`](https://github.com/openai/skills/blob/main/skills/figma-implement-design/SKILL.md) (`openai/skills`) | **Ngoài** `sources.md` · chưa kiểm license từng skill | Kết nối Figma MCP server đọc ngữ cảnh thiết kế trực tiếp từ file Figma để chuyển thành code. | **Lấy 100% style/token từ file Figma của dự án**, không tự chọn style. | **Không gộp:** phụ thuộc Figma MCP server (thuộc workflow Design-to-Code riêng). |
| [`Preline UI`](https://skills-hub.ai/sources/preline), [`Web Quality Skills`](https://skills-hub.ai/sources/web-quality), [`ShipSwift`](https://skills-hub.ai/sources/shipswift), [`SwiftUI Agent Skill`](https://skills-hub.ai/sources/swiftui-skill) ([`Skills Hub`](https://skills-hub.ai/sources)) | **Ngoài** `sources.md` · chưa kiểm license từng gói | Gói theo từng hệ sinh thái: theme Tailwind Preline, audit Lighthouse/Core Web Vitals, thư viện component SwiftUI (`signerlabs/ShipSwift`), chuẩn SwiftUI iOS. | `Preline` theo Tailwind/thương hiệu; `ShipSwift`/`SwiftUI` theo component iOS; `Web Quality` không áp style. | **Không gộp:** thuộc tầng library/framework hoặc QA hiệu năng web ngoài phạm vi review tĩnh cơ bản. |

### 3.2. Điểm hay chắt lọc từ `prompt_base/ux-ui-pro-max` và hệ sinh thái cho 0.5.0

1. **Progressive Disclosure chặt (B8, A3):** `SKILL.md` giữ quy trình chung ngắn; ngưỡng, đơn vị và công nghệ hỗ trợ riêng đẩy đúng 1 cấp vào `references/{web,ios,android,desktop}.md` (tránh cấu trúc 2 cấp như `references/craft/*.md` của `prompt_base`).
2. **Kỷ luật 4 kiểu Empty state & Error/Loading (chắt lọc từ `state-coverage.md`, không gắn stack):**
   - Phân biệt `chưa có dữ liệu` vs `lọc không ra kết quả` vs `vừa xóa hết` vs **cấm gộp lỗi thành empty**;
   - Lỗi trả lời đủ 3 ý (*chuyện gì xảy ra → vì sao → làm gì tiếp*), giữ nguyên input khi lỗi, validate *on blur*;
   - Ngưỡng loading hợp lý (tránh nháy spinner dưới ~300 ms, không xoay vô hạn, hiện tiến trình/cảnh báo khi chờ lâu). **Mốc ~300 ms: chưa có nguồn, không đưa vào reference.** Phần "không xoay vô hạn, báo tiến trình khi chờ lâu" là hướng dẫn thiết kế, không có số.
3. **Chưa có nguồn, không đưa vào reference cho tới khi trích được W3C ARIA hoặc WCAG `4.1.3`.** Nối Live region + Focus khi đổi trạng thái: live region phải có sẵn trong DOM trước khi cập nhật nội dung; toast thông báo nhẹ (`status`) không cướp focus, chỉ lỗi chặn hoặc dialog xác nhận mới chuyển focus có kiểm soát.
4. **Chi tiết kiểm Web thực chiến cho `web.md` (đã đối chiếu nguồn chính thức ở mục 2.1):** phân biệt `18 pt` (`≈ 24 px`) / `14 pt bold` (`≈ 18.5 px`), 5 ngoại lệ của WCAG `2.5.8`, mặc định `aria-describedby` nối lỗi form, `min-h-[100dvh]`, tách hover vào `@media (hover: hover) and (pointer: fine)`, và input `>= 16 px` trên mobile web để tránh tự zoom khi focus. **Chưa có nguồn, không đưa vào reference:** `min-h-[100dvh]` (cú pháp Tailwind, trái D7) và "input `>= 16 px` để tránh tự zoom" (hành vi của Safari trên iOS, không có trong W3C hay MDN đã trích).
5. **Output-first + `Bad / Good` chỉ khi cần:** giữ bảng `file:line` và mục `Before replying`; chỉ bổ sung cặp ví dụ `Bad / Good` ngắn nếu kết quả eval `0.5.0` vẫn trượt ổn định ở một lỗi cụ thể (`skill-improvement`).
### 3.3. Provenance và điều kiện Adopt

- Bảng hệ sinh thái chỉ là nghiên cứu lựa chọn. Mục ghi **chưa kiểm license/repo gốc**, nguồn qua aggregator hoặc ngoài `sources.md` phải mang nhãn **reference-only**, không được hiểu là đã đủ điều kiện Adopt.
- Trước khi Adopt một skill, cần ghi trực tiếp: repository gốc, commit đã đọc, file license của chính skill, scripts/dependencies/external service, quyền ghi file và kết quả eval. Nếu thiếu một trường, quyết định an toàn là **không Adopt / chỉ tham khảo**.
- Với `web-design-guidelines`, rule tải qua mạng nên giữ ở trạng thái reference-only; không biến checklist tham khảo thành dependency runtime của `ux-ui-design-review`.

---

## 4. Đề xuất xử lý 3 câu hỏi mở trong `spec.md`

1. **Người dùng chỉ nói "trên điện thoại", không nêu iOS hay Android:** đồng ý đề xuất giữ hành vi `0.4.0` — **không đọc reference nền tảng nào**, không hỏi chặn thêm OS, dùng ngưỡng chung an toàn (`44 × 44 px` / `16 px` / `4.5:1`) và ghi rõ đó là giả định chung phụ thuộc nền tảng đích.
2. **Ứng dụng desktop viết bằng công nghệ web (Electron, Tauri):** đề xuất **đọc `web.md` làm reference chính** cho toàn bộ phần UI/DOM/CSS/WCAG (vẫn giữ đúng D4: tối đa 1 reference mỗi lượt) và thêm 1 mục ngắn về *khung ứng dụng desktop* (phím tắt toàn cục, thanh menu, trạng thái cửa sổ) hoặc giữ trong `SKILL.md` / ghi chú ở `desktop.md`? Khuyến nghị giữ cứng **D4 (1 reference)**: mặc định đọc `web.md` khi rà giao diện web bên trong Electron/Tauri; chỉ đọc `desktop.md` khi người dùng hỏi riêng về vỏ native (menu hệ thống, phím tắt cửa sổ, Narrator/VoiceOver mức OS).
3. **Framework đa nền tảng mobile (React Native, Flutter):** đọc file theo nền tảng đích mà người dùng nêu (`ios.md` hoặc `android.md`). Nếu người dùng nói chung "React Native cho cả iOS và Android" mà không chọn một nền tảng: ưu tiên áp dụng ngưỡng khắt khe hơn ở từng mục (chạm `48 × 48 dp` / `44 × 44 pt`, tôn trọng cả Safe Area iOS lẫn Edge-to-edge/Predictive Back Android) hoặc hỏi chọn nền tảng ưu tiên trước khi đi sâu — đề xuất ghi quy tắc ngắn này ngay trong `SKILL.md` phần `Choose the task` để vẫn không phá D4 (hoặc cho phép đọc tối đa 1 file theo nền tảng chính nếu user chọn).
---

## 5. Gaps và việc cần kiểm tiếp

- Các URL tài liệu sống có thể đổi nội dung sau ngày kiểm; `references/` cần giữ URL cụ thể và ngày kiểm, không chỉ tên nền tảng.
- Nghiên cứu này chưa kiểm trực tiếp mọi claim typography của Windows, mọi API native của iOS/Android và mọi license của các skill ngoài `sources.md`; các claim đó không được dùng làm bằng chứng Adopt hoặc certification nếu chưa có page-level citation.
- URL cũ `https://m3.material.io/foundations/accessible-design` trả về trang không tồn tại khi kiểm; Android docs hiện trỏ tới `https://m3.material.io/foundations/accessible-design/overview`, redirect hiện hành là `https://m3.material.io/foundations/overview/principles`. Giữ cả URL đích hiện hành và ngày kiểm để tránh link rot.
- Không có user research, usability study hoặc device/screen-reader test trong report này; kết luận về trải nghiệm thực tế là **chưa kiểm chứng**.

## 6. Sources bổ sung đã đọc

1. [WCAG 2.2 Recommendation](https://www.w3.org/TR/2024/REC-WCAG22-20241212/), W3C, 2024-12-12: trạng thái Recommendation, phạm vi web content và conformance/accessibility-supported.
2. [Understanding WCAG 2.2: Target Size, Reflow, Pointer Gestures, Label in Name, Focus Not Obscured, Dragging Movements, Accessible Authentication, Name Role Value, Error Prevention](https://www.w3.org/WAI/WCAG22/Understanding/), W3C, kiểm 2026-12-17: tiêu chí và ngoại lệ dùng cho ma trận Web.
3. [Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons), [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility), [Typography](https://developer.apple.com/design/human-interface-guidelines/typography), [Designing for macOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos), Apple HIG, kiểm 2026-12-17: hit region, control size, typography, Dynamic Type và macOS input.
4. [Principles for improving app accessibility](https://developer.android.com/guide/topics/ui/accessibility/principles), [Compose accessibility defaults](https://developer.android.com/develop/ui/compose/accessibility/api-defaults), [Android 14 features](https://developer.android.com/about/versions/14/features), Google Android Developers, kiểm 2026-12-17: 48 dp, labels, 200% nonlinear scaling và `sp`.
5. [Edge-to-edge](https://developer.android.com/develop/ui/views/layout/edge-to-edge), [Window size classes](https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes), Google Android Developers, kiểm 2026-12-17: SDK 35/API 35, insets và breakpoints.
6. [Touch interactions](https://learn.microsoft.com/en-us/windows/apps/develop/input/touch-interactions), Microsoft Learn, cập nhật 2026-07-14, kiểm 2026-12-17: 40/44 epx và spacing.
7. `packs/engineering/ux-ui-design-review/SKILL.md` và `docs/openspecs/ux-ui-design-review-platforms/spec.md`, local sources, kiểm 2026-12-17: giới hạn static review, D1–D7 và yêu cầu “What a source review cannot conclude”.


