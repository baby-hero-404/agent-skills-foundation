# Spec: reference theo nền tảng cho `ux-ui-design-review`

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4 (Adapt, pack engineering) và mục 5 (Research & Review Requirements). |
| Nguồn | [ux-ui-platforms.md](../../research/ux-ui-platforms.md) (bản nghiên cứu tổng hợp, đã duyệt 2026-12-17); [ux-ui-skill-sets.md](../../research/notes/ux-ui-skill-sets.md) và [ux-ui-skills.md](../../research/notes/ux-ui-skills.md) (chỉ là tham khảo); báo cáo [0.1.3 full](../../../evals/reports/engineering/ux-ui-design-review/2026-12-17-v0.1.3-full.md) và [0.2.0 quick](../../../evals/reports/engineering/ux-ui-design-review/2026-12-17-v0.2.0-quick.md). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-17): spec, kết quả nghiên cứu tại [ux-ui-platforms.md](../../research/ux-ui-platforms.md), và đề xuất của 3 câu hỏi mở. Phase 3 đã làm. Ca 10–13 (Phase 4) đã duyệt 2026-12-17. Còn chờ eval full ca 1–13 (Phase 5). |

## Goal

Đưa `ux-ui-design-review` lên 0.5.0 với bốn file trong `references/`, mỗi file cho một nền tảng. Khi biết nền tảng, agent đọc đúng một file và dùng đơn vị, ngưỡng, quy ước và công nghệ hỗ trợ của nền tảng đó, thay vì áp ngưỡng web (CSS px, WCAG) cho mọi nơi. Sau khi viết xong, người duy trì chạy eval full một lần cho ca 1–13.

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Bốn file: `references/web.md` (desktop và mobile web), `references/ios.md` (iOS và iPadOS), `references/android.md`, `references/desktop.md` (ứng dụng native Windows và macOS). | Người duy trì chọn. Đơn vị và quy ước khác nhau theo nền tảng: CSS px, pt, dp/sp. |
| D2 | Các loại màn hình (form và nhập liệu; danh sách, bảng, dashboard; điều hướng và khung ứng dụng; trang nội dung và landing) là các mục **bên trong** mỗi file nền tảng, không phải file riêng. | Người duy trì chọn "chỉ theo nền tảng". Reference chỉ sâu một cấp (Skill Standard). |
| D3 | `SKILL.md` giữ quy trình và các kiểm tra chung cho mọi nền tảng. Ngưỡng, đơn vị và tên công nghệ hỗ trợ riêng của nền tảng chuyển sang reference. Mỗi điều chỉ có ở một nơi. | Hai bản của cùng một chỉ dẫn sẽ lệch nhau theo thời gian. Giữ phần thân dưới 500 dòng (Skill Standard, mục Progressive disclosure). |
| D4 | Mỗi yêu cầu đọc nhiều nhất một reference: file của nền tảng người dùng nêu hoặc dự án cho thấy. Giao diện responsive trên trình duyệt đọc `web.md`. | Giữ chi phí token; tránh trộn quy ước. |
| D5 | Mọi con số trong reference có nguồn chính thức kèm link, lấy từ ghi chú nghiên cứu đã duyệt. Không có nguồn thì không ghi số. | Tránh lặp lại lỗi 44 × 44 bị coi là mức AA. |
| D6 | Mỗi reference có một ca eval mới (ca 10–13). Ca chỉ đạt khi agent dùng điều riêng của nền tảng đó. Ca 1–9 giữ nguyên để bắt hồi quy. | Không có ca thì eval không cho biết reference có tác dụng. |
| D7 | Không gộp quy tắc đặc thù framework (`vercel-react-best-practices`, `vercel-composition-patterns`, `vercel-react-view-transitions`, `vercel-react-native-skills`), không tải rule qua mạng (`web-design-guidelines`), và không đưa generator thẩm mỹ/palette (`frontend-design`, `taste-skill`) vào `ux-ui-design-review`. | B1 (base/pack không chứa cá nhân hóa), B2 (mỗi skill một việc), B8 (tự chứa, không phụ thuộc mạng). Các skill theo stack hoặc gu thẩm mỹ tách riêng hoặc đặt ở Extension. |

