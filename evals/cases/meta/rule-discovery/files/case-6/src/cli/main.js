import count from "../count/count.js";
import readFiles from "../files/read-files.js";

const texts = await readFiles(process.argv.slice(2));
process.stdout.write(`${count(texts.join(" "))}\n`);
