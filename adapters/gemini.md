# Adapter: Gemini CLI

Google's Gemini CLI uses a `GEMINI.md` file at the project root, similar to
Codex's `AGENTS.md` model. Per-user memory lives at `~/.gemini/GEMINI.md` and
is concatenated with the project file.

## Recipe

### Per-project

Same flattening recipe as the Codex adapter, with a different output file:

```bash
chronicle export-agents-md > GEMINI.md  # planned for v0.2
```

For now, copy the snippet from [`codex.md`](codex.md) and change the output
path.

### Per-user (global)

Symlink your OpenChronicle index into Gemini's global memory location:

```bash
mkdir -p ~/.gemini
[[ -e ~/.gemini/GEMINI.md ]] && mv ~/.gemini/GEMINI.md ~/.gemini/GEMINI.md.bak
ln -s "$CHRONICLE_HOME/MEMORY.md" ~/.gemini/GEMINI.md
```

Now Gemini sees your memory index in every project. The drawback: only
`MEMORY.md` is visible by default — Gemini won't follow the `[link](file.md)`
references unless you instruct it to in the system prompt.

## Compatibility notes

- Gemini CLI does not natively understand the four-type taxonomy. Treat the
  taxonomy as an organizational aid and let the model infer relevance from
  the description fields.
- Tested against `gemini-2.5-flash` and `gemini-2.5-pro` via the official
  `gemini` CLI. Behavior with third-party wrappers (e.g. CCR) may differ.

## Known limitation

Gemini's context window for the global `GEMINI.md` is conservative (~8K tokens
in current builds). Large corpora should rely on the per-project flattened
file rather than the global symlink.
