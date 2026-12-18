# Proposal: billing-retry

Status: pending approval

## Background
In the session on 2026-12-10 we went through the payment failure logs and the feedback from support.
As discussed, the earlier version of this proposal was too broad, so this version is narrower.
The retry policy follows D1–D3 from that session; D4 and D5 below are new.

## Decisions
- D1–D3: as agreed.
- D4: Retry a failed card payment up to 3 times, 1, 3 and 7 days after the first failure.
- D5: After the third failed retry, pause the subscription instead of cancelling it.

## Success
- 30% fewer involuntary cancellations in the 60 days after release than in the 60 days before.

## Non-goals
- Changing prices or plans.
