# specs/

Specs live here as `<id>-spec.json`, where `id` is `<YYYYMMDD>-<slug>`. The
date plus slug needs no shared counter, so two developers on different
branches do not collide; on the rare same-day, same-slug case append `-2`.

Fields: `id`, `lane`, `status`, `createdAt`, `author`, `title`,
`description`, `developer_scenarios`, `acceptance_criteria`, `dependencies`,
`out_of_scope`, `open_questions`. See `.claude/agents/spec-writer.md`.

`status`: `draft` → `approved` (only after the developer approves) →
`implemented`. `init.sh` validates every spec.

Delete this file once the first spec lands.
