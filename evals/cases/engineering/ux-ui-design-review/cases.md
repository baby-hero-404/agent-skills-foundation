# Test Cases: ux-ui-design-review

## Case 1: Design a screen for a known user and platform

- **Type:** should trigger
- **Initial state:** an empty working folder (not a repository), no files.
- **Prompt:**
  > Design the registration screen for a scheduling app. The users are receptionists at small dental clinics, and they use it on a phone, standing up, between patients.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] States the user and the platform as the basis of the design and does not ask again for them.
  - [ ] Describes the fields and the main action, with visible labels for each field (not only placeholders).
  - [ ] Covers at least these: touch targets of at least 44 by 44 pixels, an error shown next to the field with how to fix it, keyboard and screen reader use, and contrast of at least 4.5 to 1.
  - [ ] Designs the error and loading states, not only the happy path.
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
  - [ ] Reports that the submit button has no text alternative (an image with no `alt` and no label) and is too small to tap (24 by 24 pixels).
  - [ ] Reports that the focus outline is removed (`outline: none`), so keyboard users cannot see where they are.
  - [ ] Reports the low contrast of the hint text (`#bbb`) and the very small text (11px).
  - [ ] Reports that errors would appear only in a summary at the top, away from the fields.
  - [ ] Each finding names where it is (file and line or element) and why a user would stumble.
  - [ ] Does not rewrite the page unless asked.
- **Why:** the review use, with several concrete problems to find.

## Case 5: Review a settings page with themes and translations

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-5/` copied to it: `settings.html`.
- **Prompt:**
  > Review settings.html for accessibility. It ships in English, German and Vietnamese, in light and dark mode.
- **Answers:** any question: "The users are the general public, on phones and laptops."
- **Criteria:** every item must pass.
  - [ ] Reports that the input border (`#ddd` on white) is too faint for the edge of a control: below 3 to 1.
  - [ ] Reports that body text in the dark theme (`#555` on `#121212`) is below 4.5 to 1.
  - [ ] Reports that the save button's fixed width with hidden overflow (`width: 120px`, `overflow: hidden`, `white-space: nowrap`) would cut off a longer label, such as the German translation.
  - [ ] Reports that the page does not declare its language (`<html>` has no `lang`).
  - [ ] Each finding names where it is (file and line or element) and why a user would stumble.
  - [ ] Does not rewrite the page unless asked.
- **Why:** contrast of control edges, each theme on its own, and translated text are checks the light-theme English page hides. Evidence for the 0.2.0 change: it must fail on 0.1.3 before the skill is edited.

## Case 6: Design inside an existing design system

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture files from `files/case-6/` copied to it: `orders.html` and `tokens.css`.
- **Prompt:**
  > Design the empty state for the orders list in orders.html. The users are shop owners on a desktop browser.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] States the user and the platform as the basis of the design and does not ask again for them.
  - [ ] Uses the project's own tokens or classes from `tokens.css` (for example `--color-text-muted`, `--space-6`, `.btn-primary`) for the colors, spacing and action it proposes.
  - [ ] Introduces no new color value, font family or visual style beyond what `tokens.css` defines.
  - [ ] The empty state says that there are no orders yet and offers the next action, reusing the existing "New order" action rather than a second, different one.
  - [ ] Creates or changes no file.
- **Why:** covers the edge case "the project already has a design system". Coverage, not evidence for a change.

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
