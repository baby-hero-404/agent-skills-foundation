import test from "node:test";
import assert from "node:assert";
import { createInvoice } from "./invoice.js";

test("an invoice for a positive total is paid", () => {
  assert.equal(createInvoice({ id: "a", total: 5 }).paid, true);
});
