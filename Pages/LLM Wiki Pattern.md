---
type: concept
title: The LLM Wiki pattern (Karpathy)
tags: [workflow, context-management, meta]
sources:
  - https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f
  - https://code.claude.com/docs/en/best-practices
  - https://www.anthropic.com/engineering/building-effective-agents
ingested: 2026-07-09
updated: 2026-07-11
status: current
---

# LLM Wiki Pattern

**Thesis:** instead of RAG-style retrieval that re-derives answers from raw
documents on every question, have the LLM **incrementally build and maintain a
persistent wiki** between you and the sources. Knowledge is compiled once at
ingest and kept current, so it compounds instead of being rediscovered.

## Key claims

- RAG has no accumulation: every subtle question re-synthesizes from fragments.
  A maintained wiki already contains the cross-references, flagged
  contradictions, and evolving synthesis.
- Division of labour: the human curates sources, directs analysis, and asks
  questions; the LLM does **all** the writing, filing, cross-referencing and
  bookkeeping. "Obsidian is the IDE; the LLM is the programmer; the wiki is
  the codebase."
- Three layers: immutable **raw sources** → LLM-owned **wiki** → the
  **schema** file (CLAUDE.md) that turns a generic chatbot into a disciplined
  maintainer.
- Three operations: **ingest** (integrate a new source across many pages),
  **query** (index-first lookup, cited answer, file good answers back in),
  **lint** (periodic health check: contradictions, stale claims, orphans,
  missing pages).
- Index-first retrieval scales to ~100 sources / hundreds of pages with no
  embedding infra; add real search (e.g. qmd) only when growth demands it.
- Wikis die from maintenance burden, not lack of value; LLMs make maintenance
  near-free, which is why the pattern works where human wikis get abandoned.
  Spiritual ancestor: Vannevar Bush's Memex (1945) — the Memex lacked a
  maintainer, the LLM is one.

## Actionable takeaways for this vault

- Keep sources one-at-a-time and stay in the loop at ingest (Karpathy's own
  preference) rather than batch-ingesting unsupervised.
- File good query answers back into the wiki so explorations compound.
- The schema is a living document — co-evolve CLAUDE.md as usage reveals what
  works.
- Resist adding search infrastructure until the index stops being enough.

## Related

- [[Context Management in Claude Code]] — the wiki is externalised context:
  compiled knowledge lives on disk so it doesn't have to survive in a session
  window. The same "keep the schema lean" advice applies to this vault's
  CLAUDE.md.
- [[Explore Plan Code Commit]] — the ingest workflow mirrors this phase
  discipline: read the source, propose (plan), stage, then apply.
- [[Agents vs Workflows]] — in Anthropic's terms this vault is a *workflow*,
  not an agent: LLM proposes, tooling gates the writes, human approves.

## Sources

- [[Karpathy LLM Wiki (source)]] — the founding gist, fetched 2026-07-09.
- [[Claude Code Best Practices (source)]] — fed the context-discipline and
  phase-discipline claims echoed in this page's Related notes (2026-07-09
  ingest, "updated LLM Wiki Pattern").
- [[Building Effective Agents (source)]] — fed the workflow-not-agent framing
  of this vault (2026-07-09 ingest, "updated LLM Wiki Pattern").
