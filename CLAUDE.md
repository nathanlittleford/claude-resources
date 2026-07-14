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
   articles, summaries). Written once at ingest, never edited afterwards —
   `tools/wiki apply` refuses any proposal that would overwrite an existing
   `Ingested/` file (a byte-identical restage passes, so an interrupted apply
   can be re-run). Nothing in the workflow ever requires editing a source:
   source→page links are derived, never stored (see cross-linking rule 2).
2. **The wiki** — `Pages/`. LLM-generated, LLM-maintained markdown pages. Created and
   updated only through the ingest workflow's apply step, or an approved lint fix.
3. **The schema** — this file. Co-evolves with the vault; propose changes to it the
   same way as any other write (dry-run first). Because it governs the gate itself,
   applying a proposal that touches CLAUDE.md requires `--yes --schema`.

## Folder layout

```
Claude Resources/
├── CLAUDE.md        # this schema
├── README.md        # system documentation
├── Index.md         # content catalog — read FIRST on every query
├── log.md           # append-only chronological event log
├── Clippings/       # web-clipper inbox: YouTube clips awaiting ingest —
│                    #   pre-wiki, transient; see process-clippings below
├── Ingested/        # immutable raw source snapshots
│   └── assets/      # downloaded images (Obsidian attachment folder)
├── Pages/           # the wiki itself
├── Reports/         # lint & review reports — written directly by lint/review,
│                    #   never via apply (not part of the staged surface)
├── tools/wiki       # CLI: status / diff / apply / discard / lint / log / note
│                    #   / process-clippings
├── run-clippings.command  # double-click launcher for the clippings flow
└── .staging/        # dry-run proposals live here until applied or discarded
```

## Write discipline

The staging gate is mechanical only for writes that go through `tools/wiki`;
for everything else it is a discipline this schema imposes on the session.
Concretely:

- `Pages/`, `Ingested/`, `Index.md`, `README.md`, and this file change **only**
  via `.staging/` proposal → `diff` → `apply --yes`. Never write them directly.
- `log.md` is append-only and gains lines **only** through `tools/wiki`, via
  its four writers: `apply` (the proposal's `_log_entry.md`, dated today and
  format-checked), `lint --write`, `discard`, and `note <op> "<text>"` for
  events with no file changes (queries, reviews — `note` refuses the ops the
  tool logs itself: ingest/apply/discard/lint).
- `Reports/` is the one direct-write surface: `lint --write` and review/council
  reports land there without staging. Nothing in `Reports/` is ever load-bearing
  for the wiki itself.
- `Clippings/` is the pre-ingest inbox, owned by the Obsidian Web Clipper and
  the human. Wiki operations never write or edit files there; proposals may not
  target it. The one sanctioned interaction: `apply` **removes** a clip listed
  in a proposal's `_ingested_clippings.txt` after its content has been
  snapshotted into `Ingested/` — the "move into the raw layer" that completes
  a clip's ingest.
- Everything else in the vault (`tools/`, `.obsidian/`, `.staging/` internals)
  is off-limits to wiki operations; the human owns it. Changes to `tools/wiki`
  itself — including any bundle that carries them alongside wiki-surface files
  and log lines — land through ordinary git review, not `wiki apply`: the gate
  cannot be asked to approve changes to the gate. In that git-reviewed path,
  log lines keep the dates the events actually happened.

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
  URL in a `sources:` list instead of a single `source_url` (drop `source_url`,
  `source_type`, and `source_date` when converting — they describe a single source).
- `status: superseded` pages stay in place with a `> [!warning] Superseded by [[…]]`
  callout at the top, so old claims remain visible but clearly retired.

## Tag whitelist

