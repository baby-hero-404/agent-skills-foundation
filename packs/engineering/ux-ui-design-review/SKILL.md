---
name: ux-ui-design-review
description: Helps design and review web and mobile interfaces, covering layout, interaction, forms, navigation, color, type and accessibility. Asks who the end user is and which platform before proposing anything. Use for "design this screen", "review this UI", "make this page accessible". Does not pick a style or palette unless asked. Not for backend work.
license: MIT
metadata:
  version: "0.2.0"
  origin: "Adapted from ideas in https://github.com/nextlevelbuilder/ui-ux-pro-max-skill/blob/9ea32acb021f2a8cc1389cc941f9219c75d16e8e/.claude/skills/ui-ux-pro-max/SKILL.md (MIT). The industry palettes, style catalog and search tool are not carried over."
---

# UX/UI Design and Review

Help make an interface that its actual users can use. Most interface problems come from not knowing who the user is and where they use it, so find that out first. Then apply a small set of checks that catch the problems people hit most.

## When not to use

- The task is backend or API work with no interface: this skill does not apply.
- The user wants a brand identity, logo or marketing artwork: say that is outside this skill.
- The user wants the interface built in a specific framework: apply this skill to the design decisions, and follow the project's own components and conventions for the code.

## Steps

1. **Ask before designing,** if the user has not said: who uses it (their role, how often, how experienced), on what device and platform (phone, tablet, desktop, web, native), and what they must be able to do. Ask only what is missing, in one message. Ask the missing questions in the reply and wait. Propose a design when the user and platform are known.
2. **Read what exists.** For an existing interface, read its code, styles and components. Use the project's own design tokens, components and wording instead of inventing a second system. Take every color, spacing and type value from those tokens. When none fits, list the missing value as an open question instead of writing a new one. Reuse an action the screen already has instead of adding a second control for the same thing. Pick a style, palette or font only when the user asks for one or the project has none to follow.
3. **For a design,** describe the structure first: the screens or sections, the main action on each, and the order a user moves through them. Give the content of each element (labels, messages, empty and error states), then the layout in a text sketch if it helps.
4. **For a review,** open each screen or file and check it against the list below. Report each problem with its actual location and why a user would stumble on it. When something is missing, its location is the element that should carry it (for example, a missing label belongs to its input). For form errors, trace where the invalid field receives its feedback. When feedback appears only in a distant summary, report that placement as its own finding and give the inline change beside the affected field.
5. **Check against this list, most important first.**
   - **Accessibility:** text contrast of at least 4.5 to 1; every control reachable and usable by keyboard with a visible focus; images and icon-only buttons have text alternatives; meaning is never carried by color alone.
   - **Touch and interaction:** touch targets at least 44 by 44 pixels with space between them; nothing works only on hover; every action gives feedback, and waits show progress.
   - **Forms:** a visible label for every field (not only a placeholder); the error appears next to its field and says how to fix it; ask only for what is needed.
   - **Navigation:** the user always knows where they are; going back behaves predictably; the main actions are in reach.
   - **Layout and responsiveness:** works at phone width without horizontal scrolling; content reflows; zooming is not blocked.
   - **Type and color:** body text of at least 16 pixels with comfortable line spacing; a small, consistent set of colors with a defined meaning each.
   - **Theming and language:** check each theme (light, dark) against the contrast limits on its own; translations can run much longer than English, so labels and buttons have no fixed width that clips their text; the page declares its language.
   - **Motion:** short, meaningful, and respects the user's reduced-motion setting.
   - **States:** loading, empty, error and success are each designed, not left blank.
6. **Deliver** the design or the findings in the form below. Include the checks that affect the proposed design in the visible response. For a mobile form, state the 44 by 44 pixel touch minimum, the 4.5 to 1 text-contrast minimum, visible keyboard focus and screen reader labels, and how each inline error tells the user what to fix. Do not create or edit files unless the user asks for a change to them; a request to design or review is answered in the reply.

## Output

For a design: the user and platform assumed, the screens in order with the main action of each, the content and states of each element, and the open questions. For a review:

```markdown
## UI review: <screen or file>

| # | Priority | Where | Problem | Why a user would stumble | Suggested change |
| --- | --- | --- | --- | --- | --- |
| 1 | High | <file:line or screen element> | <problem> | <effect on the user> | <change> |
```

## Edge cases

- **The user will not say who the users are:** state the assumption you are using, mark the design as provisional, and note which decisions depend on it.
- **The project already has a design system:** follow it, and report only where the change departs from it.
- **The request mixes design and industry rules** (medical, financial, children): follow the user's stated requirements and the regulations they name; do not apply rules you assume for the industry.
