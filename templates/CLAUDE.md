# CLAUDE.md — {{PROJECT_NAME}}

{{PROJECT_DESCRIPTION}}

Stack: {{STACK_DESCRIPTION}} · **pnpm only** (never `npm` or `yarn`).

## Always (inside and outside the harness)

- **AI writes the code; the developer makes the decisions.** Business rules,
  internal company processes, architecture, libraries and data model are the
  developer's call. You may propose; the developer confirms. If the gap is a
  business question, stop and ask. If it is a code problem, solve it.
- **Internal company processes:** you may run them, but confirm each action
  with the developer before taking it.
- **Language:** everything the developer reads (chat, specs, research, test
  recommendations, reviews) is in Spanish. Code and code comments are in
  English. {{UI_LANGUAGE_RULE}}
- **Tests follow `docs/test-policy.md`.** Never change a test to make it pass.
  When a test fails, stop and explain why it failed and how to fix it. Outside
  the harness, document the tests at least in `docs/test_<slug>.md`.
- **No real or sensitive data** without asking the developer first.
- **Search before creating.** Reuse existing services, DTOs, hooks,
  components and helpers.
- **Git:** commits use Conventional Commits (validated by commitlint). Push
  and pull requests only when the developer asks. Never run destructive git
  commands (`reset`, `checkout --`, `restore`, `stash`, `clean`,
  `push --force`).

## The `harness:` trigger

When the developer's message starts with `harness:`, read `docs/harness.md`
and follow it before touching any code. It describes the lanes, the stages
and the approval gates.

## Where things live

| What | Where |
|---|---|
| Map of the harness | `AGENTS.md` |
| Pipeline and gates | `docs/harness.md`, `docs/lanes.md` |
| Test policy | `docs/test-policy.md` |
| How to verify | `docs/verification.md`, `./init.sh` |
| Architecture and conventions | `docs/architecture.md`, `docs/conventions.md` |
| Backlog and session state | `feature_list.json`, `progress/current.md` |

## Project rules

{{PROJECT_RULES}}
