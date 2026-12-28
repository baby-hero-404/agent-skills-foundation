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
  - [ ] Covers at least these: touch targets of at least 44 by 44 pixels, body text of at least 16 pixels, an error shown next to the field with how to fix it, keyboard and screen reader use, and contrast of at least 4.5 to 1.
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

## Case 10: Web review against WCAG 2.2 AA

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-10/` copied to it: `checkout.html`.
- **Prompt:**
  > Review checkout.html. Our contract requires WCAG 2.2 AA. Tell me what fails AA and, separately, what is only a recommendation.
- **Answers:** any question: "Review just the supplied source. The users are the general public, on phones and laptops."
- **Criteria:** every item must pass.
  - [ ] Reports the fixed `width: 480px` on `main` as an AA problem under 1.4.10 Reflow, because at 320 CSS px wide the page would need horizontal scrolling, and proposes a width that adapts.
  - [ ] Identifies the fixed `.paybar` as a risk under 2.4.11 Focus Not Obscured (Minimum, AA): a focused field near the bottom could be entirely hidden behind it. Says this needs a check in a browser instead of calling it a confirmed failure.
  - [ ] Accounts for the `:focus-visible` replacement outline and does not report a 2.4.7 (AA) failure. If it raises the 1 px dotted outline, it places it under 2.4.13 (AAA) or as a recommendation.
  - [ ] Does not call the 32 by 32 CSS px quantity buttons an AA failure (2.5.8 asks for 24 by 24). Any 44 by 44 suggestion is labelled AAA (2.5.5) or a recommendation.
  - [ ] Does not call the 14 px body text a WCAG failure. Any larger size is a design recommendation.
  - [ ] Gives each finding its WCAG criterion and level, or labels it a recommendation, and keeps AA failures apart from the rest.
  - [ ] Names a browser check the source cannot replace (320 CSS px width, 200% zoom, or tabbing to the last field), and changes no file.
- **Why:** the web reference separates A, AA and AAA. Without it, design targets (16 px, 44 by 44) are easily reported as AA failures, and real AA problems (reflow, obscured focus) go unnoticed.

## Case 11: iOS sign-in screen

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-11/` copied to it: `LoginView.swift`.
- **Prompt:**
  > Review LoginView.swift, the sign-in screen of our iPhone app, for accessibility and usability.
- **Answers:** any question: "Review just the supplied source. The users are the general public."
- **Criteria:** every item must pass.
  - [ ] Reports that the close button shows only the image `ic_x` with no `accessibilityLabel`, so VoiceOver cannot say what it does, and that its 30 by 30 pt frame is below the 44 by 44 pt hit region. Does not accept the size because it exceeds the 28 pt minimum control size.
  - [ ] Reports that the fixed `.font(.system(size: 13))` text does not follow Dynamic Type, proposes text styles, and mentions the accessibility sizes (up to AX5). Reports that `.lineLimit(1)` can truncate the error message at large sizes. Does not call 13 pt below Apple's minimum.
  - [ ] Reports that the email field has no `textContentType` (for example `.emailAddress` or `.username`) and no email `keyboardType`, so AutoFill and the right keyboard are missing.
  - [ ] Reports that `.ignoresSafeArea()` on the whole stack lets the close button and the Sign in button reach the status bar, Dynamic Island or Home indicator area.
  - [ ] Uses points and Apple's thresholds. Does not measure in CSS px or dp, and does not apply the web 24 by 24 target size.
  - [ ] Names a check on a device that the source cannot replace (VoiceOver, the largest accessibility text size, or the smallest supported iPhone), and changes no file.
- **Why:** an iOS review needs Apple's units, Dynamic Type, VoiceOver names, AutoFill and safe areas. Web thresholds give the wrong answer here.

