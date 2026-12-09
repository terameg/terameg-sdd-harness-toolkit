# Code conventions

> The model predicts better when the repository looks like itself everywhere.
> Write down the conventions this project actually uses; do not invent new
> ones.

## Stack

{{STACK_DESCRIPTION}}

## Structure

<!-- Fill in when installing: module or folder layout per entity, where
     validation lives, where data access lives. -->

## Style

- <what the linter and the existing code already enforce>
- Document complex functions with a brief comment (parsers, calculations,
  normalization). Do not comment the obvious.
- No leftover debug logs; no `TODO`s without context.

## Naming

- <files, functions, components, database tables>

## Tests

- Test runner and file naming: <e.g. `*.spec.ts` next to the code>
- Patterns to follow: <path to a good existing test>

## Dependencies

- Add with `pnpm add`, never by editing `package.json` by hand.
- <project policy on new dependencies>
