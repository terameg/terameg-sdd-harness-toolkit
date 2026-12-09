// Blocks code edits while the developer's in-progress harness feature has no
// approved spec. Outside the harness (no in-progress feature) and in lanes
// without a spec, edits are allowed.
import { existsSync, readFileSync } from "node:fs";
import path from "node:path";
import { decide, git, loadConfig, projectDir, readInput, relativePath } from "./lib.mjs";

const input = await readInput();
const dir = projectDir(input);
const config = loadConfig(dir);
const rel = relativePath(dir, input.tool_input?.file_path ?? input.tool_input?.notebook_path);

if (!rel || !config.codeDirs.some((d) => rel.startsWith(d))) process.exit(0);

const listFile = path.join(dir, "feature_list.json");
if (!existsSync(listFile)) process.exit(0);

let list;
try {
  list = JSON.parse(readFileSync(listFile, "utf8"));
} catch (e) {
  decide("deny", `feature_list.json is not valid JSON (${e.message}). Fix it before editing code.`);
}

const developer = git(dir, ["config", "user.name"]);
const feature = (list.features_by_developer?.[developer] ?? []).find((f) => f.status === "in_progress");
if (!feature) process.exit(0);
if ((list.rules?.lanes_without_spec ?? []).includes(feature.lane)) process.exit(0);

const blocked = (why) =>
  decide("deny", `Harness gate: ${why} (feature ${feature.id}). The developer must approve the spec before code is edited; see docs/harness.md.`);

if (!feature.spec_path) blocked("the feature has no approved spec yet");
const specFile = path.join(dir, feature.spec_path);
if (!existsSync(specFile)) blocked(`spec_path ${feature.spec_path} does not exist`);

let spec;
try {
  spec = JSON.parse(readFileSync(specFile, "utf8"));
} catch (e) {
  blocked(`the spec is not valid JSON (${e.message})`);
}
if (spec.status !== "approved") blocked(`the spec status is "${spec.status}", not "approved"`);
