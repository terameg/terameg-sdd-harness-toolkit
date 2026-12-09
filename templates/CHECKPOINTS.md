# CHECKPOINTS — objective end-state checks

> Judge the destination, not the path. Any agent or person can run these to
> decide whether the work is complete and sound.

## C1 — The harness is complete

- [ ] `CLAUDE.md`, `AGENTS.md`, `CHECKPOINTS.md`, `init.sh`, `feature_list.json` exist
- [ ] `docs/harness.md`, `docs/lanes.md`, `docs/test-policy.md`, `docs/verification.md`, `docs/architecture.md`, `docs/conventions.md` exist
- [ ] `.claude/settings.json`, `.claude/harness.config.json` and `.claude/hooks/` exist
- [ ] `./init.sh` exits 0

## C2 — The state is consistent

- [ ] At most one `in_progress` feature per developer
- [ ] Every feature has a valid `lane` and `status`
- [ ] Every `done` feature in a lane with spec has a `spec_path`
- [ ] The feature count did not drop compared with the previous commit

## C3 — The developer decided

- [ ] The spec was approved by the developer before any code was edited (lanes with spec)
- [ ] `developer_scenarios` holds the developer's own scenarios (feat, fix)
- [ ] The test recommendation has the developer's decision filled in (feat, test)
- [ ] No business question was answered by the AI on its own

## C4 — Verification is real

- [ ] `./init.sh` passes: build, tests, lint (and Prisma, if used)
- [ ] Every developer scenario and every accepted recommendation has a test
- [ ] No mock-only tests and no static-text tests were added
- [ ] Tests already in git kept their expectations, or the change was approved and recorded
- [ ] No real or sensitive data was used without consent

## C5 — The feedback loop was respected

- [ ] Every failed test stopped the work and was explained to the developer
- [ ] FAIL retries did not exceed 3, and each one is in `progress/current.md`
- [ ] `progress/review_<slug>.md` exists (lanes with review)

## C6 — The session closed cleanly

- [ ] The developer authorized the close (and the missing manual test, if any)
- [ ] One Conventional Commit at the end; push and PR only if the developer asked
- [ ] `progress/history.md` has the closed session and `progress/current.md` is back to the template
- [ ] No temporary files left untracked
