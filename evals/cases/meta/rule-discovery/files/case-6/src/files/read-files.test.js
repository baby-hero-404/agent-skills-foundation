import test from "node:test";
import assert from "node:assert";
import readFiles from "./read-files.js";

test("reads no files", async () => {
  assert.deepEqual(await readFiles([]), []);
});
