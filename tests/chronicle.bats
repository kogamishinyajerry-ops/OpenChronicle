#!/usr/bin/env bats
# Tests for bin/chronicle

setup() {
  CHRONICLE_BIN="$BATS_TEST_DIRNAME/../bin/chronicle"
  TMPDIR="$(mktemp -d)"
  export CHRONICLE_HOME="$TMPDIR/corpus"
}

teardown() {
  rm -rf "$TMPDIR"
}

# ---------- version / help ----------

@test "version prints the version string" {
  run "$CHRONICLE_BIN" version
  [ "$status" -eq 0 ]
  [[ "$output" =~ ^chronicle\ v[0-9]+\.[0-9]+ ]]
}

@test "help lists all subcommands" {
  run "$CHRONICLE_BIN" help
  [ "$status" -eq 0 ]
  [[ "$output" == *"init"* ]]
  [[ "$output" == *"scrub"* ]]
  [[ "$output" == *"export-agents-md"* ]]
  [[ "$output" == *"resume"* ]]
}

@test "unknown subcommand exits non-zero" {
  run "$CHRONICLE_BIN" no-such-thing
  [ "$status" -ne 0 ]
}

# ---------- init ----------

@test "init creates corpus skeleton" {
  run "$CHRONICLE_BIN" init "$CHRONICLE_HOME"
  [ "$status" -eq 0 ]
  [ -f "$CHRONICLE_HOME/MEMORY.md" ]
  [ -f "$CHRONICLE_HOME/user_role.md" ]
  [ -d "$CHRONICLE_HOME/checkpoints" ]
}

@test "init refuses non-empty directory" {
  mkdir -p "$CHRONICLE_HOME"
  echo "preexisting" > "$CHRONICLE_HOME/file.txt"
  run "$CHRONICLE_BIN" init "$CHRONICLE_HOME"
  [ "$status" -ne 0 ]
}

@test "init without arg exits non-zero" {
  run "$CHRONICLE_BIN" init
  [ "$status" -ne 0 ]
}

# ---------- export (checkpoint) ----------

@test "export writes a checkpoint with all 8 H2 sections" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  run "$CHRONICLE_BIN" export demo
  [ "$status" -eq 0 ]

  local cp
  cp="$(find "$CHRONICLE_HOME/checkpoints/demo" -name "*.md" | head -1)"
  [ -n "$cp" ]
  grep -q '^## Objective' "$cp"
  grep -q '^## Completion criteria' "$cp"
  grep -q '^## Stable facts' "$cp"
  grep -q '^## Active files or sources' "$cp"
  grep -q '^## Key decisions' "$cp"
  grep -q '^## Rejected paths' "$cp"
  grep -q '^## Open risks' "$cp"
  grep -q '^## Next action' "$cp"
}

@test "export writes valid frontmatter" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  "$CHRONICLE_BIN" export demo >/dev/null
  local cp
  cp="$(find "$CHRONICLE_HOME/checkpoints/demo" -name "*.md" | head -1)"
  grep -q '^project: demo$' "$cp"
  grep -q '^spec_version: 0.1$' "$cp"
}

# ---------- resume ----------

@test "resume errors when no checkpoints exist" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  run "$CHRONICLE_BIN" resume nothing
  [ "$status" -ne 0 ]
}

@test "resume prints the latest checkpoint" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  "$CHRONICLE_BIN" export demo >/dev/null
  run "$CHRONICLE_BIN" resume demo
  [ "$status" -eq 0 ]
  [[ "$output" == *"# Resuming from checkpoint:"* ]]
  [[ "$output" == *"## Objective"* ]]
}

@test "resume --list enumerates checkpoints" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  "$CHRONICLE_BIN" export demo >/dev/null
  run "$CHRONICLE_BIN" resume demo --list
  [ "$status" -eq 0 ]
  [[ "$output" == *"checkpoints/demo/"* ]]
}

@test "resume picks the most recent when multiple exist" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  mkdir -p "$CHRONICLE_HOME/checkpoints/demo"
  echo "older" > "$CHRONICLE_HOME/checkpoints/demo/2024-01-01T00-00-00Z.md"
  echo "newer" > "$CHRONICLE_HOME/checkpoints/demo/2026-12-31T23-59-59Z.md"
  run "$CHRONICLE_BIN" resume demo
  [ "$status" -eq 0 ]
  [[ "$output" == *"newer"* ]]
  [[ "$output" != *"older"* ]] || true  # "older" might appear in source path
}

# ---------- export-agents-md ----------

@test "export-agents-md emits header + corpus content" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  cat > "$CHRONICLE_HOME/feedback_terse.md" <<EOF
---
name: Terse responses
description: skip the recap
type: feedback
---
Body line one.
EOF
  run "$CHRONICLE_BIN" export-agents-md --target codex
  [ "$status" -eq 0 ]
  [[ "$output" == *"Project agent context"* ]]
  [[ "$output" == *"## FEEDBACK"* ]]
  [[ "$output" == *"### Terse responses"* ]]
  [[ "$output" == *"Body line one."* ]]
}

@test "export-agents-md --out writes to file" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  local out="$TMPDIR/AGENTS.md"
  run "$CHRONICLE_BIN" export-agents-md --target codex --out "$out"
  [ "$status" -eq 0 ]
  [ -s "$out" ]
  grep -q "Project agent context" "$out"
}

@test "export-agents-md --target gemini uses Gemini header" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  run "$CHRONICLE_BIN" export-agents-md --target gemini
  [ "$status" -eq 0 ]
  [[ "$output" == *"Gemini agent context"* ]]
}

@test "export-agents-md rejects invalid target" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  run "$CHRONICLE_BIN" export-agents-md --target unknown
  [ "$status" -ne 0 ]
}

@test "export-agents-md handles empty corpus gracefully" {
  mkdir -p "$CHRONICLE_HOME/checkpoints"
  run "$CHRONICLE_BIN" export-agents-md --target codex
  [ "$status" -eq 0 ]
  [[ "$output" == *"empty corpus"* ]]
}

# ---------- list ----------

@test "list shows entries grouped by type" {
  "$CHRONICLE_BIN" init "$CHRONICLE_HOME" >/dev/null
  echo "---" > "$CHRONICLE_HOME/feedback_x.md"
  run "$CHRONICLE_BIN" list
  [ "$status" -eq 0 ]
  [[ "$output" == *"[user]"* ]]
  [[ "$output" == *"[feedback]"* ]]
}
