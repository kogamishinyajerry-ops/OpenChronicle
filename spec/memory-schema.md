# Memory Schema (v0.1)

OpenChronicle memory is a directory of small Markdown files plus a one-file index.

```
my-memory/
├── MEMORY.md           # one-line index, always loaded into AI context
├── user_*.md           # user-type entries
├── feedback_*.md       # feedback-type entries
├── project_*.md        # project-type entries
└── reference_*.md      # reference-type entries
```

## File format

Every entry file has YAML frontmatter and a Markdown body:

```markdown
---
name: <short title>
description: <one-line description — used by adapters to decide relevance>
type: user | feedback | project | reference
---

<body — Markdown, no length cap, but be concise>
```

### Body conventions by type

- **user**: Free-form. Capture role, expertise, preferences, working style.
- **feedback** and **project**: Lead with the rule/fact, then two structured lines:
  - `**Why:**` — the reason or motivation
  - `**How to apply:**` — when/where this kicks in
- **reference**: Free-form. Name the external system + its purpose.

The `Why` / `How to apply` structure exists so future agents can make judgment calls in edge cases instead of blindly pattern-matching.

## The index — `MEMORY.md`

`MEMORY.md` is **always loaded** into every AI context. Keep it tight:

- No frontmatter
- Each line is `- [Title](filename.md) — one-line hook`
- Aim for under 200 lines (most adapters truncate beyond that)
- Organize semantically (by topic), not chronologically

Example:

```markdown
# AI Memory Index

## Identity
- [Role and expertise](user_role.md) — senior backend eng, ten years Go
- [Working hours](user_schedule.md) — async-first, prefers PRs over meetings

## Working style
- [Terse responses](feedback_terse.md) — no trailing summaries, diff speaks for itself
- [Test policy](feedback_no_mocks.md) — integration tests must hit a real DB

## Active projects
- [Auth rewrite](project_auth_rewrite.md) — driven by legal compliance, not tech debt

## External systems
- [Linear INGEST](reference_linear_ingest.md) — pipeline bug tracker
```

## Naming convention

- Lowercase, snake_case
- Prefix with type: `user_`, `feedback_`, `project_`, `reference_`
- Be specific: `feedback_no_mocks.md` not `feedback1.md`

## Versioning

OpenChronicle follows semver for the spec. Breaking schema changes bump the major version. Adapters must declare the spec version they support.

Current version: **v0.1**
