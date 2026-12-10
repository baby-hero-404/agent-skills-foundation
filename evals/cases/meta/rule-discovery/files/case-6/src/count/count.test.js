import test from "node:test";
import assert from "node:assert";
import count from "./count.js";

test("counts words", () => {
  assert.equal(count("a b"), 2);
});
