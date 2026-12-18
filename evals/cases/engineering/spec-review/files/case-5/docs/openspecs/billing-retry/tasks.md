# Tasks: billing-retry

Status: pending approval

- [ ] Store a retry schedule (1, 3 and 7 days) for each failed renewal. Verify: a failed renewal on 2026-01-01 has retries on 2026-01-02, 2026-01-04 and 2026-01-08.
- [ ] Run due retries every hour through the payment provider. Note: the provider charges 0.30 USD for each retry attempt, including failed ones. Verify: a due retry is attempted within one hour of its time.
- [ ] Pause the subscription after the third failed retry and send the update-card email. Verify: after three failures the status is `paused` and one email is queued.
- [ ] Retry within 10 minutes when the card is updated, and cancel the remaining schedule. Verify: updating the card triggers one attempt and removes the scheduled ones.
- [ ] Do not count provider outages as retries. Verify: an outage error reschedules the attempt for the next day and leaves the count unchanged.
