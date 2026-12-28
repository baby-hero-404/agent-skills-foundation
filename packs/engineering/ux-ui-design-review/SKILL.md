---
name: ux-ui-design-review
description: Design screens and flows or review UI source for usability, accessibility and design-system fit on web, iOS, Android, Windows or macOS. Apply platform-specific units and thresholds. Return a design or prioritized findings without editing. For QA on a running site use webapp-audit. Not for backend code or brand identity.
license: MIT
metadata:
  version: "0.7.0"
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
- **Hierarchy from existing steps.** Show importance with the existing type scale, weight and position, not with new sizes or colors. In a review, name the elements that compete with the primary action and what makes each one stand out; “lacks focus” is not a finding.
- **Grouping by space.** Related items sit closer together than separate groups, using steps of the existing spacing scale. A label sits closer to its own field than to the previous one. Do not wrap a border or card around a group that spacing already separates.
- **Nothing new.** Do not add a color, size, spacing, radius or font value, or an illustration, icon, shadow, border, background or animation, that the system does not already use, unless the user asks for it. If one seems needed, name the gap or list it as an open question.

In a review, a break of these rules is a finding only when you can name its effect on the user.

## Decide the structure

Start from the decision, not from components. The same data needs a different screen when the user has a different decision to make: a dispatcher choosing which order to handle next needs overdue orders first, with time left, status and owner in one row; a sales manager judging the month needs the trend, the comparison period and what caused the change.

1. **Decision:** name what the user decides or does next on this screen, and how often. If the request already names a solution, say which problem it is assumed to solve. When the two do not match, raise it as an open question; do not quietly design something else.
2. **Together, later, kept:** list what the user must see at the same time to decide, what can wait behind a labelled control, and what must survive Back, a correction, a failure or a change of window size.
3. **Memory and effort:** show or fill in anything the user would otherwise have to remember or retype from another step. Compare flows by the fields, decisions and switches of context they need, not by the number of clicks. Keep difficulty that belongs to the task, such as a required safety check, and remove difficulty the interface adds.
4. **Alternative:** compare the chosen structure with one plausible alternative that differs in steps, container or what is visible together, not in labels or style. Say what the choice gives up and for whom. When the user asks for options, describe at least two such structures and recommend one. Skip the comparison for a single state or component, or when a stated rule or the existing product leaves one reasonable structure.

These defaults hold until the platform convention, the product's existing pattern or the user's facts say otherwise. They are recommendations, never requirements.

| Situation | Default | Choose otherwise when |
| --- | --- | --- |
| Open one item from a list | A pane beside the list that does not block it, if the user compares the item with other rows | Short and self-contained: a dialog. Many sections, or needs its own link: a page. Too narrow for two panes: one at a time, keeping the selection and list position |
| Confirm or add a step inside a dialog | Change the content of that dialog, or move the task to a page; do not open a dialog over a dialog | The platform's own confirmation replaces the first dialog |
| Long form | One column on one page, in named sections | Later questions depend on earlier answers, or people stop and resume: named steps with progress, where Back keeps every answer and is separate from Cancel |
| Optional or rarely used fields and actions | Behind one labelled control that says what is inside | Used in most sessions, required, or compared with visible data: keep it visible |
| Settings | Apply at once, with visible confirmation, when each one is safe and easy to reverse | They depend on each other or affect money, access or live work: explicit Save and Discard, and a warning before leaving with unsaved changes. Never mix both on a page without showing what is already saved. An option for one task belongs on that task's screen |
| Long list or table | Pages with the total and current range, when people look for, return to or act on known rows | Browsing with no target: load more as they go. In both, show the active filters |
| Dashboard | Watching: few measures, sized by importance, each with the comparison that makes it good or bad. Finding causes: shared filters, and say which parts each filter changes | The next step is to work through items: an ordered list of what needs action comes first, not charts |
| Many choices or destinations | Keep them; group by what users look for, name each group by its contents, and add a sensible default or search | Never remove choices or pages to reach a fixed number of items or clicks. Replace names such as “General”, “Other” or “Advanced” when they hide unrelated items |
| First use | Let people start the real task; give one short tip where it is needed, which can be dismissed and does not return | Setup must be finished before the product works: a checklist with progress |

Labels use the words of the stated users. Flag internal or database terms, and mark the replacement as unverified when the users' vocabulary is unknown.

## Design

Deliver these parts in order. Keep the scope to the requested screen or state.

1. **For:** user, device/platform, the decision or task, and one consequence for the design (for example, frequent interruptions make preserving progress important).
2. **Structure, flow and hierarchy:** the chosen structure with its reason and what it gives up, then what users arrive with, what they see first, sections in reading order, visible field labels, the primary action and any other actions with their exact labels, and what happens next. Request only necessary information. Explain how to go back or cancel, and what is kept. A text sketch can clarify grouping.
3. **States and recovery:** give the actual message and action for each state that applies, and keep the user's input through every failure.
   - **Empty:** say plainly why the list is empty: no items yet, no matches for the current filters or search, or the user just removed the last item. A failed load is an error, not an empty list. Keep active filters visible and editable, and never clear them automatically. Point to the existing action **by label**: add the first item, change a filter, undo if the product already offers it, or retry. A second control with a different label but the same destination is still a duplicate.
   - **Loading:** show progress and prevent duplicate submissions while waiting. A wait never spins without end: when it runs long or fails, say so and offer the existing way to retry or cancel.
   - **Errors:** say what happened, why if it is known, and what to do next, in plain words rather than only a code. Always check on submit. Checking a field when the user leaves it is an option for strict formats, not a rule for every form; follow the product's existing behavior or its user research. Never mark a first entry wrong while the user is still typing it. Show how to correct each invalid field beside it, not only in a tooltip or a summary, and remove the message as soon as the value is valid. If only part of a batch succeeds, say which items did and which did not.
   - **Success and destructive actions:** confirm success. Before a deletion or any action that cannot be undone, name what will be lost and ask for confirmation, or offer undo.
