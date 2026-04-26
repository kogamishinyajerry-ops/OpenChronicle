---
name: No database mocks in integration tests
description: Integration tests must hit a real Postgres instance, not a mock
type: feedback
---

Integration tests in this repo must use the real Postgres test container, not a
mocked DB interface.

**Why:** Last quarter a mocked-DB test suite passed cleanly while a production
migration silently broke because the mock did not enforce the same column
constraints. Mock/prod divergence cost ~6 hours of incident response. Trust in
mocked DBs is now zero.

**How to apply:** When writing or modifying integration tests, use the
`testcontainers` Postgres helper in `internal/testutil/db.go`. Unit tests of
pure functions can still mock the repo interface — the rule is only for tests
labeled `_integration_test.go`.
