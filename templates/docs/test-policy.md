# Test policy

Applies inside and outside the harness.

## Who does what

1. **The developer** describes their minimum scenarios in natural language.
2. **The AI** writes the test code from those scenarios.
3. **The Test-Advisor** investigates only the code and the spec and gives one
   general recommendation: missing scenarios and the test type for each.
4. **The developer** chooses which recommendations are added.
5. **The developer** tests the module by hand before it is uploaded.

Outside the harness, tests are documented at least in `docs/test_<slug>.md`.

## Prioritize

- Role permissions.
- Complete flows with API data.
- Data that comes from requests or the database.

## Do not write

- Tests that only exercise a mock.
- Tests that only check that static text or an element exists.

Existing low-value tests are left as they are; just do not add more.

## Data

- To improve the analysis, you may ask the developer to paste real results
  (API responses, query results).
- Never use or ask for real or sensitive data without the developer's consent.

## When a test fails

| Case | What happens |
|---|---|
| A test already in git breaks | Stop at any moment. Explain why it fails and how to fix it. The developer decides. |
| A new test fails while the Implementer is still working | Part of the work: fix the code, never the test. |
| A new test fails after the Implementer reported it was done | Stop and explain. The developer decides. |
| The test itself seems wrong | Propose the change with a justification. Apply it only with approval. |
| Intermittent (flaky) failure | Analyze the cause first. Never re-run blindly. |
| Build, lint, types or an unmet criterion | Reviewer → Implementer loop, maximum 3 retries. |

**A test is never modified just to make it pass.** Editing a test that is
already in git asks the developer for approval (hook `guard-existing-tests`).
