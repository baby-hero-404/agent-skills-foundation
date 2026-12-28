# Android

Used by `ux-ui-design-review` for native Android apps (Views or Jetpack Compose), and for a React Native or Flutter app when the user names Android as the platform. Units are dp for layout and touch targets and sp for text; do not use CSS px or pt here. Sources were checked on 2026-12-17, and those for pane layouts on 2026-12-28; each number links to Android Developers or Material Design 3.

## Units and targets

- **Touch target:** at least 48 × 48 dp for every interactive element. An icon can be 24 dp when its touch area reaches 48 × 48 dp, for example with `sizeIn(minWidth = 48.dp, minHeight = 48.dp)` ([Compose accessibility defaults](https://developer.android.com/develop/ui/compose/accessibility/api-defaults)).
- **Text:** use sp for text sizes and line heights. Material 3 Body Large is 16 sp with a 24 sp line height; Body Medium is 14 sp with 20 sp ([M3 typography](https://m3.material.io/styles/typography)). From Android 14 the user can scale fonts up to 200%, non-linearly ([Android 14 features](https://developer.android.com/about/versions/14/features)): layouts must not clip at that size.
- **Contrast:** 4.5:1 for text smaller than 18 sp, or bold text smaller than 14 sp; 3:1 for text of 18 sp and larger, bold text of 14 sp and larger, and icons and active UI components ([Accessibility principles](https://developer.android.com/guide/topics/ui/accessibility/principles)).
- **Edge-to-edge:** apps targeting Android 15 (API 35) draw behind the status and navigation bars by default ([Edge-to-edge](https://developer.android.com/develop/ui/views/layout/edge-to-edge)). Pad content with `WindowInsets` (`systemBars`, `displayCutout`, `ime`) and keep important buttons and drag handles out of the `systemGestures` areas at the screen edges, unless they are excluded on purpose with `setSystemGestureExclusionRects`.

## Assistive technology and names

- TalkBack and Switch Access.
- Icon buttons and meaningful images need `contentDescription` (Views `android:contentDescription`, Compose semantics); decorative images set it to `null`. A `TextView` that labels a field points to it with `android:labelFor` ([Accessibility principles](https://developer.android.com/guide/topics/ui/accessibility/principles)).

## Navigation

- System Back and predictive back: handle back with `OnBackPressedCallback` instead of the deprecated `onBackPressed()` ([Predictive back](https://developer.android.com/guide/navigation/custom-back/predictive-back-gesture)).
- Adapt navigation to the window size class ([Window size classes](https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes)): Compact (below 600 dp) one column with a bottom navigation bar and bottom sheets; Medium (600–839 dp) a navigation rail, usually still with one pane; Expanded (840–1199 dp), Large (1200–1599 dp) and Extra-large (1600 dp and up) a rail or drawer with several columns.
- A dialog blocks the content behind it until it closes, then focus returns to a sensible control.

## Forms and input

- `autofillHints` (`username`, `password`, `emailAddress`) let autofill work; `imeOptions` (`actionNext`, `actionDone`, `actionSearch`) set the keyboard's action key.
- Errors appear next to their field and say how to fix it.

## Lists, tables and dashboards

- Pull to refresh with `PullToRefreshBox` in Compose Material 3.
- Lists add the bottom inset so the last item is not hidden behind the navigation bar.
- List and detail appear side by side from Expanded (840 dp). Medium and Compact show one at a time, and Back returns from the detail to the list ([Canonical layouts](https://developer.android.com/develop/adaptive-apps/guides/canonical-layouts)). Two panes on Medium are possible but need a strong reason, because they can look too packed ([Pane scaffold](https://developer.android.com/reference/kotlin/androidx/compose/material3/adaptive/layout/package-summary)).
- When the window changes size, keep the state: an open detail stays open when the window narrows, and its list item shows as selected when the window widens ([Canonical layouts](https://developer.android.com/develop/adaptive-apps/guides/canonical-layouts)).

## Content pages

- Text in sp follows the user's font size up to 200%.
- Declare `android:supportsRtl="true"` and use `start`/`end` instead of `left`/`right`.

## System settings to respect

Dark theme, font size and display size, Remove animations (`ANIMATOR_DURATION_SCALE`), high-contrast text, and right-to-left layout.

## What a source review cannot conclude

- What TalkBack reads and in which order; whether the layout holds at 200% font size; whether edge controls conflict with system gestures on a real device.
- Smallest checks to name: run the task with TalkBack on, at the largest font and display size, in gesture navigation, on a phone and on a Medium-width window.
