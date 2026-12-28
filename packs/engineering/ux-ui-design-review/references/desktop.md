# Desktop native (Windows and macOS)

Used by `ux-ui-design-review` for native Windows apps (WinUI, Fluent) and macOS apps, and for the native shell of an Electron or Tauri app when the question is about windows, menus, system shortcuts or the OS screen reader. The content area of such an app follows `web.md`. Windows uses effective pixels (epx); macOS uses points (pt). Use only the lines marked for the OS you are working on, plus those marked **Both** and the unmarked ones; never carry a number from one OS to the other. Sources were checked on 2026-12-17, and those for button order, list/details, alerts and macOS settings on 2026-12-28; each number links to its source. Keyboard paths matter more here than touch: plan for mouse, keyboard and screen reader first, and for touch only when the device has a touch screen.

## Units and targets

- **Windows touch:** at least 40 × 40 epx for a touchable target; 44 × 44 epx with at least 4 epx of visible space between targets for a touch-optimized layout ([Touch interactions](https://learn.microsoft.com/en-us/windows/apps/develop/input/touch-interactions)). These are touch thresholds, not a requirement for mouse-only use.
- **macOS:** a button needs a hit region of at least 44 × 44 pt ([HIG Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons)). Controls are 28 × 28 pt by default and 20 × 20 pt at minimum ([HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)); that is the visible control, not the hit region.
- **Text, Windows:** follow the system Text size setting and do not fix the height of text containers. Font sizes for Windows are not checked against a source here: do not quote a number.
- **Text, macOS:** default 13 pt, minimum 10 pt; macOS has no Dynamic Type, so use the system font styles and let text grow without clipping ([HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)).
- **Contrast, macOS:** Apple's table: 4.5:1 for text up to 17 pt, 3:1 for 18 pt and larger and for bold text ([HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)).
- **Contrast, Windows:** no threshold is checked here. Use the general 4.5:1 target from `SKILL.md`, say it is an assumption, and make sure the app works under Contrast Themes ([High contrast themes](https://learn.microsoft.com/en-us/windows/apps/design/accessibility/high-contrast-themes)).

## Assistive technology and names

- **Windows:** Narrator reads UI Automation. Icon-only buttons and meaningful images need `AutomationProperties.Name`, or `AutomationProperties.LabeledBy` pointing to a visible label ([Expose basic accessibility information](https://learn.microsoft.com/en-us/windows/apps/design/accessibility/expose-basic-accessibility-information)).
- **macOS:** VoiceOver and Full Keyboard Access. Set `accessibilityLabel` and a standard role; every interactive control shows a focus ring when reached with Tab and activates with Return or Space.

## Navigation

- **Windows:** access keys show keytips when the user presses Alt; group them in scopes when a screen has many commands ([Access keys](https://learn.microsoft.com/en-us/windows/apps/design/input/access-keys)). Keyboard accelerators (Ctrl + key) appear in menus and tooltips ([Keyboard accelerators](https://learn.microsoft.com/en-us/windows/apps/design/input/keyboard-accelerators)). A `ContentDialog` sets a `DefaultButton`, which takes initial focus unless the dialog has an input and responds to Enter; Esc or a visible Cancel closes it. The action buttons come first from the left and the safe button (Cancel or Close) is the rightmost; only one `ContentDialog` can be open per window ([Dialog controls](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/dialogs-and-flyouts/dialogs)).
- **macOS:** every command lives in the menu bar with standard shortcuts; do not override system shortcuts. A sheet attaches to its parent window until the task finishes or is cancelled ([HIG Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets)). A label that opens another window or sheet ends with an ellipsis (…). In an alert, the default button is on the trailing side and Cancel usually on the leading side; skip the alert for a common action that can be undone ([HIG Alerts](https://developer.apple.com/design/human-interface-guidelines/alerts)). Settings open from the App menu and with Command-Comma, not from a toolbar button ([HIG Settings](https://developer.apple.com/design/human-interface-guidelines/settings)).
- **Both:** when a dialog or sheet closes, focus returns to the control that opened it, or to the next logical element if that control is gone. When the user makes the window narrow, content reflows or scrolls; it does not clip text or hide the primary action.

## Forms and input

- The whole form works from the keyboard in visual order; Enter triggers the default action and Esc cancels.
- Errors appear next to their field and say how to fix it; the screen reader reaches the message from the field.

## Lists, tables and dashboards

- Rows and cells can be reached and selected with the keyboard, and selection is announced by the screen reader.
- Columns and panes adapt when the window is resized, instead of requiring a fixed window size, and the selected item stays selected.
- **Windows:** list and details are side by side from 641 epx of window width, and stacked from 320 to 640 epx ([List/details](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/list-details)).
- **macOS:** a split view keeps the current item highlighted in the list pane and offers more than one way to bring back a hidden pane, such as a toolbar button and a menu command ([HIG Split views](https://developer.apple.com/design/human-interface-guidelines/split-views)).

## Content pages

- Text grows with the system text size without clipping.
- Layouts mirror for right-to-left languages (Windows `FlowDirection`).

## System settings to respect

- **Windows:** Contrast Themes (theme resources under the `HighContrast` key of `ThemeDictionaries`; set `HighContrastAdjustment="None"` only when semantic brushes already adapt), `UISettings.AnimationsEnabled`, text scaling, and `FlowDirection`.
- **macOS:** Reduce Motion, Dark Mode, Increase Contrast, Reduce Transparency, Show Toolbar Button Shapes, Differentiate Without Color, and right-to-left layout.

## What a source review cannot conclude

- What Narrator or VoiceOver reads, the real Tab order, how the app renders under a Contrast Theme, and whether shortcuts collide with system shortcuts.
- Smallest checks to name: run the task with the keyboard only and with Narrator or VoiceOver on, under a Contrast Theme or Increase Contrast, at the narrowest window width the app allows.
