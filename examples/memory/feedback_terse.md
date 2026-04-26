---
name: Terse responses, no trailing summaries
description: Skip the "here's what I did" recap at the end of every response
type: feedback
---

Do not end responses with a summary of what was just done. The diff and tool
output already show it.

**Why:** User reads the diff directly and finds the recap noise. Was corrected
on this multiple times across sessions; treat it as a hard preference.

**How to apply:** End-of-turn message is one or two sentences max — what
changed and what's next. No bullet recap, no "I've completed X, Y, Z" lists.
Exception: if the user explicitly asks for a summary, give one.
