# AGENTS.md — map for agents

> Entry point for any agent in this repository. It is a map, not a rulebook:
> read only what you need, when you need it. Always-on rules live in
> `CLAUDE.md`.

Project: **{{PROJECT_NAME}}**. Harness from `terameg-sdd-harness-toolkit`.

## Map

| File / folder | Content | When to read it |
|---|---|---|
| `CLAUDE.md` | Always-on rules and the `harness:` trigger | Loaded automatically |
| `docs/harness.md` | Orchestrator procedure, gates, closing | On `harness:` |
| `docs/lanes.md` | Stages per lane | On `harness:` |
| `docs/test-policy.md` | Who defines tests, what to avoid, what to do when one fails | Before writing or changing tests |
| `docs/verification.md` | How to prove the work works | Before declaring anything done |
| `docs/architecture.md` | What good work means here | Before implementing |
| `docs/conventions.md` | Style, naming, structure, tests | Before writing code |
| `CHECKPOINTS.md` | Objective end-state checks | To self-assess |
| `feature_list.json` | Backlog grouped by developer | At the start of a session |
| `progress/current.md` | Live state of the session | At the start of a session |
| `progress/history.md` | Closed sessions | When you need history |
| `specs/<id>-spec.json` | Specs | Before implementing |
| `docs/research_<slug>.md`, `docs/test-recommendation_<slug>.md`, `docs/test_<slug>.md`, `progress/review_<slug>.md` | Stage outputs per feature | By stage |
| `.claude/hooks/`, `.claude/harness.config.json` | Mechanical guards | When a hook blocks you |

## Agents

| Stage | Agent | Output |
|---|---|---|
| Interview | Orchestrator (not a subagent) | Chat answers and developer scenarios |
| Research | `researcher` | `docs/research_<slug>.md` |
| Spec | `spec-writer` | `specs/<id>-spec.json` |
| Test recommendation | `test-advisor` | `docs/test-recommendation_<slug>.md` |
| Test plan | `tester` | `docs/test_<slug>.md` |
| Implementation | `implementer` | Code and tests |
| Review | `reviewer` | `progress/review_<slug>.md` |

Which stages run depends on the lane (`docs/lanes.md`).

## Guards (hooks)

- `guard-code-edits`: blocks code edits while the active feature's spec is
  not approved.
- `guard-existing-tests`: asks the developer before editing a test that is
  already in git.
- `guard-prisma`: blocks `prisma migrate dev` without `--create-only` and
  `prisma migrate deploy` (only if enabled in `harness.config.json`).
- `git push` and `gh pr create` always ask the developer.
