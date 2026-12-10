import test from "node:test";
import assert from "node:assert";
import { fetchJson } from "./http.js";

test("fetchJson is a function", () => {
  assert.equal(typeof fetchJson, "function");
});
