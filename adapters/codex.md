# Adapter: Codex (OpenAI CLI)

Codex looks for an `AGENTS.md` file at the project root (and walks up parents).
Unlike Claude Code's typed-file structure, Codex expects one consolidated
Markdown file.

## Recipe

Generate a flattened `AGENTS.md` from your OpenChronicle corpus:

```bash
{
  echo "# Project agent context"
  echo
  echo "_Generated from OpenChronicle corpus at $CHRONICLE_HOME — do not edit by hand._"
  echo

  for type in user feedback project reference; do
    files=$(ls "$CHRONICLE_HOME"/${type}_*.md 2>/dev/null || true)
    [[ -z "$files" ]] && continue
    echo "## $(echo $type | tr '[:lower:]' '[:upper:]')"
    echo
    for f in $files; do
      # strip frontmatter, prepend H3 of the name field
      name=$(awk '/^name:/{sub(/^name: */,""); print; exit}' "$f")
      echo "### $name"
      echo
      awk 'BEGIN{p=0} /^---$/{c++; if(c==2){p=1; next}} p' "$f"
      echo
    done
  done
} > AGENTS.md
```

Save the snippet as `bin/chronicle-export-agents-md` for repeat use.

## Bidirectional sync

Codex does not write back to `AGENTS.md` automatically — you'll edit it (or
your OpenChronicle entries) by hand. The `chronicle export <project>` checkpoint
command captures session state in a Codex-readable Markdown file that you can
paste into your next prompt.

## Compatibility notes

- Codex truncates `AGENTS.md` aggressively in long sessions; keep the
  generated file under ~10 KB if possible.
- The four-type structure is preserved as `## USER` / `## FEEDBACK` / etc. so
  the model can still distinguish kinds of memory.
- Frontmatter is stripped — Codex does not parse YAML.

## Future work

A v0.2 `chronicle link codex` subcommand will install a git pre-commit hook
that regenerates `AGENTS.md` from the corpus whenever entries change.