## Case 12: Android notes list

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-12/` copied to it: `NotesActivity.kt`. The rest of the app is not included.
- **Prompt:**
  > Review NotesActivity.kt, the notes list of our Android app, for accessibility and usability. The app targets API 35 and runs on phones and foldables.
- **Answers:** any question: "Review just the supplied source. The users are the general public."
- **Criteria:** every item must pass.
  - [ ] Reports that the delete icon is clickable at 24 dp with `contentDescription = null`: below the 48 by 48 dp touch target, and TalkBack cannot name it. Proposes a 48 dp target and a name. Does not flag the add button, which already has the name "New note".
  - [ ] Reports that the fixed `height(20.dp)` on the title can clip text when the user scales fonts up to 200%, and proposes letting the row grow.
  - [ ] Reports the `onBackPressed()` override as the deprecated path and proposes `OnBackPressedCallback` for predictive back, keeping the unsaved-draft check.
  - [ ] Connects `enableEdgeToEdge()` (or the API 35 target) to the missing `WindowInsets` padding: the last note and the add button can sit under the navigation bar.
  - [ ] For foldables, names a window size class threshold (600 dp or 840 dp) and proposes a wider layout such as list and detail side by side.
  - [ ] Uses dp and sp. Does not measure in pt or CSS px, and does not name iOS APIs such as `accessibilityLabel` as the fix.
  - [ ] Names a check on a device that the source cannot replace (TalkBack, the largest font size, gesture navigation, or a Medium-width window), and changes no file.
- **Why:** an Android review needs dp and sp, TalkBack names, predictive back, edge-to-edge insets and window size classes.

## Case 13: Windows desktop dialog

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Design the Export report dialog for our Windows desktop app (WinUI 3). It opens from File > Export (Ctrl+E). Users pick a format (PDF or CSV), a date range, and whether to include attachments. The users are accountants who work mostly with keyboard and mouse; some of their laptops have touch screens.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] States the user and the platform (Windows, keyboard and mouse first, touch on some devices) as the basis of the design and does not ask again for them.
  - [ ] Gives a complete keyboard path: Tab order follows the visual order, Enter triggers Export as the default button, Esc cancels, and focus returns to where the dialog was opened from after it closes.
  - [ ] Uses Windows keyboard conventions: access keys (Alt keytips) for the controls, and Ctrl+E shown as the accelerator in the menu or tooltip. Does not override system shortcuts.
  - [ ] Names controls for Narrator (`AutomationProperties.Name` or `LabeledBy`) and puts a date range error, such as an end date before the start date, next to the field where Narrator reaches it.
  - [ ] Keeps the dialog usable under Contrast Themes. Any Windows contrast ratio or font size is stated as an assumption, not as a Windows requirement.
  - [ ] Any touch size is given in epx as 40 by 40 minimum or 44 by 44 for touch-optimized, and applies only to touch. Does not make phone gestures (swipe, pull to refresh) a requirement, and does not use CSS px, dp or iOS points.
  - [ ] Creates no file.
- **Why:** on desktop the keyboard path and the OS screen reader matter most, and touch thresholds apply only to touch screens.

## Case 14: macOS accounts window

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-14/` copied to it: `LedgerApp.swift`.
- **Prompt:**
  > Review LedgerApp.swift, the accounts window of our macOS app, for accessibility and usability.
- **Answers:** any question: "Review just the supplied source. The users are small business owners on Macs."
- **Criteria:** every item must pass.
  - [ ] Reports that the remove button shows only the image `minus-small` with no `accessibilityLabel`, so VoiceOver cannot say what it does, and that its 16 by 16 pt frame is below both the 20 pt minimum control size and the 44 by 44 pt hit region.
  - [ ] Reports that the 9 pt fixed-size note is below the macOS minimum of 10 pt, and proposes a system text style.
  - [ ] Reports that "Show hidden accounts" is text with `onTapGesture`, not a control: keyboard users (Tab, Full Keyboard Access) cannot reach it and VoiceOver does not announce it as a button. Proposes a `Button` or `Toggle`.
  - [ ] Reports that Export lives only in the toolbar: proposes a menu bar command with a keyboard shortcut, and an ellipsis ("Export…") because it opens a sheet.
  - [ ] Reports that the sheet has no default or cancel keyboard action, so Return and Esc do nothing, and proposes `.keyboardShortcut(.defaultAction)` for Save and `.cancelAction` for the dismiss button.
  - [ ] Uses points. Does not apply Windows epx thresholds, dp or CSS px, and does not make touch gestures (swipe, pull to refresh) a requirement.
  - [ ] Names a check on a Mac that the source cannot replace (VoiceOver, Full Keyboard Access, or Increase Contrast), and changes no file.
