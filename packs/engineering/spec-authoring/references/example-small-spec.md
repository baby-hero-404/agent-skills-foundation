# Example: a complete small spec

This is what a good Small spec looks like. It is short because the task is small.

```markdown
# Spec: Warn before the session expires

Status: pending approval

## Goal
Show a banner two minutes before the user's session ends, with a button to stay signed in, so that people do not lose a half-written form without warning.

## Constraints
- Do not change how long a session lasts.
- The banner must not cover the form the user is filling in.

## Verify
- Stay idle until two minutes remain. Expect a banner with the time left and a "Stay signed in" button.
- Press the button. Expect the banner to disappear and the session to restart for its full length.
- Ignore the banner until the session ends. Expect the user to be signed out, as before, with the form text kept if the form saves drafts.
```
