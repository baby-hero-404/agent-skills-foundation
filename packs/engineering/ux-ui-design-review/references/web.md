# Web

Used by `ux-ui-design-review` when the interface runs in a browser: HTML, CSS or JavaScript source, a responsive site, a PWA, or the content area of an Electron or Tauri app. Units are CSS px. Sources were checked on 2026-12-17, and those for dialogs, validation and line width on 2026-12-28; each number links to its source. WCAG levels below come from WCAG 2.2, a W3C Recommendation for web content.

## Units and targets

- **Target size:** [2.5.8](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html) (AA) asks for at least 24 × 24 CSS px, or enough spacing, with exceptions: an equivalent control elsewhere, a target inside a sentence or constrained by line height, an unmodified browser control, or a size and presentation that is essential or legally required. [2.5.5](https://www.w3.org/WAI/WCAG22/Understanding/target-size-enhanced.html) (AAA) asks for 44 × 44 CSS px. A 24 × 24 target meets AA on size alone; recommending a larger one is a usability point, not an AA failure.
- **Text size:** WCAG sets no minimum font size; 16 px body text is this skill's design target. [1.4.4](https://www.w3.org/WAI/WCAG22/Understanding/resize-text.html) (AA): text resizes to 200% without losing content or function. [1.4.10](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html) (AA): content reflows at 320 CSS px width (256 CSS px height for horizontally scrolling content) without scrolling in two directions, unless two-dimensional layout is essential. [1.4.12](https://www.w3.org/WAI/WCAG22/Understanding/text-spacing.html) (AA): increased line, letter, word and paragraph spacing does not clip text.
- **Contrast:** [1.4.3](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) (AA): 4.5:1 for normal text, 3:1 for large text (at least 18 pt, about 24 px, or 14 pt bold, about 18.5 px). [1.4.11](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) (AA): 3:1 for the visual information needed to identify a control or its state; decorative borders are exempt.
- **Focus:** [2.4.7](https://www.w3.org/WAI/WCAG22/Understanding/focus-visible.html) (AA): a visible focus indicator. [2.4.11](https://www.w3.org/WAI/WCAG22/Understanding/focus-not-obscured-minimum.html) (AA): the focused element is not entirely hidden by sticky headers, footers or banners. [2.4.12](https://www.w3.org/WAI/WCAG22/Understanding/focus-not-obscured-enhanced.html) (AAA): no part of it is hidden. [2.4.13](https://www.w3.org/WAI/WCAG22/Understanding/focus-appearance.html) (AAA): an indicator at least as large as a 2 CSS px perimeter with 3:1 contrast between focused and unfocused states. Removing the default outline is fine when a `:focus-visible` rule replaces it with a clear indicator.

## Assistive technology and names

- Screen readers (NVDA, JAWS, VoiceOver) and keyboard-only use. Prefer native HTML elements to ARIA roles ([Using ARIA](https://www.w3.org/TR/using-aria/)).
- The accessible name comes from `aria-labelledby`, `aria-label`, native labelling (`<label>`, `alt`, the `value` of an `<input type="submit">`), or the element's own text content for buttons and links, so `<button>Save</button>` is named "Save"; `title` is a last resort ([accname](https://www.w3.org/TR/accname-1.2/)). [2.5.3](https://www.w3.org/WAI/WCAG22/Understanding/label-in-name.html) (A): the name contains the visible label. [4.1.2](https://www.w3.org/WAI/WCAG22/Understanding/name-role-value.html) (A): custom controls expose name, role, state and value.
- [1.1.1](https://www.w3.org/WAI/WCAG22/Understanding/non-text-content.html) (A): meaningful images have text alternatives; decorative images use `alt=""`. A button that already has a name does not need alternative text on its decorative image.
- [4.1.3](https://www.w3.org/WAI/WCAG22/Understanding/status-messages.html) (AA): status messages (results count, saved, error summary) are announced without moving focus.

## Navigation

- [2.4.2](https://www.w3.org/WAI/WCAG22/Understanding/page-titled.html) (A): each page has a title that describes it.
- Keep shareable state such as tabs and filters in the URL, so the browser Back button and a shared link return to the same view.
- When a dialog closes, return focus to the control that opened it. If that control no longer exists (the dialog deleted its row, for example), or the next step is clearly elsewhere, move focus to the element where the work continues ([Dialog pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/)). When the dialog confirms something hard to undo, consider placing the first focus on the least destructive action. The pattern is W3C guidance, not a WCAG requirement.
- [2.5.7](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html) (AA): functionality operated by dragging also works with a single pointer without dragging, unless dragging is essential or the behavior comes from the browser and is not changed by the author. [2.5.1](https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures.html) (A): multipoint or path-based gestures also work with a single pointer and no path, unless the gesture is essential (a freehand signature, for example).

## Forms and input

- [3.3.2](https://www.w3.org/WAI/WCAG22/Understanding/labels-or-instructions.html) (A): visible labels or instructions; a placeholder is not a label.
- [1.3.5](https://www.w3.org/WAI/WCAG22/Understanding/identify-input-purpose.html) (AA): fields about the user carry the matching `autocomplete` value, such as `email` or `given-name`.
- [3.3.1](https://www.w3.org/WAI/WCAG22/Understanding/error-identification.html) (A): the field in error is identified in text. [3.3.3](https://www.w3.org/WAI/WCAG22/Understanding/error-suggestion.html) (AA): the message suggests a correction. Connect it to the field with `aria-describedby`.
- **When to check a field:** guidance differs, so neither timing is a defect by itself. [GOV.UK](https://design-system.service.gov.uk/patterns/validation/) waits until the user submits the page, unless user research supports checking earlier. [Baymard](https://baymard.com/blog/inline-form-validation), from tests of online shops, checks when the user leaves the field. Both warn against checking before the user has finished typing. Baymard also removes the message on the keystroke that makes the value valid; an error that stays until the next submit tells the user a correct value is wrong.
- [3.3.7](https://www.w3.org/WAI/WCAG22/Understanding/redundant-entry.html) (A): do not ask again for information already entered in the same process, unless re-entry is essential.
- [3.3.8](https://www.w3.org/WAI/WCAG22/Understanding/accessible-authentication-minimum.html) (AA): no step of sign-in requires a cognitive function test (remembering a password, solving a puzzle, transcribing characters) unless there is an alternative method, a mechanism that helps (paste and password managers work, so do not block them), a test that only asks to recognize objects, or one that asks to identify non-text content (such as a photo) the user provided to the site. A CAPTCHA that asks to recognize objects passes 3.3.8 (AA); it does not pass [3.3.9](https://www.w3.org/WAI/WCAG22/Understanding/accessible-authentication-enhanced.html) (AAA).
- [3.3.4](https://www.w3.org/WAI/WCAG22/Understanding/error-prevention-legal-financial-data.html) (AA): legal, financial or data-changing submissions are reversible, checked or confirmed.

## Lists, tables and dashboards

- Reserve space for images and late content, so the layout does not shift under a pointer and cause a wrong click.
- A very long list that slows interaction needs pagination, incremental loading or a filter, not a longer page.
- Use tabular numerals only where values are compared down a column. Write dates and numbers so they cannot be misread (`03/04/2026` can be two dates).

## Content pages

- Long text that runs the full width of a wide window is hard to follow from line to line. [1.4.8](https://www.w3.org/WAI/WCAG22/Understanding/visual-presentation.html) (AAA) asks that users can get lines of at most 80 characters (40 for Chinese, Japanese and Korean); below AAA this is a recommendation. It does not apply to tables or short labels.
- Put the main point and any condition, price or warning at the start of its block, not at the end of a long paragraph.
- [2.4.6](https://www.w3.org/WAI/WCAG22/Understanding/headings-and-labels.html) (AA): headings and labels describe their topic or purpose.
- [3.1.1](https://www.w3.org/WAI/WCAG22/Understanding/language-of-page.html) (A): `<html lang>`. [3.1.2](https://www.w3.org/WAI/WCAG22/Understanding/language-of-parts.html) (AA): `lang` on passages in another language.
- [2.2.2](https://www.w3.org/WAI/WCAG22/Understanding/pause-stop-hide.html) (A): moving or auto-updating content that lasts more than 5 seconds can be paused, stopped or hidden.
- Leave room for longer translations; for right-to-left languages use `dir="rtl"` and logical CSS properties such as `margin-inline-start`.

## System settings to respect

- `prefers-reduced-motion`; [2.3.3](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html) (AAA) lets users turn off motion triggered by interaction.
- `prefers-color-scheme`: measure contrast in each theme on its own.
- `forced-colors: active`: controls and focus stay visible in the system's forced palette.
- Pointer: nothing works only on hover; put hover-only enhancements in `@media (hover: hover) and (pointer: fine)`. `touch-action: manipulation` avoids unintended double-tap zoom on controls.

## What a source review cannot conclude

- WCAG conformance: it requires accessibility support confirmed with browsers and assistive technology ([WCAG 2.2](https://www.w3.org/TR/2024/REC-WCAG22-20241212/)).
- How the page reflows at 320 CSS px, behaves at 200% text, or shifts while loading; what a screen reader announces; the real focus order.
- Smallest checks to name: open at 320 CSS px width and at 200% zoom, tab through the main task, and listen to the changed status with a screen reader.