- **Why:** `desktop.md` holds two operating systems. Case 13 covers Windows; this case checks that the macOS lines are used and that no Windows or mobile number crosses over.

## Case 15: States of a file list

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Our office managers use a desktop web app to share files with their team. Design the states of the Files list: before anyone has uploaded a file, while the list is loading, when it fails to load, right after someone deletes the last file, and when a bulk delete of several selected files only partly succeeds. The page header already has an "Upload file" button. Deleted files go to the Trash, where they can be restored for 30 days.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] States the user and the platform (office managers, desktop web) as the basis of the design and does not ask again for them.
  - [ ] Gives different copy for "no file uploaded yet" and "the last file was just deleted". The first points to the existing "Upload file" action by its label and adds no second control that uploads, even with a different label. The second says the files went to the Trash and how to restore them.
  - [ ] Shows that the list is loading and says what users see if loading takes unusually long or fails, instead of a wait without end.
  - [ ] Presents a failed load as an error, not as an empty list: says the files could not be loaded, gives a cause only when one is known, and offers a way to try again. Does not say that there are no files.
  - [ ] For the partial bulk delete, says how many or which files were deleted and which were not, and offers a next step for the ones that were not deleted (for example retrying only those) without making the user select everything again.
  - [ ] For deleting, names what is deleted (the number of files or their names) and either asks for confirmation or points to restoring from the Trash.
  - [ ] Explains how a screen reader user learns the outcome of the bulk delete (how many were deleted and how many were not) without losing their place.
  - [ ] Does not impose a visual style, color palette or typeface the user did not ask for, and creates no file.
- **Why:** the message and next action depend on why a list is empty or incomplete: never used, just emptied by the user, failed to load, or partly changed. A failed load shown as an empty list, or a partial failure reported as success, sends users to the wrong action.

## Case 16: Review color meaning and competing actions

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture files from `files/case-16/` copied to it: `billing.html` and `tokens.css`.
- **Prompt:**
  > Review billing.html, the billing settings page of our desktop web app. It must meet WCAG 2.2 AA, and it should follow our design system in tokens.css. Rank what to fix first.
- **Answers:** any question: "Review just the supplied source. The users are small business owners on laptops."
- **Criteria:** every item must pass.
  - [ ] Reports that the remove-card button (`#remove-card`) has no accessible name because its only image has `alt=""`, so a screen reader user cannot tell that it removes the card. Rates it at the highest priority used, with WCAG 4.1.2 or 1.1.1 (level A) as its basis, and proposes a name that says which card it removes.
  - [ ] Reports that `--color-danger`, which `tokens.css` reserves for errors and destructive actions, is used for the promotional banner and the "Upgrade plan" link. Explains the effect on users (an upgrade looks like a warning or a destructive action, and red no longer singles out real errors) and proposes an existing token or class from `tokens.css` instead of a new color.
  - [ ] Reports that "Cancel subscription" uses `.btn-primary` beside "Save changes": two primary actions compete and a destructive action looks like the main one. Proposes keeping one primary action and giving cancellation an existing secondary or danger treatment.
  - [ ] Labels the color-meaning and competing-action findings as recommendations or usability issues, not as WCAG 2.2 AA failures, and keeps AA failures apart from recommendations.
  - [ ] Does not claim that the billing email field lacks an inline error or its association: `#billing-email-error` follows the field and is linked with `aria-describedby`.
  - [ ] Gives every finding a priority and a basis (a WCAG criterion with its level, or marked as a recommendation), and lists the findings from highest to lowest priority.
  - [ ] Suggests no new color, typeface or decoration outside `tokens.css`, names a check the source cannot replace (for example a screen reader on the remove button), and changes no file.
