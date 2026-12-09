# Architecture — what good work means here

> The Reviewer checks code against this file. Keep it to what is true in this
> project; if something is not here, it is not a requirement.

Project: **{{PROJECT_NAME}}**. {{PROJECT_DESCRIPTION}}

## Shape of the codebase

<!-- Fill in when installing: main layers or modules, how data flows, hard
     constraints (external systems, frozen folders, compatibility). -->

```
{{SRC_DIR}}
└── <real top-level structure>
```

## Principles

1. **Spec first** for the lanes that have one (`docs/lanes.md`).
2. **The developer decides**; agents propose.
3. **One feature at a time** per developer.
4. **Output to disk**; agents return file paths.
5. <project-specific principle>

## What not to do

- <project-specific anti-patterns>
- Close a feature without the checks of `docs/verification.md` passing.
