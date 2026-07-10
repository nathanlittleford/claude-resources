# Claude Resources — Vault Schema

This is the schema file for the **Claude Resources** vault: a personal, LLM-maintained
wiki of Claude/AI tips, workflows, features, and techniques collected from YouTube,
Instagram, articles, and conversations. It follows Andrej Karpathy's LLM Wiki pattern
(gist `442a6bf555914893e9891c11519de94f`): the human curates sources and asks
questions; the LLM writes and maintains every wiki page. This file is what makes the
LLM a disciplined wiki maintainer rather than a generic chatbot.

**This vault only.** Never read from or write to any other vault or repo from a
session opened here — not `AI Brain (freaky)` (school subjects), not
`~/Developer/personal/digital-brain`, not anything else.

## The three layers

1. **Raw sources** — `Ingested/`. Immutable snapshots of source material (transcripts,
   articles, summaries). Written once at ingest, never edited afterwards.
2. **The wiki** — `Pages/`. LLM-generated, LLM-maintained markdown pages. Created and
   updated only through the ingest workflow's apply step, or an approved lint fix.
3. **The schema** — this file. Co-evolves with the vault; propose changes to it the
   same way as any other write (dry-run first).

## Folder layout

```
Claude Resources/
├── CLAUDE.md        # this schema
├── README.md        # system documentation
├── Index.md         # content catalog — read FIRST on every query
├── log.md           # append-only chronological event log
├── Ingested/        # immutable raw source snapshots
│   └── assets/      # downloaded images (Obsidian attachment folder)
├── Pages/           # the wiki itself
├── Reports/         # lint reports (read-only output, never auto-applied)
├── tools/wiki       # CLI: status / diff / apply / discard / lint / log
└── .staging/        # dry-run proposals live here until applied or discarded
```

## Frontmatter schema

Every file in `Pages/` and `Ingested/` starts with YAML frontmatter:

```yaml
---
type: source | concept | tool | workflow | comparison
title: Human-readable title
tags: [prompting, workflow]          # from the whitelist below, 1–3 tags
source_url: https://…                # provenance — REQUIRED, never omit
source_type: youtube | instagram | article | gist | docs | conversation
source_date: YYYY-MM-DD              # when the source was published (if known)
ingested: YYYY-MM-DD                 # when it entered this vault
updated: YYYY-MM-DD                  # last wiki edit touching this page
status: current | superseded         # lint flips to superseded, never deletes
---
```

- `Ingested/` files use `type: source`. `Pages/` files use the other types.
- A `Pages/` page synthesized from several sources lists every contributing source
  URL in a `sources:` list instead of a single `source_url`.
- `status: superseded` pages stay in place with a `> [!warning] Superseded by [[…]]`
  callout at the top, so old claims remain visible but clearly retired.

## Tag whitelist

Use only these tags (propose additions via a schema change, don't invent silently):

`#prompting` · `#workflow` · `#feature` · `#tool-comparison` · `#agents` ·
`#context-management` · `#claude-code` · `#model-behavior` · `#integration` · `#meta`

## Cross-linking rules

The wiki must stay a web, not a pile:

1. Every page carries at least one outbound `[[wikilink]]` to another page.
2. Every `Ingested/` source links to each wiki page it fed; each of those pages links
   back to the source in a `## Sources` section.
3. Every page is listed in `Index.md` — a page not in the index does not exist.
4. When an ingest touches a topic an existing page covers, **update that page** and
   link it; don't create a near-duplicate.

## Operations

### ingest (text only — see scope note)

Input: a pasted transcript, a pasted article/summary, or a path to a plain-text file.

1. Read the source. Interpret it: thesis, key claims, actionable takeaways.
2. Read `Index.md` to find existing pages the new material relates to.
3. Write a **proposal** under `.staging/<slug>/` mirroring vault paths: the new
   `Ingested/` snapshot, new or updated `Pages/`, the updated `Index.md`, and the
   new `log.md` line. Never write to the vault directly.
4. Run `tools/wiki diff` and show the user the full dry-run diff.
5. Only on the user's explicit go-ahead, run `tools/wiki apply`. `discard` throws
   the proposal away. **There is no auto-apply path.**

**Scope note:** if the user gives a bare video/reel link, do NOT build or run any
video/audio extraction here — that lives in the separate `digital-brain` project
(yt-dlp/Whisper) and duplicating it would fork two implementations. Say that
extraction is deferred to a future digital-brain integration and ask for a
transcript or text instead.

### query

1. Read `Index.md` first — always. It tells you where to drill in.
2. Read only the pages the index points at for this question.
3. Answer, citing every page used: `(from [[Page A]], [[Page B]])`.
4. If the answer is a synthesis worth keeping (a comparison, an analysis), offer to
   file it back into the wiki as a new page — through the ingest staging flow, never
   directly.

### lint

1. Run `tools/wiki lint` for the mechanical checks (broken links, orphan pages,
   missing provenance, off-whitelist tags, index/page mismatches).
2. Read the whole wiki and add semantic findings to the report: contradictions
   between pages, claims a newer source supersedes, pages that should merge or split,
   concepts mentioned often enough to deserve their own page.
3. The output is a report in `Reports/lint-YYYY-MM-DD.md`. **Lint never edits the
   wiki.** Each fix the user approves goes through the normal staging flow.

## log.md convention

Append-only. One entry per event, one consistent prefix so plain unix tools work:

```
## [2026-07-09] ingest | Karpathy — LLM Wiki
## [2026-07-10] query | "What's the best way to manage context?"
## [2026-07-12] lint | 2 contradictions, 1 orphan
```

`grep "^## \[" log.md | tail -5` → the last five events. Never rewrite old entries.

## Scale posture

Per Karpathy: at this size (well under ~100 sources) the index file **is** the
retrieval system. No embeddings, no vector search, no search infra. Revisit only if
the vault actually grows past that point.
