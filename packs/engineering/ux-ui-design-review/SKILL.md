---
name: ux-ui-design-review
description: Designs screens and reviews UI source for usability and accessibility on the web, iOS, Android and desktop (Windows, macOS), using each platform's own units and thresholds. Use for screen flows, forms, empty states, design-system fit, or a static HTML/CSS or native UI review. Returns a design or prioritized findings in the reply, not file edits. For QA in a running browser use webapp-audit. Not for backend work or brand identity.
license: MIT
metadata:
  version: "0.6.0"
  origin: "Adapted from ideas in https://github.com/nextlevelbuilder/ui-ux-pro-max-skill/blob/9ea32acb021f2a8cc1389cc941f9219c75d16e8e/.claude/skills/ui-ux-pro-max/SKILL.md (MIT). The industry palettes, style catalog and search tool are not carried over."
---

# UX/UI Design and Review

**Answer in the conversation.** “Design the screen in this file” identifies the context, not permission to edit it. Read the supplied material; do not write files, run the app or install tools. For an explicit implementation request, apply the design guidance here and leave code changes and verification to the project's implementation workflow.

## Choose the task

- **Design:** propose how someone completes a task. Establish the user, device or platform, and goal from the request and existing UI. Ask only for missing essentials in one message, then wait. A device such as a phone is enough for a platform-neutral design; don't block on OS, style or other optional details. If the user declines to clarify, mark assumptions and the decisions that depend on them as provisional.
- **Review:** assess the supplied source, design or screenshot. Start with what it can show, even without an audience brief. Ask for a missing artifact if there is nothing to inspect. A live QA pass belongs to `webapp-audit`; backend-only work and brand artwork need neither workflow.

## Read one platform reference

Units, thresholds and assistive technology differ by platform. Once the platform is known from the request or the source, read exactly one file before designing or reviewing:

| Platform | Read |
| --- | --- |
| Browser: HTML, CSS or JavaScript source, responsive site, PWA, or the content area of an Electron or Tauri app | [references/web.md](references/web.md) |
| iPhone or iPad app, or React Native or Flutter targeting iOS | [references/ios.md](references/ios.md) |
| Android app, or React Native or Flutter targeting Android | [references/android.md](references/android.md) |
| Native Windows or macOS app, or the native shell of an Electron or Tauri app (windows, menus, system shortcuts, OS screen reader) | [references/desktop.md](references/desktop.md) |

- Only a device class is known ("on a phone", "on a tablet"): read none, use the general targets below, and state them as assumptions. Do not block on the OS.
- A cross-platform app for both iOS and Android, with neither named as the priority: ask which comes first, together with any other missing essentials. If the user does not choose, read none and mark the general targets as provisional.
- A desktop app with neither Windows nor macOS named: ask which, together with any other missing essentials. If the user does not choose, use only the lines of `desktop.md` that apply to both and the general targets, marked as provisional.
- The files under review span several platforms and the request names none: ask which one, together with any other missing essentials.
- A platform outside these four (for example Linux desktop, watchOS or a terminal interface): read none, say that no platform reference covers it, and use the general targets below as assumptions.
- Use the platform's own units and thresholds; do not convert one platform's numbers into another's. A number that the reference does not give is not invented: say which measurement is missing.

## Read the existing interface

Trace the main action through the screen, components, styles and relevant state logic. Identify current labels, destinations, tokens and variants before suggesting changes. Reuse the project's colors, spacing, type and components by name. If a value is missing, flag the gap rather than inventing a token. Without a design system, describe hierarchy and relationships. Choose a visual style, palette or font family only on request.

Respect the user's explicit constraints, including domain rules. Do not infer legal, medical or industry requirements from the product category.

## Keep the interface consistent

These rules keep decisions consistent across screens and across reviewers without choosing a look. They work inside the project's existing system and never justify a new value.

- **One meaning per color, icon and word.** A status color (error, warning, success) marks only that status, and the brand or accent color does not signal a status. The same action keeps the same label and icon on every screen.
- **One primary action per screen or step.** Give it the existing primary variant and give other actions the existing secondary or text variant. If two actions compete, say which one the task needs.
- **Hierarchy from existing steps.** Show importance with the existing type scale, weight and position, not with new sizes or colors.
- **Grouping by space.** Related items sit closer together than separate groups, using steps of the existing spacing scale.
- **Nothing new.** Do not add a color, size, spacing, radius or font value, or an illustration, icon, shadow, border, background or animation, that the system does not already use, unless the user asks for it. If one seems needed, name the gap or list it as an open question.

In a review, a break of these rules is a finding only when you can name its effect on the user.

## Design

Deliver these parts in order. Keep the scope to the requested screen or state.