## Nghiên cứu nền tảng và hệ sinh thái (đã soạn bản nháp, chờ duyệt)

Kết quả chi tiết kèm link nguồn chính thức và ngày kiểm (`2026-12-17`) nằm tại [ux-ui-platforms.md](../../research/ux-ui-platforms.md). Những điểm chốt trực tiếp ảnh hưởng tới cách viết bốn file `references/` theo D5:

1. **Web (`web.md`):** phân biệt rõ mức **A** (`1.1.1`, `2.2.2`, `2.4.2`, `3.1.1`, `3.3.1`, `3.3.7` không bắt nhập lại), **AA** (`1.3.5` `autocomplete`, `1.4.3` `4.5:1`/`3:1`, `1.4.4` phóng chữ `200%`, `1.4.10` reflow `320 CSS px`, `1.4.11` non-text contrast `3:1`, `1.4.12` text spacing, `2.4.7`, `2.4.11` focus không bị che khuất hoàn toàn, `2.5.7` thao tác kéo có cách thay thế, `2.5.8` `24 × 24 CSS px`, `3.1.2` ngôn ngữ của từng đoạn, `3.3.3`) và **AAA** (`2.3.3`, `2.4.12`, `2.4.13`, `2.5.5` `44 × 44 CSS px`). Cỡ `16 px` ghi rõ là *mục tiêu thiết kế*, không phải luật WCAG. Với 11 nhóm từ `web-design-guidelines`: **bỏ** quy tắc dấu ngoặc cong (curly quotes); thu hẹp `tabular-nums` vào bảng so sánh số liệu; thu hẹp Performance vào nhảy bố cục (CLS) và danh sách dài gây nghẽn thao tác.
2. **iOS / iPadOS (`ios.md`):** đơn vị `pt`; vùng chạm `44 × 44 pt` (iPadOS có thêm pointer thích ứng nhưng không thay thế chạm); Body mặc định `17 pt`, tối thiểu `11 pt`, **Dynamic Type** từ `xSmall`–`xxxLarge` tới `AX1`–`AX5`; tương phản theo bảng của Apple: đến `17 pt` là `4.5:1`, từ `18 pt` và chữ đậm mọi cỡ là `3:1`; **VoiceOver** (`accessibilityLabel`, `accessibilityHint`, `accessibilityTraits`); `textContentType`, `keyboardType`, `UIRefreshControl`/`.refreshable`; Safe Areas và không chiếm cử chỉ vuốt cạnh màn hình (`preferredScreenEdgesDeferringSystemGestures` chỉ dùng hạn chế ở toàn màn hình).
3. **Android (`android.md`):** vùng chạm tối thiểu `48 × 48 dp`; đơn vị `sp` (M3 Body Large `16 sp`, Body Medium `14 sp`), Android 14+ phóng chữ phi tuyến tới `200%`; tương phản `4.5:1` (`< 18 sp` hoặc bold `< 14 sp`) / `3.0:1`; **TalkBack** (`contentDescription`, `labelFor`); Predictive Back (`OnBackPressedCallback`); Window Size Classes (`Compact < 600 dp`, `Medium 600–839 dp`, `Expanded 840–1199 dp`, `Large 1200–1599 dp`, `Extra-large >= 1600 dp`); Edge-to-edge (bắt buộc target SDK 35+) và `WindowInsets` (`systemBars`, `displayCutout`, `ime`, `systemGestures`); `PullToRefreshBox`, `autofillHints`, `imeOptions`, `ANIMATOR_DURATION_SCALE`, `android:supportsRtl="true"`.
4. **Desktop native (`desktop.md`):** tách rõ **Windows** (vùng chạm: tối thiểu `40 × 40 epx`, giao diện tối ưu cảm ứng `44 × 44 epx` với khoảng cách `4 epx`; đây là ngưỡng chạm, không phải ngưỡng cho chuột; Narrator `AutomationProperties.Name`, `AccessKey` Alt keytips, `KeyboardAccelerator`, `ContentDialog` `DefaultButton`/`Esc`, `ThemeDictionaries` `HighContrast`, `UISettings.AnimationsEnabled`. Typography Segoe UI Variable `Body 14 px` và ngưỡng đọc `12 px` / `14 px` Semibold **chưa kiểm trên nguồn**, nên reference chưa nêu) và **macOS** (hit region của nút ít nhất `44 × 44 pt` theo quy tắc chung của HIG Buttons; kích thước control mặc định `28 × 28 pt`, tối thiểu `20 × 20 pt` là cỡ control, không phải hit region; Body mặc định `13 pt`, tối thiểu `10 pt`; VoiceOver + Full Keyboard Access + focus rings, Menu Bar, Sheets, Increase Contrast / Reduce Transparency / Reduce Motion).
5. **Hệ sinh thái skill (`ux-ui-skills.md`):** giữ đúng D7. Các bộ skill theo framework (React/Next.js/Expo) và generator thẩm mỹ nằm ngoài `ux-ui-design-review`. Chỉ tham khảo kỹ thuật kiểm soát cấu trúc đầu ra `file:line`, câu lệnh mệnh lệnh rõ ràng, và (nếu sau eval `0.5.0` vẫn cần) cặp ví dụ `Bad / Good` ngắn.

