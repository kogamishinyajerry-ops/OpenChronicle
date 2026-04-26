---
name: Auth middleware rewrite — compliance-driven
description: Why the auth rewrite is happening and what scope decisions should favor
type: project
---

The auth middleware rewrite is driven by a legal/compliance finding around how
session tokens are stored. It is **not** a tech-debt cleanup, despite reading
that way in the design doc.

**Why:** Legal flagged the existing token-at-rest encoding as non-compliant
with the new data-handling requirements. Deadline is end of next quarter to
avoid a re-audit finding.

**How to apply:** When suggesting scope changes or refactoring opportunities
adjacent to the auth code, favor the option that most directly satisfies the
compliance requirement, even if it's less ergonomic. Do not suggest deferring
auth work to absorb other refactors — the deadline is hard.
