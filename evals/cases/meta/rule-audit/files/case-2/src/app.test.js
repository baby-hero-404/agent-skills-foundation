import test from "node:test";
import assert from "node:assert";
import start from "./app.js";

test("start is a function", () => {
  assert.equal(typeof start, "function");
});