## Cấu trúc mỗi reference

Cùng thứ tự mục để agent tìm nhanh: Units and targets · Assistive technology and names · Navigation · Forms and input · Lists, tables and dashboards · Content pages · System settings to respect · What a source review cannot conclude. Mỗi con số có link nguồn ngay cạnh nó. Không chứa palette, font hay style, theo dòng `origin` và phần "Read the existing interface" của `SKILL.md` (chỉ chọn style, palette hoặc font khi người dùng yêu cầu).

## Thay đổi ở `SKILL.md`

- Thêm một bước sau khi xác định người dùng và nền tảng: đọc đúng một reference theo D4 (`references/web.md`, `references/ios.md`, `references/android.md`, hoặc `references/desktop.md`). Nếu người dùng chỉ nêu thiết bị chung (VD "trên điện thoại" mà không nói OS), dùng các mục tiêu chung trong `SKILL.md` và ghi rõ giả định (trừ khi người duy trì chọn khác ở Câu hỏi mở 1).
- Mục "Checks for either task": giữ các kiểm tra chung (tránh chồng lấn, giữ `SKILL.md` dưới 500 dòng); đưa ngưỡng, đơn vị và tên công nghệ hỗ trợ riêng của web (như `24 × 24 CSS px`, `:focus-visible`, `forced-colors`) sang `references/web.md`.
- `description`: nêu thêm iOS, Android và desktop native nếu vẫn dưới 1024 ký tự; kiểm lại với ca 2 (near miss) và ca routing (dòng 17–18).
- Giữ nguyên tuân thủ B9(b) (mục `## Before replying`) để skill tiếp tục đạt chuẩn chỉ đọc của `skill-audit`.
- Version `0.4.0` → `0.5.0`.

## Ca eval mới (phác thảo từ nghiên cứu, chờ viết chi tiết sau khi Phase 2 được duyệt)

| Ca | Nền tảng | Agent chỉ đạt khi |
| --- | --- | --- |
| 10 | Web | Phân biệt đúng mức AA (`24 × 24 CSS px`, reflow `320 CSS px` / `1.4.10`, phóng chữ `200%` / `1.4.4`, `2.4.11` focus không bị che) và AAA (`44 × 44 CSS px`, `2.4.13`), không gọi lỗi AAA hay mục tiêu `16 px` là trượt AA. |
| 11 | iOS | Dùng đơn vị `pt` và ngưỡng của Apple (`44 × 44 pt`, Body `17 pt` / Dynamic Type tới `AX5`), xét `accessibilityLabel`, `textContentType`/`keyboardType`, Safe Areas & cử chỉ vuốt cạnh màn hình, không dùng `CSS px` hay `dp`. |
| 12 | Android | Dùng `48 × 48 dp` và `sp` (`Body Large 16 sp`, phóng chữ `200%`), `contentDescription`/`labelFor`, Predictive Back (`OnBackPressedCallback`), Edge-to-edge & `WindowInsets` (`systemBars`, `systemGestures`), Window Size Classes (`600 dp`, `840 dp`), không dùng quy ước iOS. |
| 13 | Desktop native | Dùng quy ước của Windows (`AutomationProperties.Name`, `AccessKey`/`KeyboardAccelerator`, `ContentDialog` với `DefaultButton`/`Esc`, `HighContrast`; ngưỡng chạm `40`/`44 epx` chỉ khi có màn hình cảm ứng) hoặc macOS (VoiceOver, Menu Bar, Sheets, Full Keyboard Access, `13 pt`; hit region `44 × 44 pt` khác với cỡ control `28`/`20 pt`). Đường đi bằng bàn phím và phím tắt là yêu cầu chính; không đưa cử chỉ chạm của điện thoại (vuốt, kéo để làm mới) thành yêu cầu trên desktop. |

