// Shared helpers for the harness PreToolUse hooks.
import { execFileSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import path from "node:path";

const DEFAULT_CONFIG = {
  codeDirs: ["src/"],
  testFilePatterns: ["**/*.spec.ts", "**/*.test.ts", "**/*.spec.tsx", "**/*.test.tsx"],
  prismaGuard: false,
};

export async function readInput() {
  let raw = "";
  for await (const chunk of process.stdin) raw += chunk;
  return JSON.parse(raw);
}

export function projectDir(input) {
  return process.env.CLAUDE_PROJECT_DIR || input.cwd || process.cwd();
}

export function loadConfig(dir) {
  const file = path.join(dir, ".claude", "harness.config.json");
  if (!existsSync(file)) return DEFAULT_CONFIG;
  return { ...DEFAULT_CONFIG, ...JSON.parse(readFileSync(file, "utf8")) };
}

/** Path relative to the project with forward slashes, or null if outside it. */
export function relativePath(dir, filePath) {
  if (!filePath) return null;
  const rel = path.relative(dir, path.resolve(dir, filePath));
  if (rel.startsWith("..") || path.isAbsolute(rel)) return null;
  return rel.split(path.sep).join("/");
}

/** Minimal glob: `**` spans folders, `*` stays inside one folder. */
export function matchesGlob(rel, pattern) {
  const source = pattern
    .split("**/")
    .map((part) =>
      part
        .split("**")
        .map((p) => p.replace(/[.+^${}()|[\]\\?]/g, "\\$&").replace(/\*/g, "[^/]*"))
        .join(".*"),
    )
    .join("(?:.*/)?");
  return new RegExp(`^${source}$`).test(rel);
}

export function git(dir, args) {
  try {
    return execFileSync("git", args, { cwd: dir, encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] }).trim();
  } catch {
    return null;
  }
}

/** Prints a PreToolUse decision (deny | ask) and ends the hook. */
export function decide(permissionDecision, reason) {
  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision,
        permissionDecisionReason: reason,
      },
    }),
  );
  process.exit(0);
}