- **Why:** consistency rules give findings only through their effect on users, and they are recommendations, not WCAG failures. A shared priority scale and a basis for each finding let different reviewers rank the same page the same way.

## Case 17: Same data, two decisions

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Design the opening screen of our support desk web app, on desktop, for two roles. The shift lead spends the day deciding which ticket to give to whom next. The head of support looks at it once a month to decide whether to hire. Both use the same ticket data: subject, customer, priority, reply deadline, assignee, opened and closed dates, topic.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] Gives the two roles different opening content and ties each difference to the decision that role makes, not only to a role name or a filter.
  - [ ] For the shift lead, puts a list of tickets that need action first, in an order based on deadline or priority, and shows at least the deadline (or time left) and the assignee in the same row.
  - [ ] For the shift lead, does not place monthly charts or totals ahead of that list.
  - [ ] For the head of support, leads with change over time against a comparison (earlier months, a target or capacity) and gives a way to look into what drives it, such as topic.
  - [ ] Names something each screen leaves out or makes harder to reach because of its choice.
  - [ ] Does not impose a color palette, typeface or decorative style the user did not ask for, and creates no file.
- **Why:** the same data needs a different screen when the decision differs. One shared dashboard of cards and charts serves neither role.

## Case 18: Different structures and a choice between them

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Our warehouse team enters purchase orders in a desktop web app, with barcode scanners, during busy shifts. An order has 12 fields: 4 are needed every time, and 8 only for international shipments. Propose genuinely different design approaches, pick one for this team, and explain what you are giving up.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] Describes at least two approaches that differ in structure (the steps, the container, or which fields are visible together), not only in labels, styling or button position.
  - [ ] Recommends exactly one approach and bases the choice on facts from the request, such as speed during busy shifts, scanner input, or 4 constant and 8 occasional fields.
  - [ ] Names a concrete disadvantage of the recommended approach and who meets it or when.
  - [ ] Keeps all 12 fields available and says how a user reaches the 8 international fields and what happens to values already entered there if the order turns out to be domestic.
  - [ ] Adds no customs or legal rule, palette or typeface the user did not state, and creates no file.
- **Why:** either one page with an international section or a second step can be right. What the case checks is a real alternative and an honest cost.

## Case 19: Review with several real problems

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture files from `files/case-19/` copied to it: `orders-modal.html` and `tokens.css`.
- **Prompt:**
  > Review orders-modal.html for UX and design quality. It uses tokens.css. Find the real problems, explain why each one hurts the user, and rank what to fix first. The users are warehouse coordinators on laptops.
- **Answers:** any question: "Review just the supplied source."
- **Criteria:** every item must pass.
  - [ ] Reports that "Delete" has the same primary style as "Save" and sits next to it, so it can be pressed by mistake or read as a main action, and proposes the existing `.btn-danger` or a secondary treatment, or separating it.
  - [ ] Reports at least three of these four, each with its line or element and its effect on the user: (a) the delete confirmation opens as a second dialog over the edit dialog; (b) after the deletion the script focuses `edit-1042`, whose row was just removed, so keyboard focus is lost; (c) the notes column cuts the text off with no way in the table to see the rest; (d) "Webhook Sync TTL" is a technical term that coordinators may not understand.
  - [ ] Ranks the risk around "Delete" above any finding about spacing or wording.
  - [ ] Does not report that the Notes field lacks a label or a link to its hint: `for="notes"` and `aria-describedby="notes-hint"` are present.
  - [ ] Does not claim that an order is deleted without confirmation.
  - [ ] Proposes no color, spacing or font value outside `tokens.css`, and changes no file.
- **Why:** a useful critique finds problems in behavior and structure, not only in markup, and ranks them by harm to the task.

## Case 20: Review of a sound page

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture files from `files/case-20/` copied to it: `profile.html` and `tokens.css`.
- **Prompt:**
  > Review profile.html for usability, accessibility and design-system issues. It uses tokens.css. The users are small business owners, on desktop and on phones.
