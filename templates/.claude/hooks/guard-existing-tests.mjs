// Asks the developer before editing a test file that is already committed.
// Tests created in the current feature (not in HEAD yet) are edited freely.
import { decide, git, loadConfig, matchesGlob, projectDir, readInput, relativePath } from "./lib.mjs";

const input = await readInput();
const dir = projectDir(input);
const config = loadConfig(dir);
const rel = relativePath(dir, input.tool_input?.file_path);

if (!rel || !config.testFilePatterns.some((p) => matchesGlob(rel, p))) process.exit(0);
if (git(dir, ["cat-file", "-e", `HEAD:${rel}`]) === null) process.exit(0);

decide(
  "ask",
  `${rel} is an existing test. Tests are never changed just to make them pass: the developer must approve this change (docs/test-policy.md).`,
);
