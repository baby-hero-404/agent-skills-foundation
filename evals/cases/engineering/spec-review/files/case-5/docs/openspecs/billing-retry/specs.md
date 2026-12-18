# Expected behavior: billing-retry

Status: pending approval

## Scenario: a retry succeeds
**When:** a renewal payment fails and the retry 1 day later succeeds.
**Then:** the subscription stays active, no further retry is scheduled, and the customer gets the usual receipt.

## Failure scenario: all retries fail
**When:** the payment fails, and the retries 1, 3 and 7 days later all fail.
**Then:** the subscription is paused, not cancelled, and the customer gets an email with a link to update the card.

## Failure scenario: the card is updated during the retry period
**When:** the customer updates the card before the next scheduled retry.
**Then:** the payment is retried within 10 minutes with the new card, and the remaining scheduled retries are cancelled.

## Failure scenario: the payment provider is unavailable
**When:** the provider returns an outage error at the time of a retry.
**Then:** that attempt does not count as one of the 3 retries and is rescheduled for the next day.
