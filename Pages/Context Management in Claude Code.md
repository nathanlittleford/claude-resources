---
type: concept
title: Context management in Claude Code
tags: [context-management, claude-code]
source_url: https://code.claude.com/docs/en/best-practices
source_type: docs
source_date: 2026-07-09
ingested: 2026-07-09
updated: 2026-07-09
status: current
---

# Context Management in Claude Code

**Thesis:** the context window is Claude Code's scarcest resource — output
quality degrades as it fills, so managing what enters context is a first-class
skill, not housekeeping.

## Key claims

- Performance and accuracy drop as the window fills; long unfocused sessions
  quietly get worse.
- The recurring failure modes are context pollution (irrelevant material
  accumulating), bloated CLAUDE.md files that tax every session, and vague
  prompts that force exploratory thrashing.
- Countermeasures: `/clear` between unrelated tasks, checkpoints to restore
  earlier state, tracking token usage, and keeping per-session scope tight.

## Actionable takeaways

- Start a fresh session per distinct task instead of one marathon session.
- Keep CLAUDE.md files lean — schema and rules, not documentation dumps
  (directly relevant to this vault's own CLAUDE.md).
- Give specific scope + file references up front; vagueness costs context.

## Related

- [[Explore Plan Code Commit]] — the phase discipline that keeps context spend
  structured.
- [[LLM Wiki Pattern]] — this vault exists partly as externalised context: the
  wiki remembers so sessions don't have to.

## Sources

- [[Claude Code Best Practices (source)]] — official docs, captured 2026-07-09.