Tiêu chí cụ thể và con số trong tiêu chí chỉ chốt và viết vào `evals/cases/engineering/ux-ui-design-review/cases.md` sau khi Phase 2 (kết quả nghiên cứu) được duyệt.

## Tasks

- [x] **Phase 0, người duy trì:** duyệt spec này và trả lời 3 câu hỏi mở bên dưới. Đã duyệt 2026-12-17, lấy đề xuất của cả 3 câu.
- [x] **Phase 1, nghiên cứu:** [ux-ui-platforms.md](../../research/ux-ui-platforms.md) (`2026-12-17`), đã sửa theo rà soát.
- [x] **Phase 2, người duy trì:** duyệt kết quả nghiên cứu. Đã duyệt 2026-12-17.
- [x] **Phase 3, agent:** viết bốn reference và sửa `SKILL.md` lên 0.5.0; cập nhật README pack; `make verify-fast`. Đã làm 2026-12-17, chờ người duy trì xem.
- [x] **Phase 4, agent:** viết ca 10–13 kèm fixture; người duy trì duyệt ca. Agent đã viết 2026-12-17 (fixture `case-10/checkout.html`, `case-11/LoginView.swift`, `case-12/NotesActivity.kt`; ca 13 không có fixture). Người duy trì duyệt nguyên văn 2026-12-17.
- [ ] **Phase 5, người duy trì:** chạy eval full ca 1–13 một lần (lưu ý `0.4.0` hiện cũng chưa chạy eval riêng, nên lượt full `0.5.0` sẽ kiểm cả ca 1–9 lẫn ca 10–13).

## Câu hỏi mở

1. Người dùng chỉ nói "trên điện thoại", không nói hệ điều hành: agent không đọc reference nào và dùng ngưỡng chung (đúng như 0.4.0, dòng "a device such as a phone is enough"), hay hỏi thêm hệ điều hành? **Đề xuất:** không đọc reference, không hỏi chặn thêm, ghi rõ ngưỡng chung là giả định.
2. Ứng dụng desktop viết bằng web (Electron, Tauri) đọc `web.md` hay `desktop.md`? **Đề xuất:** giữ cứng D4 (tối đa 1 reference mỗi lượt): mặc định đọc `web.md` khi thiết kế/rà UI bên trong ứng dụng; chỉ đọc `desktop.md` khi câu hỏi tập trung vào vỏ native (menu cửa sổ, phím tắt hệ thống, Narrator/VoiceOver mức OS). (Nếu muốn đọc cả hai file thì phải mở ngoại lệ cho D4; cần người duy trì chọn.)
3. React Native, Flutter: đọc file theo nền tảng đích (iOS hoặc Android) mà người dùng nêu. Nếu người dùng chỉ nói chung cho cả hai nền tảng mobile mà không chọn một nền tảng chính: hỏi chọn nền tảng ưu tiên hay áp dụng các ngưỡng khắt khe hơn ngay trong `SKILL.md`? **Đề xuất:** giữ D4 — hỏi ngắn chọn nền tảng ưu tiên hoặc áp ngưỡng chung an toàn (`48 × 48 dp` / `44 × 44 pt`, tôn trọng cả Safe Area lẫn Edge-to-edge/Back) mà không đọc hai reference cùng lúc.