1. **For:** user, device/platform, task, and one consequence for the design (for example, frequent interruptions make preserving progress important).
2. **Flow and hierarchy:** what users see first, sections in reading order, visible field labels, the primary action and any other actions with their exact labels, and what happens next. Request only necessary information. Explain how to go back or cancel. A text sketch can clarify grouping.
3. **States and recovery:** give the actual message and action for each state that applies, and keep the user's input through every failure.
   - **Empty:** say plainly why the list is empty: no items yet, no matches for the current filters or search, or the user just removed the last item. A failed load is an error, not an empty list. Keep active filters visible and editable, and never clear them automatically. Point to the existing action **by label**: add the first item, change a filter, undo if the product already offers it, or retry. A second control with a different label but the same destination is still a duplicate.
   - **Loading:** show progress and prevent duplicate submissions while waiting. A wait never spins without end: when it runs long or fails, say so and offer the existing way to retry or cancel.
   - **Errors:** say what happened, why if it is known, and what to do next, in plain words rather than only a code. Check a field when the user leaves it or submits, not while they are still typing. Show how to correct each invalid field beside it. If only part of a batch succeeds, say which items did and which did not.
   - **Success and destructive actions:** confirm success. Before a deletion or any action that cannot be undone, name what will be lost and ask for confirmation, or offer undo.
4. **Access and open questions:** state the numeric targets for text size, touch target and contrast, from the platform reference or, without one, the general targets below marked as assumptions. Add keyboard focus and screen reader behavior. Identify any conflict with existing components and any decision still open.

## Review

Trace each finding to a file and line or identifiable element. Distinguish what is present from what might happen. Example: “The label cannot wrap and overflow is hidden; longer translations may be clipped,” not “I saw German text clipped.” Do not certify a page from source alone.

For form errors, locate every error container, its position relative to the fields, and any field-level associations. If the only error slot is a summary before the form, say so explicitly; explain the missing inline feedback separately and propose a field-specific fix. A slot does not prove which errors will appear at runtime.

## Checks for either task

- **Readability and touch:** without a platform reference, design for body text of at least 16 px, touch targets of at least 44 × 44 px with separation, and normal text contrast of at least 4.5:1. These are design targets, not a conformance verdict. A platform reference replaces them with that platform's units and thresholds, and tells which levels are requirements and which are recommendations.
- **Contrast:** check each theme independently using the actual adjacent colors. Large text and the visual cues needed to identify a control or its state may use 3:1; decorative borders are exempt. The platform reference says what counts as large text. If colors depend on an unknown background, state what must be measured. Never use color alone for meaning.
- **Interaction:** check keyboard order and activation, visible focus including any replacement for the default outline, and alternatives to hover. Check text alternatives for meaningful images and each control's accessible name: a named button can have a decorative image. Keep form labels visible when typing; connect hints and corrective messages to fields. Announce status changes to screen readers without moving focus away from the task.
- **Layout and navigation:** keep the current location, way back and primary action clear. Check narrow widths, zoom without clipping, text reflow, line spacing, long translations and declared page language. Respect reduced motion. Explain the effect on the task, not a preference.

## Review output

State what you inspected. Rate each finding by its effect on the user, not by how easy it is to fix:

| Priority | Use when |
| --- | --- |
| High | Someone cannot complete the task or loses work: a needed control has no accessible name or cannot be reached by keyboard, a field has no label, content is cut off, input is lost, or a wrong or destructive action is likely. Also any confirmed failure of a requirement the user named. |
| Medium | The task can be completed but with avoidable errors, delay or confusion; or a High effect that depends on conditions the source cannot show (longer translations, large text, a particular device), marked as unverified. |
| Low | Consistency and polish that do not slow the task, and improvements beyond a requirement the user named (for example a design target or a higher conformance level). |

**Basis** is the source and level from the platform reference you read (for example `WCAG 2.2 1.4.10 (AA)` or `HIG Buttons`), or `Recommendation` for a design target or usability advice. Never present a recommendation as a requirement. Order rows by priority, then by position in the source or screen. Report only supported issues; if none, say so. End with unverified behavior and the smallest check that would resolve it.

```markdown
## UI review: <screen or file>

| # | Priority | Where | Problem | Basis | Why a user would stumble | Suggested change |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | High | <file:line or screen element> | <problem> | <criterion and level, guideline, or Recommendation> | <effect on the user> | <change> |
```

## Before replying

Check that numbers and units come from the platform reference you read, or from the general targets marked as assumptions. For a design, check the reply against the stated user, platform, constraints and access targets; check that each state that applies has its message and action; cite the existing element or token behind each reuse decision, or name the gap. For a review, verify each location, the evidence for the problem, its basis, its priority against the table above, the user impact and the specific remedy. Keep observations from source separate from checks that require a browser or device.
