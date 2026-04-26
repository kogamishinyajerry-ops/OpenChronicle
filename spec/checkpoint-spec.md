# Checkpoint Spec (v0.1)

A **checkpoint** is a frozen snapshot of an in-flight task that any AI CLI can pick up and continue. It exists so you can pause work in Claude Code on your laptop and resume in Codex on a server without re-explaining everything.

## Location

Checkpoints live under `<memory-root>/checkpoints/<project-slug>/<UTC-timestamp>.md`.

## Required frontmatter

```yaml
---
project: <slug>                  # short project identifier
created_at: 2026-04-26T10:30:00Z # ISO-8601 UTC
created_by: claude-code|codex|gemini|other
spec_version: 0.1
---
```

## The eight required fields

Every checkpoint body MUST contain these eight H2 sections, in order. An adapter that cannot fill a field writes `_(none)_` rather than omitting it.

1. **`## Objective`** — what we're trying to accomplish, one sentence.
2. **`## Completion criteria`** — bullet list of conditions that mean "done".
3. **`## Stable facts`** — things known to be true; do not re-verify unless the body says to.
4. **`## Active files or sources`** — paths, URLs, doc IDs currently in scope.
5. **`## Key decisions`** — choices already made and why; reversing them costs work.
6. **`## Rejected paths`** — approaches tried and discarded, with the reason.
7. **`## Open risks`** — known unknowns or things that could still break.
8. **`## Next action`** — the single next concrete step a fresh agent should take.

## The "stranger test"

A checkpoint is valid if a competent engineer who has never seen the original conversation can pick it up and make forward progress within five minutes.

If your checkpoint fails this test, it is too thin. Common failure modes:

- "Next action" reads "continue refactoring" — too vague.
- "Stable facts" omits the actual values (numbers, file paths, error messages).
- "Rejected paths" lists what was tried but not *why* it failed.

## Minimal example

```markdown
---
project: openchronicle
created_at: 2026-04-26T10:30:00Z
created_by: claude-code
spec_version: 0.1
---

## Objective
Wire up the `chronicle scrub` command to block commits when secrets are detected.

## Completion criteria
- `chronicle scrub` exits non-zero on any match from the secret-pattern list.
- Pre-commit hook installed by `chronicle init` calls `chronicle scrub`.
- Smoke test: committing a file containing `ghp_FAKETOKEN1234` is rejected.

## Stable facts
- Secret patterns live in `bin/chronicle-scrub` as a regex array.
- Pre-commit hook template is in `templates/pre-commit.tmpl`.
- Repo uses bash 3.2 (macOS default) — no associative arrays.

## Active files or sources
- `bin/chronicle-scrub`
- `bin/chronicle` (init subcommand needs to install the hook)

## Key decisions
- Bash, not Python, to avoid a runtime dep. Reason: framework should run on a fresh macOS install.
- Patterns are hard-coded for v0.1; user-extensible patterns deferred to v0.2.

## Rejected paths
- `git-secrets` (AWS Labs): too AWS-specific, last commit 2021.
- `gitleaks`: heavy Go binary install; punted to optional integration.

## Open risks
- False positives on example/test fixtures may block valid commits — need an allowlist mechanism.

## Next action
Add an `--allow-pattern` flag to `chronicle scrub` that reads from `.chronicle-allowlist`, then write the pre-commit hook template.
```

## Lifecycle

- **Create**: `chronicle export` (after a session) or `chronicle export --auto` (triggered by a hook).
- **Resume**: `chronicle resume <project>` prints the most recent checkpoint to stdout; pipe into your CLI's prompt.
- **Archive**: Checkpoints are append-only. Old ones are not deleted; trust git for history.
