# OpenChronicle

> Portable, continuous AI memory layer — sync your context across Claude Code, Codex, Gemini, and any machine.

OpenChronicle is a lightweight framework for **persistent, shareable, AI-agnostic memory**. Your laptop, your servers, and every AI CLI you use can read from and write to the same structured memory corpus — so the model never forgets who you are, what you decided, or where you left off.

## Why

Modern AI CLIs (Claude Code, Codex, Gemini, etc.) each ship their own memory format — usually a single `MEMORY.md` or `AGENTS.md` file glued to one machine. The result:

- Your context resets every time you change machines.
- Switching from Claude to Codex throws away half of what each model knows.
- Long-running projects accumulate decisions in chat scrollback that no future session can read.

OpenChronicle solves this with **one structured corpus, many adapters.**

## What it is (and isn't)

**Is**: A spec + CLI for organizing AI memory as small typed Markdown files with frontmatter, plus adapters that map that corpus into each AI CLI's native location.

**Is not**: A new LLM, a new agent framework, or a hosted service. Your memory stays in *your* git repo (private or public, your call).

## Quickstart

```bash
git clone https://github.com/kogamishinyajerry-ops/OpenChronicle.git ~/.chronicle
cd ~/.chronicle && ./bin/chronicle init ~/my-memory
export CHRONICLE_HOME=~/my-memory

./bin/chronicle link claude-code                       # symlinks into ~/.claude/projects/<proj>/memory/
./bin/chronicle scrub --allow-pattern 'noreply@'       # secret/PII gate with ad-hoc exemption
./bin/chronicle export-agents-md --target codex --out AGENTS.md   # flatten corpus for Codex
./bin/chronicle export demo                            # write a checkpoint stub
./bin/chronicle resume demo                            # print latest checkpoint to stdout
```

See [`adapters/`](adapters/) for per-CLI integration recipes and [`spec/`](spec/) for the format.

## The four memory types

Every entry is a Markdown file with YAML frontmatter declaring one of:

| Type        | Purpose                                                         |
|-------------|-----------------------------------------------------------------|
| `user`      | Who the user is — role, expertise, preferences                  |
| `feedback`  | How to work — corrections and confirmed approaches              |
| `project`   | What's happening — initiatives, decisions, deadlines            |
| `reference` | Where to look — pointers to external systems (Linear, Grafana…) |

Full schema in [`spec/memory-schema.md`](spec/memory-schema.md).

## Checkpoint protocol

For long sessions, OpenChronicle defines a minimal **checkpoint** schema (8 fields) so you can pause work in one CLI and resume in another. See [`spec/checkpoint-spec.md`](spec/checkpoint-spec.md).

## Security

- `chronicle scrub` runs before every commit and flags API tokens, private keys, and common PII patterns.
- A GitHub Action enforces the same scan on PRs — see [`.github/workflows/scrub-check.yml`](.github/workflows/scrub-check.yml).
- Your *real* memory corpus should usually live in a **private** repo or local-only directory; this public repo is the framework, not your data.

## License

MIT — see [`LICENSE`](LICENSE).

## Status

**v0.2** — full CLI surface (`init` / `link` / `scrub` / `export` / `export-agents-md` / `resume` / `list`), 37-test bats suite, scrub + tests on every PR via GitHub Actions, three adapters with working SessionEnd hook recipes. Contributions welcome via issues and PRs.
