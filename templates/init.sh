#!/usr/bin/env bash
# init.sh — harness environment verification.
#
# Run at the start of every session and before closing any feature.
# If it fails, the session stops. It never modifies files.

set -u
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

ok()   { printf "${GREEN}[OK]${NC}    %s\n" "$1"; }
warn() { printf "${YELLOW}[WARN]${NC}  %s\n" "$1"; }
fail() { printf "${RED}[FAIL]${NC}  %s\n" "$1"; }

# ── Project config — fill in when installing ──────────────────────────────
# Leave a command empty ("") to skip that check with [WARN] instead of [FAIL].
# Lint must not use --fix: this script never modifies files.
BUILD_CMD="{{BUILD_CMD}}"
TEST_CMD="{{TEST_CMD}}"
LINT_CMD="{{LINT_CMD}}"
PRISMA_CMD="{{PRISMA_CMD}}"   # "pnpm exec prisma validate", or "" if no Prisma
# ──────────────────────────────────────────────────────────────────────────

LOG_DIR="${TMPDIR:-/tmp}/harness-$(basename "$PWD")"
mkdir -p "$LOG_DIR"
EXIT_CODE=0

run_check() { # name, command
  local name="$1" cmd="$2" log="$LOG_DIR/$1.log"
  if [ -z "$cmd" ]; then
    warn "$name: no command configured, skipped"
  elif eval "$cmd" > "$log" 2>&1; then
    ok "$name: $cmd"
  else
    fail "$name failed: $cmd (log: $log)"
    EXIT_CODE=1
  fi
}

echo "── 1. Harness files ────────────────────────────────────"
for f in CLAUDE.md AGENTS.md CHECKPOINTS.md feature_list.json \
         progress/current.md progress/history.md \
         docs/harness.md docs/lanes.md docs/test-policy.md \
         docs/verification.md docs/architecture.md docs/conventions.md \
         .claude/settings.json .claude/harness.config.json \
         .claude/hooks/lib.mjs .claude/hooks/guard-code-edits.mjs \
         .claude/hooks/guard-existing-tests.mjs .claude/hooks/guard-prisma.mjs; do
  if [ -f "$f" ]; then ok "$f"; else fail "Missing: $f"; EXIT_CODE=1; fi
done
if [ -f .husky/commit-msg ] && [ -f commitlint.config.cjs ]; then
  ok "Husky + commitlint"
else
  warn "Husky commit-msg hook or commitlint.config.cjs missing"
fi

echo ""
echo "── 2. feature_list.json and specs ──────────────────────"
node --input-type=commonjs - <<'JS' || EXIT_CODE=1
const fs = require("fs");
const path = require("path");
let failed = false;
const bad = (msg) => { console.log(`[FAIL]  ${msg}`); failed = true; };

const data = JSON.parse(fs.readFileSync("feature_list.json", "utf8"));
const { valid_status, valid_lanes, lanes_without_spec } = data.rules;
const byDev = data.features_by_developer;
const all = Object.values(byDev).flat();

for (const [dev, feats] of Object.entries(byDev)) {
  const active = feats.filter((f) => f.status === "in_progress");
  if (active.length > 1) bad(`${dev} has ${active.length} features in_progress (max 1)`);
}
const ids = all.map((f) => f.id);
const dupes = [...new Set(ids.filter((id, i) => ids.indexOf(id) !== i))];
if (dupes.length) bad(`Duplicate feature ids: ${dupes.join(", ")}`);
for (const f of all) {
  if (!valid_status.includes(f.status)) bad(`${f.id}: invalid status "${f.status}"`);
  if (!valid_lanes.includes(f.lane)) bad(`${f.id}: invalid lane "${f.lane}"`);
  if (f.status === "done" && !lanes_without_spec.includes(f.lane) && !f.spec_path)
    bad(`${f.id}: done without spec_path`);
}
if (!failed) console.log(`[OK]    feature_list.json (${all.length} features, ${Object.keys(byDev).length} developers)`);

const REQUIRED = ["id", "lane", "status", "createdAt", "author", "title", "description",
  "developer_scenarios", "acceptance_criteria", "dependencies"];
const SPEC_STATUS = ["draft", "approved", "implemented"];
const NEEDS_SCENARIOS = ["feat", "fix"];
const dir = "specs";
const specs = fs.existsSync(dir) ? fs.readdirSync(dir).filter((f) => f.endsWith(".json")) : [];
if (!specs.length) console.log("[WARN]  No specs yet");
for (const file of specs) {
  const p = path.join(dir, file);
  try {
    const s = JSON.parse(fs.readFileSync(p, "utf8"));
    const missing = REQUIRED.filter((k) => !(k in s));
    if (missing.length) { bad(`${p}: missing ${missing.join(", ")}`); continue; }
    if (!SPEC_STATUS.includes(s.status)) { bad(`${p}: invalid status "${s.status}"`); continue; }
    if (!Array.isArray(s.acceptance_criteria) || !s.acceptance_criteria.length) { bad(`${p}: empty acceptance_criteria`); continue; }
    if (NEEDS_SCENARIOS.includes(s.lane) && (!Array.isArray(s.developer_scenarios) || !s.developer_scenarios.length)) {
      bad(`${p}: lane ${s.lane} needs developer_scenarios`); continue;
    }
    console.log(`[OK]    ${p} (${s.status})`);
  } catch (e) { bad(`${p}: ${e.message}`); }
}
process.exit(failed ? 1 : 0);
JS

echo ""
echo "── 3. Checks ───────────────────────────────────────────"
run_check prisma "$PRISMA_CMD"
run_check build "$BUILD_CMD"
run_check test "$TEST_CMD"
run_check lint "$LINT_CMD"

echo ""
echo "── 4. Session ──────────────────────────────────────────"
if grep -q '\*\*Feature:\*\* _—_' progress/current.md 2>/dev/null; then
  ok "progress/current.md is clean (no active session)"
else
  warn "progress/current.md has an active or unclosed session"
fi

echo ""
if [ $EXIT_CODE -eq 0 ]; then
  ok "Harness ready."
else
  fail "Harness NOT ready. Fix the errors above before continuing."
fi
exit $EXIT_CODE
