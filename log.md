# Log

Append-only chronological record of every vault event. One entry per event, each
starting `## [YYYY-MM-DD] <op> | <title>` so it stays greppable:
`grep "^## \[" log.md | tail -5` shows the last five events. Never rewrite history.

---

## [2026-07-09] scaffold | Vault created (Karpathy LLM Wiki pattern, Claude/AI content)

## [2026-07-09] ingest | Karpathy — LLM Wiki gist (founding spec; +1 source, +1 concept page)

## [2026-07-09] ingest | Claude Code Best Practices (official docs; +1 source, +2 pages, updated LLM Wiki Pattern)

## [2026-07-09] ingest | Building Effective Agents (Anthropic essay; +1 source, +1 page, updated LLM Wiki Pattern)

## [2026-07-09] query | "Agent or scripted workflow for client work?" → answered from [[Agents vs Workflows]], [[Explore Plan Code Commit]]

## [2026-07-09] lint | mechanical pass: 0 finding(s)

## [2026-07-10] review | Review gate resolved: llm-council unavailable (0/3 rounds); self-assessment filed in Reports/review-status-2026-07-10.md