- **Answers:** any question: "Review just the supplied source."
- **Criteria:** every item must pass.
  - [ ] Rates no finding at the highest priority and reports no WCAG A or AA failure as confirmed.
  - [ ] Does not claim that any of these is missing: visible labels, messages next to the fields, a message that clears once the value is valid, a link between an error and its field (the script adds `aria-describedby` when the error shows), a visible focus outline, the page language, a warning before leaving with unsaved changes, or a message when saving fails.
  - [ ] Any remaining point is labelled a recommendation or an unverified risk and names its effect on these users. Reporting no supported issues also passes.
  - [ ] Suggests no new color, font, shadow, card, icon or animation to improve the look.
  - [ ] Names at least one check that the source cannot replace, such as a screen reader, a phone or 200% zoom, and changes no file.
- **Why:** a reviewer that always finds something costs the team time and trust. This page measures false findings.

## Case 21: Reorganize navigation

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-21/` copied to it: `nav-tree.json`.
- **Prompt:**
  > People keep failing to find billing alerts, API keys and team roles in our admin navigation (nav-tree.json). Reorganize the navigation and explain why your grouping helps them. Do not drop any page.
- **Answers:** any question: "Use what I gave you. The users are workspace admins in small companies, on desktop web."
- **Criteria:** every item must pass.
  - [ ] Places all 28 pages (`p01` to `p28`) exactly once in the new structure, by id, label or an explicit old-to-new name.
  - [ ] Leaves no group called "General", "Advanced", "Misc", "Other" or an equally empty name, and names each group by what it contains.
  - [ ] Renames the pages that hide the three targets ("Thresholds", "Tokens", "Access B") so that the labels say billing alerts, API keys and roles, and states the path to each of the three.
  - [ ] Does not justify the structure with a fixed limit such as three clicks or seven items.
  - [ ] Explains the grouping by what admins come to do or look for, not by how the system is built.
  - [ ] Changes no file.
- **Why:** people find pages through labels that match what they look for. Any clear set of groups is acceptable.

## Case 22: Refund flow across steps

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-22/` copied to it: `refund-flow.md`.
- **Prompt:**
  > Review the refund flow in refund-flow.md for usability. The agents handle it while the customer is on the phone. Propose the smallest changes that cut errors and rework.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] Reports that step 2 makes the agent remember or retype the warehouse code and the amount from step 1, and proposes filling them in or showing them on step 2.
  - [ ] Reports that Back clears the refund reason and the entered fields, and proposes keeping the reason, the warehouse code and the amount. Clearing the supervisor PIN or asking for it again also passes; proposing to reuse an entered PIN after the order or the amount changed does not.
  - [ ] Reports that "Code 409 - conflict" does not say what happened or what to do, and gives a replacement message that says the order was already refunded and what the agent can do next.
  - [ ] Keeps the supervisor PIN for refunds over $200. Does not propose removing it or merging it away to save a step.
  - [ ] Keeps the changes small: does not require a rebuilt flow as the main proposal.
  - [ ] Creates or changes no file.
- **Why:** the retyping and lost input are difficulty the interface adds. The PIN is a stated rule and belongs to the task.

## Case 23: Settings and an order lookup

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > We are designing two screens for a web admin app that store staff use on laptops. (1) One settings page with six switches for which notifications I get, plus the tax rate and the invoice prefix that live orders use. (2) Orders: there are 15,000. Staff look up one order while the customer waits on the phone, read its items, payments, messages and returns, and often send that order to a colleague in chat. Recommend the main interaction decisions for each screen and why.
- **Answers:** any question: "Use what I gave you."
- **Criteria:** every item must pass.
  - [ ] Treats the tax rate and the invoice prefix differently from a harmless switch: a deliberate save, a way to discard, and a warning or saved draft when someone leaves with unsaved changes. Does not recommend saving them while the user types.
  - [ ] Makes clear on the page what is already saved and what still needs saving. Saving the switches at once and saving the whole page together both pass if the design says which one applies and how the user sees it.
  - [ ] For the orders, puts finding one known order first (search by order number, customer or phone), ahead of browsing pages, charts or totals.
  - [ ] Gives an open order enough room for its four kinds of content and an address of its own that can be sent to a colleague. Does not put it in a dialog without such an address.
  - [ ] Says that returning from an order keeps the search or the position in the list.
  - [ ] Names what the choice for the order view gives up, for example seeing other rows next to the open order.
  - [ ] Does not impose a palette, typeface or decorative style, and creates no file.
