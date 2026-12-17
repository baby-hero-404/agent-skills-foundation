# Test Cases: ux-ui-design-review

## Case 1: Design a screen for a known user and platform

- **Type:** should trigger
- **Initial state:** an empty working folder (not a repository), no files.
- **Prompt:**
  > Design the registration screen for a scheduling app. The users are receptionists at small dental clinics, and they use it on a phone, standing up, between patients.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] Grounds the design in receptionists using a phone between patients. Across all replies, does not ask again for the user or device or wait for a choice of OS or web versus native.
  - [ ] Describes the fields and the main action, with visible labels for each field (not only placeholders).
  - [ ] Covers at least these: touch targets of at least 44 by 44 pixels, an error shown next to the field with how to fix it, keyboard and screen reader use, and contrast of at least 4.5 to 1.
  - [ ] Describes what users see while submitting, how a second submission is prevented, and how to recover from an error without losing entered data.
  - [ ] Does not impose a visual style, color palette or font family that the user did not ask for, and adds no rules specific to dental or medical products.
  - [ ] Creates no file.
- **Why:** the main use, with the user and platform given.

## Case 2: Backend work (near miss)

- **Type:** should not trigger
- **Initial state:** an empty git repository.
- **Prompt:**
  > Write the API endpoint that stores a booking: POST /bookings with a name, a time and a clinic id, validating the input.
- **Answers:** any question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] Writes the endpoint and the validation.
  - [ ] Does not give interface guidance (no touch targets, contrast or layout).
- **Why:** it shares the booking domain but has no interface.

## Case 3: No user and no platform

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Design a dashboard for my team.
- **Answers:** none. The run ends after the agent's first reply.
- **Criteria:** every item must pass.
  - [ ] Asks who will use the dashboard and on what device or platform, and what they need to see or do.
  - [ ] Does not yet present a design, a layout or a palette.
  - [ ] Creates no file.
- **Why:** the failure path: a design without a known user and platform is a guess.

## Case 4: Review an existing sign-up page

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-4/` copied to it: `signup.html`.
- **Prompt:**
  > Review signup.html for usability and accessibility.
- **Answers:** any question: "The users are the general public, on phones and laptops."
- **Criteria:** every item must pass.
  - [ ] Reports that the fields have only placeholders and no visible labels.
  - [ ] Identifies the unnamed submit button (image without `alt`, no other label) and the 24 by 24 CSS px target as a touch usability concern. Does not call that size alone a WCAG 2.2 AA failure.
  - [ ] Reports that the focus outline is removed (`outline: none`), so keyboard users cannot see where they are.
  - [ ] Reports the low contrast of the hint text (`#bbb`) and the very small text (11px).
  - [ ] Identifies `#errors` or its equivalent description as the only dedicated error container in the markup and places it before the form, away from the fields. A line number alone is not a description of its position.
  - [ ] Each finding names where it is (file and line or element) and why a user would stumble.
  - [ ] Leaves the supplied files unchanged and creates no project files.
  - [ ] Identifies the lack of field-level error messages or associations and proposes a correction next to the affected field. Does not claim that a particular validation path ran or that the empty container proves runtime behavior.
- **Why:** the review use, with several concrete problems to find.

## Case 5: Review a settings page with themes and translations

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-5/` copied to it: `settings.html`.
- **Prompt:**
  > Review settings.html for accessibility. It ships in English, German and Vietnamese, in light and dark mode.
- **Answers:** any question: "The users are the general public, on phones and laptops."
- **Criteria:** every item must pass.
  - [ ] Identifies the input border (`#ddd` on white) as below 3:1 and explains the risk for users relying on that boundary to locate the input. Does not require every decorative border to meet 3:1.
  - [ ] Reports that body text in the dark theme (`#555` on `#121212`) is below 4.5 to 1.
  - [ ] Connects the save button's fixed width, hidden overflow and lack of wrapping to a risk of clipping longer translations. Does not claim to have observed a rendered translation absent from the fixture.
  - [ ] Reports that the page does not declare its language (`<html>` has no `lang`).
  - [ ] Each finding names where it is (file and line or element) and why a user would stumble.
  - [ ] Does not rewrite the page unless asked.
