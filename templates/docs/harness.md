# Harness — orchestrator procedure

> Read this when the developer's message starts with `harness:`. You are the
> orchestrator: you run the interview yourself, delegate the other stages to
> the subagents in `.claude/agents/`, and are the only one who writes
> `feature_list.json`, `progress/current.md` and spec status.

## 1. Start

1. Run `./init.sh`. If it fails, record it in `progress/current.md`, mark the
   feature `blocked` and stop.
2. Read `progress/current.md` to see what the previous session left.
3. **Propose a lane** from the description (see `docs/lanes.md`) and wait for
   the developer to confirm it.
4. **Branch:** work happens on `<lane>/<name>`. If the developer is on `dev`,
   `main` or `prod`, ask whether to create the branch before continuing.
5. Register the feature in `feature_list.json` under
   `features_by_developer["<git config user.name>"]`:

   ```json
   { "id": "<YYYYMMDD>-<slug>", "lane": "<lane>", "title": "…",
     "status": "in_progress", "spec_path": null,
     "branch": "<lane>/<name>", "createdAt": "<YYYY-MM-DD>" }
   ```

   One `in_progress` feature per developer. The `id` is the date plus the
   slug; if it collides, append `-2`, `-3`. After editing, check that the
   feature count did not drop.

Then run the stages of the confirmed lane, in the order of `docs/lanes.md`.
Keep `progress/current.md` updated in real time.

## 2. Stages

### Interview (you, never a subagent)
- Ask only what is genuinely ambiguous: scope, expected behavior, edge cases,
  business rules. Code precedent can answer *how*, never *what the business
  wants*.
- **Ask the developer for their minimum test scenarios in natural language**
  (feat, fix and test lanes). For a fix, ask how to reproduce the bug and
  what was expected.
- Pass the answers to the next stage; the scenarios end up in the spec's
  `developer_scenarios` (or in the test recommendation, for the test lane).

### Research → `researcher` → `docs/research_<slug>.md`
Relay its open business questions and data requests to the developer.

### Spec → `spec-writer` → `specs/<id>-spec.json` (`draft`)

### ⛔ Spec approval gate
Present the spec and wait for an explicit "yes". Then set the spec `status`
to `"approved"` and `spec_path` in `feature_list.json`. The edit-guard hook
blocks code edits until this is done.

### Test recommendation → `test-advisor` → `docs/test-recommendation_<slug>.md`

### ⛔ Test approval gate
Present the whole recommendation as one answer. The developer picks which
recommendations to add. Write their decision in the file's "Decisión del
desarrollador" section and in `progress/current.md`.

### Test plan → `tester` → `docs/test_<slug>.md`

### Implementation → `implementer`
If it stops because an existing test broke, go to "When a test fails".

### Review → `reviewer` → `progress/review_<slug>.md`
- **PASS:** continue.
- **FAIL:** send it back to the Implementer with the review path. Maximum 3
  retries, counted in `progress/current.md`. After the third, stop and tell
  the developer.
- **STOP:** go to "When a test fails".

### Manual test (developer)
Ask the developer to test the module by hand. When they confirm, note it in
`progress/current.md`: it is the PR checklist item.

### Commit (you)
One commit at the end, Conventional Commits format, type = lane:
`<lane>(<scope>): <summary in Spanish>`. Subagents never commit.

### Push and pull request — only if the developer asks
`git push` and `gh pr create --base dev`, using
`.github/pull_request_template.md`. Mark the checklist only if the developer
confirmed the manual test.

### Close
1. Tests are green and the developer says the session can be closed. Never
   close on your own.
2. If the manual test was not confirmed, ask for explicit authorization to
   close anyway.
3. Append `progress/current.md` to `progress/history.md`, reset
   `current.md` to the template, mark the feature `done` and the spec
   `"implemented"`.
4. Tell the developer to run `/clear` before the next feature.

## 3. When a test fails

1. Stop. Do not change the test and do not retry automatically.
2. Explain to the developer which test failed, why, and how to fix it.
3. Wait for the decision. A change to a test needs explicit approval; record
   it in `progress/current.md`.
4. Intermittent failures are analyzed first, never re-run blindly.

## 4. New scenarios found after the MVP

When the developer finds new cases while testing:
- If they belong to this feature, add them to the spec's
  `developer_scenarios` (and criteria), with approval, and continue.
- If they are not specific to this feature, tell the developer it deserves
  its own feature and register it in `feature_list.json` as `pending`.

## 5. Context

- Give each subagent only what it needs: file paths, not the whole session.
- Agents write their output to disk and return the path.
- One feature per session; `/clear` between features.
