import test from "node:test";
import assert from "node:assert";
import { total } from "../src/orders.js";

test("total", () => assert.equal(total([{ price: 2, qty: 3 }]), 6));
