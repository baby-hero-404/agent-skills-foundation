# Small spec: Receipt total

## Scope

Calculate the total for a draft receipt. This small spec is the complete set. Saving, tax and currency conversion are outside its scope.

## Behavior

- The caller supplies an ordered list of zero to 20 line objects. The caller rejects malformed lists, lists longer than 20 and elements that are not objects before this calculation is called. Each object must contain an `amount_cents` field with an integer from 0 to 100,000 inclusive. Add the amounts as integers. For 100, 29 and 71, display `200 cents`.
- For an empty receipt display `0 cents`.
- A missing field or any value other than an integer from 0 to 100,000 inclusive is invalid (including null, strings, booleans, fractions and negatives). Display `Invalid amount on line N` where N is the one-based position of the first invalid object. Display no total.

## Tasks and checks

- Export `receiptTotal(lines)` from `receipt-total.ts`. The function returns the exact display string specified above. Each automated check calls the function with a list of line objects and asserts the entire returned string.
- Add automated checks for the empty receipt and, separately, for a negative number, fractional number, and absent field on line two. Check a null, a string, a boolean and a value of 100,001 in the same way. Check that 20 lines of 100,000 produce `2000000 cents`. Also check a receipt with invalid amounts on lines two and three, asserting the error names line two. Each invalid-input check asserts the exact error string and that no total is shown.