Use only these tags (propose additions via a schema change, don't invent silently):

`#prompting` · `#workflow` · `#feature` · `#tool-comparison` · `#agents` ·
`#context-management` · `#claude-code` · `#model-behavior` · `#integration` · `#meta`

The canonical copy lives in `tools/wiki` (`TAG_WHITELIST`); this section mirrors
it for human readers, and `lint` flags any drift between the two. A schema change
that touches the whitelist must update both in the same proposal.

## Cross-linking rules

The wiki must stay a web, not a pile:

1. Every page carries at least one outbound `[[wikilink]]` to another page.
2. Every page that draws on a source cites it in a `## Sources` section
   (wikilink to the snapshot). Only this page→source direction is **stored**;
   the reverse (which pages a source fed) is **derived** — Obsidian's
   backlinks pane shows it and lint flags any source no page cites — so
   sources never need editing after ingest. (Older snapshots carry a `Fed:`
   line from before this rule; it is historical prose, not maintained.)
3. Every page is listed in `Index.md` — a page not in the index does not exist.
4. When an ingest touches a topic an existing page covers, **update that page** and
   link it; don't create a near-duplicate.

Rules 1–3 are checked mechanically by `tools/wiki lint`.

## Operations

### ingest (text only — see scope note)

Input: a pasted transcript, a pasted article/summary, or a path to a plain-text file.

1. Read the source. Interpret it: thesis, key claims, actionable takeaways.
2. Read `Index.md` to find existing pages the new material relates to.
3. Write a **proposal** under `.staging/<slug>/` mirroring vault paths: the new
   `Ingested/` snapshot, new or updated `Pages/`, the updated `Index.md`, and a
   `_log_entry.md` file at the proposal root containing the log line(s) to append
   (format `## [YYYY-MM-DD] <op> | <title>` — never a full `log.md`; apply
   refuses that, and refuses to run at all without `_log_entry.md`). Never write
   to the vault directly.
4. Run `tools/wiki diff <slug>` and show the user the full dry-run diff.
5. Only on the user's explicit go-ahead, run `tools/wiki apply <slug> --yes`
   (the tool refuses without the literal `--yes`; add `--schema` as well if the
   proposal touches CLAUDE.md). `tools/wiki discard <slug> --yes` throws the
   proposal away. **There is no auto-apply path inside the tool.**

**Scope note:** if the user gives a bare video/reel link, do NOT build or run any
video/audio extraction here — that lives in the separate `digital-brain` project
(yt-dlp/Whisper) and duplicating it would fork two implementations. Say that
extraction is deferred to a future digital-brain integration and ask for a
transcript or text instead. (Clips saved by the Obsidian Web Clipper already
contain a transcript — those go through `process-clippings` below, which is
parsing, not extraction.)

### ingest from Clippings/ (process-clippings)

YouTube clips saved by the Obsidian Web Clipper land in `Clippings/` with an
embed, frontmatter (`title`, `source` URL, `published`), and a "Transcript"
heading of timestamped lines. To ingest them:

1. Run `tools/wiki process-clippings`. It reports each clip as READY (parseable
   transcript), STAGED (a proposal already claims it), or SKIP (no parseable
   transcript — the batch continues without it; fix the clip or paste its text
   through the normal ingest instead). Exit code 3 means at least one clip is
   READY.
2. For each READY clip: read it with
   `tools/wiki process-clippings --extract "<filename>"` and interpret it
   exactly like a pasted transcript — thesis, key claims, actionable takeaways.
3. Stage the ordinary ingest proposal, plus two clip-specific parts:
   - the `Ingested/` snapshot preserves the **original clip content** (embed
     line and transcript verbatim) under normalized schema frontmatter — the
     clipper's `tags: [clippings]` is replaced by whitelist tags, `source:`
     becomes `source_url:`, `published:` becomes `source_date:`;
   - `_ingested_clippings.txt` at the proposal root lists the clip filename(s),
     bare names only. On apply, after the snapshot is written, the original is
     removed from `Clippings/` — content moved, nothing lost. Apply refuses the
     manifest if a listed clip is missing or nothing is staged into `Ingested/`.
4. Same gate as everything else: `diff`, human review, manual `apply --yes`.
   **Never auto-apply**, including when launched from `run-clippings.command` —
   the launcher only scans, stages, and diffs.

### query

1. Read `Index.md` first — always. It tells you where to drill in.
2. Read only the pages the index points at for this question.
3. Answer, citing every page used: `(from [[Page A]], [[Page B]])`.
4. Log the query: `tools/wiki note query "<the question>"`.
5. If the answer is a synthesis worth keeping (a comparison, an analysis), offer to
   file it back into the wiki as a new page — through the ingest staging flow, never
   directly. Don't skip this offer: filed answers are how explorations compound.

### lint

1. Run `tools/wiki lint` for the mechanical checks (broken links, orphan pages,
   missing provenance, off-whitelist or mis-counted tags, index/page mismatches,
   missing frontmatter, cross-linking rules 1–2, whitelist drift, stem collisions).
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
Entries come from `apply` (via `_log_entry.md`), `lint --write`, `discard`, and
`tools/wiki note` — never from editing the file by hand.

## Scale posture

Per Karpathy: at this size (well under ~100 sources) the index file **is** the
retrieval system. No embeddings, no vector search, no search infra. Revisit only if
the vault actually grows past that point.
