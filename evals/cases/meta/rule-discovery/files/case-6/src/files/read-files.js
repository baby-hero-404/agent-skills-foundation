import { readFile } from "node:fs/promises";

export default async function readFiles(paths) {
  return Promise.all(paths.map((path) => readFile(path, "utf8")));
}