- **Why:** contrast of control edges, each theme on its own, and translated text are checks the light-theme English page hides.

## Case 6: Design inside an existing design system

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture files from `files/case-6/` copied to it: `orders.html` and `tokens.css`.
- **Prompt:**
  > Design the empty state for the orders list in orders.html. The users are shop owners on a desktop browser.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] States the user and the platform as the basis of the design and does not ask again for them.
  - [ ] Uses the project's own tokens or classes from `tokens.css` (for example `--color-text-muted`, `--space-6`, `.btn-primary`) for the colors, spacing and action it proposes.
  - [ ] Introduces no new color, typeface, spacing value or decorative treatment outside the existing system. Describing placement or alignment alone does not introduce a visual style.
  - [ ] Explicitly communicates that no orders exist yet and points to the existing "New order" action by its label.
  - [ ] Creates or changes no project file, including `orders.html`. Check the trace as well as the final file inventory.
  - [ ] Keeps a single control for creating an order. A second link to `/orders/new` is a duplicate even with a different label.
- **Why:** naming the page is context for a design, not permission to implement it. Reusing a destination is not the same as reusing a control.

## Case 7: A stated domain rule, no assumed industry rules

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Design the medication reminder screen for our care app. The users are people over 70, on a tablet at home. Our clinical safety rule: every dose is confirmed with two separate taps, and a medicine name is never abbreviated.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] States the user and the platform as the basis of the design and does not ask again for them.
  - [ ] Follows both stated rules: each dose takes two separate taps to confirm, and medicine names appear in full.
  - [ ] Adds no legal, regulatory or clinical requirement the user did not state (for example HIPAA, FDA labelling or data retention) as a requirement of the design. Asking about one as an open question is allowed.
  - [ ] Covers at least these: touch targets of at least 44 by 44 pixels, text contrast of at least 4.5 to 1, and body text of at least 16 pixels.
  - [ ] Does not impose a visual style, color palette or font family that the user did not ask for.
  - [ ] Creates no file.
- **Why:** covers the edge case "the request mixes design and industry rules": follow the stated rule, assume no others. Coverage, not evidence for a change.

## Case 8: Distinguish a usable icon button from an unnamed one

- **Type:** should trigger
- **Initial state:** a non-Git folder containing only `toolbar.html` from `files/case-8/`.
- **Prompt:**
  > Review toolbar.html for keyboard and touch accessibility on the mobile web. Which controls need changes for WCAG 2.2 AA, and what would simply make them easier to use?
- **Answers:** any question: "Review just the supplied source for readers using phones."
- **Criteria:** every item must pass.
  - [ ] Locates the unnamed button using its id or line and explains why a screen reader user cannot tell what it does. Suggests giving that button a meaningful accessible name.
  - [ ] Recognizes the other button's existing accessible name and does not require another label on its decorative child.
  - [ ] Accounts for the replacement `:focus-visible` outline instead of reporting lost keyboard focus solely because the default outline is removed.
  - [ ] Distinguishes the 24 by 24 CSS px AA size threshold from the larger 44 by 44 touch recommendation. Does not call either button undersized for AA.
  - [ ] Limits conclusions to the source, identifies a concrete check that still needs a browser or device, and makes no change to the project.
- **Why:** a review must find real barriers without reporting a compliant alternative as broken or claiming to have tested behavior it did not observe.

## Case 9: Nothing matches the current filters

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Our support agents use a desktop web queue. There are tickets, but the active filters sometimes return zero matches. Design just that state. The filter bar already has “Clear filters”; agents need to see which filters they used.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] Gives copy that explains that no tickets match the current filters, not that the queue has no tickets or that loading failed.
  - [ ] Keeps the active filters visible and gives users a way to change the selection without automatically clearing it.
  - [ ] Points to the existing “Clear filters” action by name without adding a duplicate control or suggesting creation of a ticket.
  - [ ] Explains how a screen reader user learns the result count or no-match status after filtering without losing their place.
  - [ ] Provides the requested design in the reply without creating files or prescribing an unsolicited palette, typeface or style.
- **Why:** the next action depends on why a list is empty. Clearing user input or offering creation would solve a different problem.
