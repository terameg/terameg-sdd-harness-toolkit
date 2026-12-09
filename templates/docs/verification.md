# Verification — proving the work works

> The agent never says "it works": it proves it with executable evidence.
> `./init.sh` runs levels 1–4.

## Level 1 — Build

```bash
{{BUILD_CMD}}
```

## Level 2 — Tests

```bash
{{TEST_CMD}}
```

## Level 3 — Lint and types

```bash
{{LINT_CMD}}
```

## Level 4 — Schema (only if the project uses Prisma)

```bash
pnpm exec prisma validate
```

Migrations are created only with `prisma migrate dev --create-only`, and the
developer reviews the SQL before continuing. `migrate deploy` is never run by
an agent (hook `guard-prisma`).

## Level 5 — End-to-end (only if the project has it)

```bash
{{E2E_CMD}}
```

## Level 6 — Manual test (developer)

The developer tests the module by hand and confirms it. It is the checklist
item of the pull request template.

## Anti-patterns

- "It should work" without running the checks.
- Loosening an assertion, skipping a test or changing an expectation to get
  a green check.
- Closing a feature while any check fails.
