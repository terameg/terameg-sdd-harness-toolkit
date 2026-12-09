# Lanes

The lane is the Conventional Commits type of the change. The orchestrator
proposes it from the `harness:` description and the developer confirms it.

| Lane | When | Stages, in order |
|---|---|---|
| `feat` | New functionality | Interview (with developer scenarios) → Research → Spec → ⛔ spec approval → Test recommendation → ⛔ test approval → Test plan → Implementation → Review → Manual test → Commit → Close |
| `fix` | Fix a bug | Short interview (how to reproduce, what was expected) → Short spec → ⛔ spec approval → Implementation (test that reproduces the bug first) → Review → Manual test → Commit → Close |
| `refactor` / `perf` | No behavior change | Short spec → ⛔ spec approval → Implementation → Review (existing tests green **and unmodified**) → Commit → Close |
| `test` | Only add or improve tests | Interview (developer scenarios) → Test recommendation → ⛔ test approval → Implementation → Review → Commit → Close |
| `ci` / `build` | Pipelines and deploy | Spec → ⛔ spec approval → Implementation → Review → Commit → Close |
| `docs` / `style` / `chore` | Docs, formatting, maintenance | Implementation → `./init.sh` green → Commit → Close |

Notes:

- Every lane is registered in `feature_list.json`, including those without a
  spec.
- Lanes without a spec (`test`, `docs`, `style`, `chore`) are not blocked by
  the edit-guard hook.
- Push and pull request happen in any lane, only when the developer asks.
- Closing always needs the developer's word. If the manual test was not
  confirmed, ask for explicit authorization.
