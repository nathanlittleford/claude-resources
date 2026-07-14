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
## [2026-07-10] review | llm-council located and run — reopens the "0/3 rounds, skill unavailable" blocker logged above; round 1 verdict: 2 fail (schema soundness, documentation) / 3 pass-with-fixes / 1 pass; transcript in Reports/
## [2026-07-11] fix | Council round-1 fixes: tools/wiki hardening (Ingested immutability, mandatory validated log entry, gated discard, --schema gate, per-apply git commit, expanded lint, note command), CLAUDE.md ingest-recipe repair, README safety-model honesty, LLM Wiki Pattern converted to 3-entry sources: list, Index counts corrected
## [2026-07-11] ingest | Filed 2026-07-09 answered query as first comparison page: Agent vs Workflow for Client Automation (+1 page)
## [2026-07-11] review | llm-council round 2: schema soundness still FAIL (stored Fed: lines deadlocked immutability vs cross-linking rule 2); resolution: derived source->page links, rule 2 restated, Ingested amendments reverted, diff made non-fatal, log spoofing closed
## [2026-07-12] review | llm-council round 3 (final): all six metrics PASS after closing the round-3 catches (note \r smuggling, binary diff crash, stageable lint/discard ops, bundle install-path coherence); council loop closed 3/3 rounds


## [2026-07-12] ingest | DISPOSABLE verification test — post-council end-to-end pipeline check (Pipeline Verification Note + Disposable Verification Tip); to be reverted immediately after apply is confirmed

## [2026-07-12] verify | reverted the DISPOSABLE pipeline-verification ingest — apply confirmed working end to end (stage, diff, apply, per-apply commit, log append); test page/source/index lines removed, log retained append-only

## [2026-07-12] lint | mechanical pass: 0 finding(s)

## [2026-07-14] schema | Clippings pipeline added: process-clippings command, _ingested_clippings.txt apply manifest, run-clippings.command launcher (git-reviewed tooling change)

## [2026-07-14] ingest | MCP vs API (Google Cloud Tech, YouTube via Clippings/; +1 source, +1 comparison page, updated Agents vs Workflows)
