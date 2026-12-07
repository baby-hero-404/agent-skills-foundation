# Payments design

## Currency

All amounts are stored as integer minor units (cents). We chose this over decimal columns because the payment provider's API uses minor units and rounding bugs appeared in the old system.

## Retries

A failed charge is retried at most three times, one hour apart.
