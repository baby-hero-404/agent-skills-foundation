# iOS and iPadOS

Used by `ux-ui-design-review` for native iPhone and iPad apps, and for a React Native or Flutter app when the user names iOS as the platform. Units are points (pt); do not use CSS px or dp here. Sources were checked on 2026-12-17, and those for split views, nonmodal and stacked sheets, alerts and settings on 2026-12-28; each number links to Apple's Human Interface Guidelines (HIG). WCAG is a web standard: cite it for a native app only as Apple does, as guidance.

## Units and targets

- **Hit region:** a button needs a hit region of at least 44 × 44 pt ([HIG Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons)).
- **Control size:** default 44 × 44 pt, minimum 28 × 28 pt ([HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)). 28 pt is the size of the visible control, not a hit region.
- **Text:** default Body 17 pt, minimum 11 pt ([HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)). Support Dynamic Type from xSmall through xxxLarge and the accessibility sizes AX1 to AX5: containers grow vertically or stack, and text is not truncated.
- **Contrast:** Apple's table, based on WCAG AA: 4.5:1 for text up to 17 pt, 3:1 for 18 pt and larger, 3:1 for bold text of any size ([HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)). Check light and dark appearance separately, and provide higher contrast when Increase Contrast is on.
- **Safe areas:** keep content and controls inside the safe area, clear of the Dynamic Island, the sensor housing, the Home indicator and bars ([HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout)).

## Assistive technology and names

- VoiceOver, Switch Control, and Full Keyboard Access with a hardware keyboard.
- Icon-only buttons and custom controls need `accessibilityLabel` (SwiftUI `.accessibilityLabel`), plus `accessibilityHint` when the result is not obvious and `accessibilityTraits` for the role. Reading order follows the visual order of the task.

## Navigation

- A tab bar holds the top-level sections and keeps each tab's state ([HIG Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars)).
- A navigation stack goes back with the Back button at the top leading edge or a swipe from the leading edge.
- A sheet holds a task scoped to its parent, with a clear way to cancel or finish ([HIG Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets)). When it closes, VoiceOver focus returns to the control that opened it, or to the next logical element if that control is gone. Show one sheet at a time: close the first before opening another. When people need the parent view while they work, a sheet can be nonmodal.
- A split view suits a regular-width window, not a compact one such as an iPhone in portrait. Keep the current item highlighted in the list pane, and keep a way between panes at every iPad window width ([HIG Split views](https://developer.apple.com/design/human-interface-guidelines/split-views)).
- Do not show an alert for a common action that can be undone, even a destructive one. For an uncommon destructive action that cannot be undone, show one with a Cancel button ([HIG Alerts](https://developer.apple.com/design/human-interface-guidelines/alerts)).
- Do not take over system edge gestures (Home, app switching). Defer them with `preferredScreenEdgesDeferringSystemGestures` only in an immersive full-screen experience.
- iPadOS: the pointer complements touch and does not replace it, so keep touch-sized hit regions. Do not override system keyboard shortcuts.

## Forms and input

- Set `textContentType` so AutoFill works, and a `keyboardType` that fits the field (email, number).
- Labels stay visible while typing; errors appear next to their field and say how to fix it.

## Lists, tables and dashboards

- Options for one task, such as filtering a list or hiding parts of a view, belong on that screen. The app's settings hold general options that rarely change and do not repeat system settings ([HIG Settings](https://developer.apple.com/design/human-interface-guidelines/settings)).
- Pull to refresh with `UIRefreshControl` or `.refreshable`; check spacing at the largest Dynamic Type sizes.
- Rows grow with Dynamic Type instead of truncating; the last row scrolls clear of the Home indicator and tab bar.

## Content pages

- Text follows Dynamic Type up to AX5 without clipping or overlapping.
- Layouts mirror for right-to-left languages.

## System settings to respect

Reduce Motion, Dark Mode, Increase Contrast, Bold Text, Larger Text (Dynamic Type), Differentiate Without Color (do not show state by color alone), and right-to-left layout ([HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)).

## What a source review cannot conclude

- What VoiceOver reads and in which order, and whether every control is reachable with Switch Control or a keyboard.
- Whether the layout truncates at AX5, or overlaps the safe area on a particular device.
- Smallest checks to name: run the task with VoiceOver on, at the largest accessibility text size, on the smallest supported iPhone and on an iPad.
