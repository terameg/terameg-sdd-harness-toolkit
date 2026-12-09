# INSTALL — instructions for Claude

> A developer gave you the link to `terameg/terameg-sdd-harness-toolkit` and
> asked you to install (or update) the harness in their project. Follow these
> steps. Talk to the developer in Spanish.

## Ground rules

- **Never overwrite an existing file silently.** If the project already has a
  file the toolkit provides (`CLAUDE.md`, `AGENTS.md`, `.claude/settings.json`,
  agents, `init.sh`…), show the developer what you would change and ask.
- Keep the project's own rules (integrations, endpoint versioning, data
  rules…). They go in the `## Project rules` section of `CLAUDE.md` or in
  `docs/`, never deleted.
- `CLAUDE.md` stays short. Long rules and examples go to `docs/` and are
  referenced from `CLAUDE.md`.
- Do not commit until the developer approves the result.

## 1. Get the toolkit

```bash
gh repo clone terameg/terameg-sdd-harness-toolkit "$TMPDIR/terameg-sdd-harness-toolkit"
git -C "$TMPDIR/terameg-sdd-harness-toolkit" rev-parse --short HEAD   # toolkit version
```

Read `MARCO-DE-TRABAJO.md` (the team framework) and everything in `agents/`
and `templates/`.

## 2. Inspect the project

Find, and confirm with the developer when unsure:

- Name, one-line description and stack (`package.json`, framework, ORM).
- Build, test, lint and e2e commands (`package.json` scripts). Lint must not
  use `--fix`; if the repo has lint debt, lint only changed files.
- Code folders (`src/`, and `prisma/` if it exists).
- Test file naming and folders.
- Whether it uses Prisma.
- Existing harness files, `CLAUDE.md`, Husky, commitlint, PR template.

## 3. Copy and adapt

| From the toolkit | To the project |
|---|---|
| `agents/*.md` | `.claude/agents/` |
| `templates/CLAUDE.md`, `AGENTS.md`, `CHECKPOINTS.md`, `init.sh`, `feature_list.json` | project root (`chmod +x init.sh`) |
| `templates/docs/*` | `docs/` |
| `templates/progress/*`, `templates/specs/README.md` | `progress/`, `specs/` |
| `templates/.claude/settings.json` | `.claude/settings.json` (merge `permissions` and `hooks` if it exists) |
| `templates/.claude/harness.config.json`, `templates/.claude/hooks/*` | `.claude/` |
| `templates/.github/pull_request_template.md` | `.github/` |
| `templates/.husky/commit-msg`, `templates/commitlint.config.cjs` | project root (step 4) |

Then replace every `{{...}}` placeholder:

```bash
grep -rn '{{' CLAUDE.md AGENTS.md init.sh feature_list.json docs .claude
```

| Placeholder | Value |
|---|---|
| `{{PROJECT_NAME}}`, `{{PROJECT_DESCRIPTION}}`, `{{STACK_DESCRIPTION}}` | From step 2 |
| `{{BUILD_CMD}}`, `{{TEST_CMD}}`, `{{LINT_CMD}}`, `{{E2E_CMD}}` | Real commands; `""` to skip one |
| `{{PRISMA_CMD}}` | `pnpm exec prisma validate`, or `""` |
| `{{SRC_DIR}}` | Main code folder |
| `{{UI_LANGUAGE_RULE}}` | Language of user-facing strings, or remove it |
| `{{PROJECT_RULES}}` | The project's own rules, short; details in `docs/` |
| `{{TOOLKIT_COMMIT}}` | The toolkit version from step 1 |

In `.claude/harness.config.json`:
- `codeDirs`: the code folders (add `"prisma/"` if it exists).
- `testFilePatterns`: the project's test naming.
- `prismaGuard`: `true` if the project uses Prisma.

Fill `docs/architecture.md` and `docs/conventions.md` with what is true in
the project; ask the developer what you cannot see in the code.

## 4. Husky and commitlint

Skip what already exists. Otherwise:

```bash
pnpm add -D husky @commitlint/cli @commitlint/config-conventional
pnpm pkg set scripts.prepare=husky
pnpm run prepare
```

Copy `.husky/commit-msg` and `commitlint.config.cjs`. Do not add other Husky
hooks.

## 5. Verify

```bash
./init.sh
```

It must pass. If a check fails because of pre-existing problems in the
project (not the harness), tell the developer and let them decide.

## 6. Hand over

Show the developer a summary: files added, files changed (with diffs),
placeholders resolved, what they still need to fill in. Commit only after
their approval, as `chore: instala el harness SDD de la organización`.

## Updating an existing installation

Same procedure. Read `toolkitVersion` in `.claude/harness.config.json`,
compare that version of the toolkit with the latest
(`git -C "$TMPDIR/terameg-sdd-harness-toolkit" diff <version>..HEAD`), show
the developer what changes, apply only what they approve, and update
`toolkitVersion`.