4. **Access and open questions:** state the numeric targets for text size, touch target and contrast, from the platform reference or, without one, the general targets below marked as assumptions. Add keyboard focus and screen reader behavior. Identify any conflict with existing components and any decision still open.

## Review

1. **Name the evidence.** Source shows structure, names, states and handlers, but not the rendered look. A screenshot shows layout, hierarchy, wording and one state, but not accessible names, focus, keyboard behavior, other states or exact sizes. Never conclude from one what only the other, or a running app, can show.
2. **Trace the main task** from arrival to success, then through one failure and its recovery, before checking single elements. Look for what the user must remember between steps, work that can be lost, and moments when the user believes something false about what happened, what was saved or what it costs.
3. **Write each finding as a chain:** what is there (file and line, or the visible region), the cause in the design, the effect on the user's task, the smallest fix, and a check that would show it worked. Distinguish what is present from what might happen. Example: “The label cannot wrap and overflow is hidden; longer translations may be clipped,” not “I saw German text clipped.”
4. **Try to disprove it** before reporting it. Look for the part that already solves it, a platform or product convention that explains it, or a kind of user for whom it is fine. Drop a finding when you cannot say what a user would do wrong, miss or do more slowly: that is taste. A different structure from the table above is a finding only through its effect on this task.

A sound screen gets a short review. “No supported issues found” with the checks that remain is a complete answer; do not fill the table with improvements. Do not certify a page from source alone.

For form errors, locate every error container, its position relative to the fields, and any field-level associations. If the only error slot is a summary before the form, say so explicitly; explain the missing inline feedback separately and propose a field-specific fix. A slot does not prove which errors will appear at runtime.

## Checks for either task

- **Readability and touch:** without a platform reference, design for body text of at least 16 px, touch targets of at least 44 × 44 px with separation, and normal text contrast of at least 4.5:1. These are design targets, not a conformance verdict. A platform reference replaces them with that platform's units and thresholds, and tells which levels are requirements and which are recommendations.
- **Contrast:** check each theme independently using the actual adjacent colors. Large text and the visual cues needed to identify a control or its state may use 3:1; decorative borders are exempt. The platform reference says what counts as large text. If colors depend on an unknown background, state what must be measured. Never use color alone for meaning.
- **Interaction:** check keyboard order and activation, visible focus including any replacement for the default outline, and alternatives to hover. Check text alternatives for meaningful images and each control's accessible name: a named button can have a decorative image. Keep form labels visible when typing; connect hints and corrective messages to fields. Announce status changes to screen readers without moving focus away from the task. For each control that changes something in place (a toggle, copy, filter or automatic save), check the feedback, the result, and how to undo it or recover when it fails. Keep a destructive action visibly apart from the primary one.
- **Layout and navigation:** keep the current location, way back and primary action clear. Check narrow widths, zoom without clipping, text reflow, line spacing, long translations and declared page language. Respect reduced motion. Existing motion needs one job: give feedback, show a change of state, or show where something went; suggest removing motion that has none or repeats without end. Explain the effect on the task, not a preference.

## Review output

State what you inspected. Rate each finding by its effect on the user, not by how easy it is to fix. Set priorities after collecting all findings. Between Medium and Low, choose Medium when people meet the problem in most sessions or cannot notice or get past it themselves:

| Priority | Use when |
| --- | --- |
| High | Someone cannot complete the task or loses work: a needed control has no accessible name or cannot be reached by keyboard, a field has no label, content is cut off, input is lost, a wrong or destructive action is likely, or the user is left believing something false about money, data or whether it worked. Also any confirmed failure of a requirement the user named. |
| Medium | The task can be completed but with avoidable errors, delay or confusion; or a High effect that depends on conditions the source cannot show (longer translations, large text, a particular device), marked as unverified. |
| Low | Consistency and polish that do not slow the task, and improvements beyond a requirement the user named (for example a design target or a higher conformance level). |

**Basis** is the source and level from the platform reference you read (for example `WCAG 2.2 1.4.10 (AA)` or `HIG Buttons`), or `Recommendation` for a design target or usability advice. Never present a recommendation as a requirement. Order rows by priority, then by position in the source or screen. Report only supported issues; if none, say so. For a recommendation that depends on who the users are, name the condition under which it would not matter. End with what stays unverified, in two groups: behavior that a browser, device or assistive technology can settle, and assumptions that only the real users can settle. Give the smallest check for each, and say that a single review can miss problems.

```markdown
## UI review: <screen or file>

| # | Priority | Where | Problem and cause | Basis | Why a user would stumble | Smallest fix, and how to check it |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | High | <file:line or screen element> | <what is there, and why it causes the problem> | <criterion and level, guideline, or Recommendation> | <effect on the user> | <change>; <check> |
```

## Before replying

Check that numbers and units come from the platform reference you read, or from the general targets marked as assumptions. For a design, check the reply against the stated user, platform, constraints and access targets; check that each state that applies has its message and action; ask whether a user with a different decision would have got the same screen, and if so return to the decision; cite the existing element or token behind each reuse decision, or name the gap. For a review, remove findings that are taste or that the evidence cannot show, then verify each location, the evidence for the problem, its basis, its priority against the table above, the user impact and the specific remedy. Keep observations from source separate from checks that require a browser or device.
