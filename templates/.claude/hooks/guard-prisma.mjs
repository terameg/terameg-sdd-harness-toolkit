// Blocks `prisma migrate deploy` and `prisma migrate dev` without
// --create-only. Active only when prismaGuard is true in harness.config.json.
import { decide, loadConfig, projectDir, readInput } from "./lib.mjs";

const input = await readInput();
if (!loadConfig(projectDir(input)).prismaGuard) process.exit(0);

const command = input.tool_input?.command ?? "";

if (/prisma\s+migrate\s+deploy\b/.test(command)) {
  decide("deny", "Agents never run `prisma migrate deploy`. The developer runs it.");
}
if (/prisma\s+migrate\s+dev\b/.test(command) && !/--create-only\b/.test(command)) {
  decide(
    "deny",
    "Use `prisma migrate dev --create-only` and stop so the developer reviews the SQL before applying it.",
  );
}
