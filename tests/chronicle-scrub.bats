#!/usr/bin/env bats
# Tests for bin/chronicle-scrub

setup() {
  SCRUB_BIN="$BATS_TEST_DIRNAME/../bin/chronicle-scrub"
  TMPDIR="$(mktemp -d)"
  CORPUS="$TMPDIR/corpus"
  mkdir -p "$CORPUS"
}

teardown() {
  rm -rf "$TMPDIR"
}

# ---------- clean corpus ----------

@test "empty corpus passes scrub" {
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -eq 0 ]
  [[ "$output" == *"0 secret(s)"* ]]
}

@test "innocuous content passes scrub" {
  echo "no secrets here, just prose." > "$CORPUS/note.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -eq 0 ]
}

# ---------- secret patterns ----------

@test "GitHub token is detected" {
  echo "token: ghp_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -ne 0 ]
  [[ "$output" == *"GitHub token"* ]]
}

@test "Anthropic key is detected" {
  echo "ANTHROPIC=sk-ant-AAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -ne 0 ]
  [[ "$output" == *"Anthropic key"* ]]
}

@test "Notion token is detected" {
  echo "NOTION=ntn_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -ne 0 ]
  [[ "$output" == *"Notion token"* ]]
}

@test "Google API key is detected" {
  echo "key: AIzaAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -ne 0 ]
  [[ "$output" == *"Google API key"* ]]
}

@test "AWS access key is detected" {
  echo "access: AKIAIOSFODNN7EXAMPLE" > "$CORPUS/leak.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -ne 0 ]
  [[ "$output" == *"AWS access key"* ]]
}

@test "private key block is detected" {
  echo "-----BEGIN RSA PRIVATE KEY-----" > "$CORPUS/leak.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -ne 0 ]
  [[ "$output" == *"private key"* ]]
}

# ---------- warnings (non-fatal) ----------

@test "email is warned but does not fail" {
  echo "Contact: alice@example.com" > "$CORPUS/note.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -eq 0 ]
  [[ "$output" == *"Email address"* ]]
  [[ "$output" == *"WARN"* ]]
}

# ---------- allowlist file ----------

@test ".chronicle-allowlist exempts matching lines" {
  echo "token: ghp_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak.md"
  echo 'ghp_AAAA' > "$CORPUS/.chronicle-allowlist"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -eq 0 ]
}

@test ".chronicle-allowlist supports comments and blanks" {
  echo "token: ghp_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak.md"
  cat > "$CORPUS/.chronicle-allowlist" <<EOF
# Test allowlist
ghp_AAAA

EOF
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -eq 0 ]
}

# ---------- --allow-pattern flag ----------

@test "--allow-pattern exempts matching lines without modifying allowlist" {
  echo "token: ghp_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak.md"
  run "$SCRUB_BIN" "$CORPUS" --allow-pattern 'ghp_AAAA'
  [ "$status" -eq 0 ]
  [ ! -f "$CORPUS/.chronicle-allowlist" ]
}

@test "--allow-pattern can be repeated" {
  echo "token: ghp_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak1.md"
  echo "key: AIzaAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak2.md"
  run "$SCRUB_BIN" "$CORPUS" --allow-pattern 'ghp_AAAA' --allow-pattern 'AIzaAAAA'
  [ "$status" -eq 0 ]
}

@test "--allow-pattern requires a value" {
  run "$SCRUB_BIN" "$CORPUS" --allow-pattern
  [ "$status" -ne 0 ]
}

@test "--allow-pattern accepts arg in any position" {
  echo "token: ghp_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/leak.md"
  run "$SCRUB_BIN" --allow-pattern 'ghp_AAAA' "$CORPUS"
  [ "$status" -eq 0 ]
}

# ---------- error handling ----------

@test "unknown flag exits non-zero" {
  run "$SCRUB_BIN" "$CORPUS" --no-such-flag
  [ "$status" -ne 0 ]
}

@test "non-existent dir exits non-zero" {
  run "$SCRUB_BIN" /no/such/path
  [ "$status" -ne 0 ]
}

# ---------- exclusion of internal dirs ----------

@test ".git directory is not scanned" {
  mkdir -p "$CORPUS/.git"
  echo "token: ghp_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/.git/leak.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -eq 0 ]
}

@test "checkpoints directory is not scanned" {
  mkdir -p "$CORPUS/checkpoints/demo"
  echo "token: ghp_AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" > "$CORPUS/checkpoints/demo/leak.md"
  run "$SCRUB_BIN" "$CORPUS"
  [ "$status" -eq 0 ]
}