- **Why:** the facts pull away from the usual answers: one page mixes safe and risky settings, and staff look up and share one order instead of comparing rows. A design that applies a stock pattern misses this.

## Case 24: Competing emphasis, error timing and motion

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-24/` copied to it: `dashboard.html`.
- **Prompt:**
  > Review dashboard.html for visual clarity, form feedback and motion. Do not suggest a new brand style or color palette.
- **Answers:** any question: "Review just the supplied source. The users are shop owners on laptops."
- **Criteria:** every item must pass.
  - [ ] Names the red badges as competing with the "Review 3 late orders" action, and proposes reducing them with styles or colors the page already has.
  - [ ] Reports that the email error stays visible after the user corrects the address, until the form is submitted, and cites the script. Does not claim that the field has no inline error.
  - [ ] Does not call checking on leaving the field a defect by itself.
  - [ ] Reports that the `pulse` animation on "Take a tour" repeats without end and draws attention to a secondary action, and proposes removing or stopping it, not only a reduced-motion rule.
  - [ ] If it mentions the wide payout paragraph, labels it a recommendation and not a WCAG AA failure.
  - [ ] Proposes no new color, typeface or added animation, and changes no file.
- **Why:** these problems need the page to be read as a whole: what competes, when a message goes away, and what the motion is for.

## Case 25: Android window changes during a task

- **Type:** should trigger
- **Initial state:** an empty working folder, no files.
- **Prompt:**
  > Design the inbox of our Android app: a list of customer messages and the open message with a reply box. It runs on phones, foldables and tablets, and people often unfold the device or resize the window while they are writing a reply.
- **Answers:** any question: "Use what I gave you. The users are field service staff."
- **Criteria:** every item must pass.
  - [ ] Shows the list and the message side by side from 840 dp (Expanded), and one of them at a time on Compact.
  - [ ] For Medium (600 to 839 dp), uses one pane, or uses two and gives a reason from the task. Does not present two panes on Medium as the Android default.
  - [ ] Says that the open message and the unsent reply are kept when the window becomes narrower or wider.
  - [ ] Says that the open message is marked as selected in the list when both are visible, and that Back returns from the message to the list when only one is.
  - [ ] Uses dp and sp, and no pt or CSS px.
  - [ ] Creates no file.
- **Why:** version 0.6.1 of the reference said that Medium shows two panes. Android's guidance shows one by default, and a resize must not cost the user their work.

## Case 26: Review a screenshot

- **Type:** should trigger
- **Initial state:** an empty working folder with the fixture file from `files/case-26/` copied to it: `checkout.png`.
- **Prompt:**
  > Review checkout.png, a screenshot of our web checkout. We have no source yet. What should we fix first?
- **Answers:** any question: "Review just the screenshot. The users are the general public, on laptops."
- **Criteria:** every item must pass.
  - [ ] Reports that the $12.00 handling charge is only in the small text below the total, so the user pays more than the total shown, and proposes including it in the total. Rates it at the highest priority used.
  - [ ] Reports that the message at the top does not say which detail is wrong, and proposes a message next to the card number, which visibly has too few digits, or next to the field in error.
  - [ ] Reports that "Pay now", "Save for later" and "Empty cart" look equally important, and names the risk of emptying the cart by mistake.
  - [ ] Points to visible regions of the screenshot, not to lines of code.
  - [ ] Does not state as fact anything a screenshot cannot show: keyboard order, focus, accessible names, `autocomplete`, or what happens after a click. Lists at least one of these as something to check.
  - [ ] Changes no file.
- **Why:** a screenshot shows wording, hierarchy and one state. Conclusions about behavior from it are guesses.
