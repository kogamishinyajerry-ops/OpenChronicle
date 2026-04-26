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

Wire either direction into a `SessionEnd` hook in `~/.claude/settings.json`
to make it automatic.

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
