---
name: ux-ui-design-review
description: Designs web and mobile screens and reviews UI source for usability and accessibility. Use for screen flows, forms, empty states, design-system fit, or a static HTML/CSS review. Returns a design or prioritized findings in the reply, not file edits. For QA in a running browser use webapp-audit. Not for backend work or brand identity.
license: MIT
metadata:
  version: "0.4.0"
  origin: "Adapted from ideas in https://github.com/nextlevelbuilder/ui-ux-pro-max-skill/blob/9ea32acb021f2a8cc1389cc941f9219c75d16e8e/.claude/skills/ui-ux-pro-max/SKILL.md (MIT). The industry palettes, style catalog and search tool are not carried over."
---

# UX/UI Design and Review

**Answer in the conversation.** “Design the screen in this file” identifies the context, not permission to edit it. Read the supplied material; do not write files, run the app or install tools. For an explicit implementation request, apply the design guidance here and leave code changes and verification to the project's implementation workflow.

## Choose the task

- **Design:** propose how someone completes a task. Establish the user, device or platform, and goal from the request and existing UI. Ask only for missing essentials in one message, then wait. A device such as a phone is enough for a platform-neutral design; don't block on OS, style or other optional details. If the user declines to clarify, mark assumptions and the decisions that depend on them as provisional.
- **Review:** assess the supplied source, design or screenshot. Start with what it can show, even without an audience brief. Ask for a missing artifact if there is nothing to inspect. A live QA pass belongs to `webapp-audit`; backend-only work and brand artwork need neither workflow.

## Read the existing interface

Trace the main action through the screen, components, styles and relevant state logic. Identify current labels, destinations, tokens and variants before suggesting changes. Reuse the project's colors, spacing, type and components by name. If a value is missing, flag the gap rather than inventing a token. Without a design system, describe hierarchy and relationships. Choose a visual style, palette or font family only on request.

Respect the user's explicit constraints, including domain rules. Do not infer legal, medical or industry requirements from the product category.

## Design

Deliver these parts in order. Keep the scope to the requested screen or state.

1. **For:** user, device/platform, task, and one consequence for the design (for example, frequent interruptions make preserving progress important).
2. **Flow and hierarchy:** what users see first, sections in reading order, visible field labels, exact action labels and what happens next. Request only necessary information. Explain how to go back or cancel. A text sketch can clarify grouping.
3. **States and recovery:** give actual messages and actions for applicable states. Show progress and prevent duplicate submissions while waiting; preserve input on failure, show how to correct each invalid field beside it, and confirm success.
   - Say why a list is empty: no items yet, no matches, or a failed load. Keep active filters visible and editable. Point to the existing action **by label**: add the first item, change a filter, or retry as appropriate. A second control with a different label but the same destination is still a duplicate.
4. **Access and open questions:** include the numeric design targets below, keyboard focus and screen reader behavior in the reply. Identify any conflict with existing components and any decision still open.

## Review

Trace each finding to a file and line or identifiable element. Distinguish what is present from what might happen. Example: “The label cannot wrap and overflow is hidden; longer translations may be clipped,” not “I saw German text clipped.” Do not certify a page from source alone.

For form errors, locate every error container, its position relative to the fields, and any field-level associations. If the only error slot is a summary before the form, say so explicitly; explain the missing inline feedback separately and propose a field-specific fix. A slot does not prove which errors will appear at runtime.

## Checks for either task

- **Readability and touch:** design for body text of at least 16 px, touch targets of at least 44 × 44 px with separation, and normal text contrast of at least 4.5:1. These are design targets, not a blanket WCAG verdict. On the web, WCAG 2.2 AA target size is 24 × 24 CSS px with exceptions; 44 × 44 is the enhanced AAA criterion. Do not flag a 24 × 24 target as failing AA on size alone.
- **Contrast:** check each theme independently using the actual adjacent colors. WCAG AA allows 3:1 for large text and requires 3:1 for visual cues needed to identify active controls or their states, not every decorative border. If colors depend on an unknown background, state what must be measured. Never use color alone for meaning.
- **Interaction:** check keyboard order and activation, visible focus including any replacement for the default outline, and alternatives to hover. Check text alternatives for meaningful images and each control's accessible name: a named button can have a decorative image. Keep form labels visible when typing; connect hints and corrective messages to fields. Announce status changes to screen readers without moving focus away from the task.
- **Layout and navigation:** keep the current location, way back and primary action clear. Check narrow widths, zoom without clipping, text reflow, line spacing, long translations and declared page language. Respect reduced motion. Explain the effect on the task, not a preference.

## Review output

State what you inspected. Put blocked tasks and risk of lost work before friction and polish. Report only supported issues; if none, say so. End with unverified behavior and the smallest check that would resolve it.

```markdown
## UI review: <screen or file>

| # | Priority | Where | Problem | Why a user would stumble | Suggested change |
| --- | --- | --- | --- | --- | --- |
| 1 | High | <file:line or screen element> | <problem> | <effect on the user> | <change> |
```

## Before replying

For a design, check the reply against the stated user, platform, constraints and access targets. Cite the existing element or token behind a reuse decision. For a review, verify each location, the evidence for the problem, the user impact and the specific remedy. Keep observations from source separate from checks that require a browser or device.
