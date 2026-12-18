# Timeline and severity

## Timeline

- Write every time in UTC as `YYYY-MM-DD HH:MM UTC`. Convert local times from the notes. If a note gives no time zone, mark the line `(time zone unknown)` instead of guessing.
- One line per event, oldest first: `- <time> — <what happened>`.
- Always include when the problem started, when it was detected, when it was mitigated and when it was resolved. If one of them is not in the notes, write its line with `unknown`.

## Severity

| Level | Meaning |
| --- | --- |
| SEV1 | Most users cannot use a core feature, or data was lost or exposed. |
| SEV2 | A core feature is degraded for many users, or a workaround exists for only some of them. |
| SEV3 | A minor feature or a few users are affected, and a workaround exists. |

Set the highest severity the incident reached, not the severity at the time of writing. If the notes do not let you choose, write `Severity: unknown` and list the missing fact under Open questions.
