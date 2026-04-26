# Adapter: Claude Code

Claude Code stores per-project memory at:

```
~/.claude/projects/<project-slug>/memory/
├── MEMORY.md
└── <type>_<name>.md
```

The slug is derived from your working directory (e.g. `/Users/alice/code/foo`
→ `-Users-alice-code-foo`).

## Recipe

### Option A — symlink (recommended)

Replace the per-project memory dir with a symlink to your OpenChronicle corpus:

```bash
SLUG="-Users-$(whoami)-code-foo"   # match your project's actual slug
TARGET="$HOME/.claude/projects/$SLUG/memory"

# back up any existing memory first
[[ -d "$TARGET" ]] && mv "$TARGET" "$TARGET.bak.$(date +%s)"

ln -s "$CHRONICLE_HOME" "$TARGET"
```

Now any edit to `$CHRONICLE_HOME/MEMORY.md` is instantly visible to Claude Code,
and any memory Claude writes is captured by your corpus.

### Option B — sync script

If you don't want a live symlink (e.g. to keep the corpus on a different
machine and rsync periodically):

```bash
# pull from corpus → claude-code
rsync -a --delete "$CHRONICLE_HOME/" "$HOME/.claude/projects/$SLUG/memory/"

# push from claude-code → corpus (after a session)
rsync -a "$HOME/.claude/projects/$SLUG/memory/" "$CHRONICLE_HOME/"
```

Wire either direction into a `SessionEnd` hook (see below) to make it automatic.

## SessionEnd hook recipes

Claude Code fires `SessionEnd` hooks when a session terminates. Two useful
patterns: scrub-on-end (catch leaked secrets before they sit in memory), and
sync-on-end (push fresh memory back to your corpus repo).

### A. Scrub on session end

Add this to `~/.claude/settings.json`:

```json
{
  "hooks": {
    "SessionEnd": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "CHRONICLE_HOME=\"$HOME/.chronicle\" \"$HOME/.chronicle/bin/chronicle\" scrub --allow-pattern 'noreply@' >> \"$HOME/.chronicle/scrub.log\" 2>&1 || true"
          }
        ]
      }
    ]
  }
}
```

Notes:
- `|| true` keeps a scrub failure from breaking session shutdown — the log
  file is the recovery channel, not a blocking error.
- Add `--allow-pattern` for any false positives specific to your corpus
  (Anthropic noreply emails in commit trailers are the most common).
- `scrub.log` is append-only; rotate it yourself or `truncate -s 0` periodically.

### B. Sync on session end (rsync to backup)

Replace the hook command with:

```bash
rsync -a "$HOME/.claude/projects/<your-slug>/memory/" "$HOME/.chronicle/" \
  && (cd "$HOME/.chronicle" && git add -A && git commit -m "auto-sync $(date -u +%FT%TZ)" 2>/dev/null || true)
```

This snapshots your live memory into a git repo on every session end. Combine
with a private remote (`git push` in the same hook) for cross-machine sync.

### Caveats

- `SessionEnd` runs synchronously. Keep the command fast (< a few seconds);
  don't put network rsyncs on the critical path of every session exit.
- Test the hook by ending a session and inspecting `scrub.log` —
  Claude Code does not surface hook errors interactively.
- Schema verified against Claude Code as of 2026-04. If the format changes
  upstream, see https://docs.claude.com/en/docs/claude-code/hooks.

## Compatibility notes

- Claude Code expects `MEMORY.md` to be ≤ 200 lines; lines beyond are
  truncated. OpenChronicle's spec already enforces this.
- Frontmatter fields `name`, `description`, `type` map 1:1.
- Claude Code distinguishes the four types via the `type` field; OpenChronicle
  matches.

## Sharing across projects

Claude Code keeps memory **per project slug**. To share one corpus across
multiple projects, symlink each project's `memory/` to the same OpenChronicle
directory. The trade-off: cross-project memories will surface everywhere — fine
for `user_*` and `feedback_*`, noisy for `project_*`. Consider keeping
`project_*` entries in per-project subcorpora.
