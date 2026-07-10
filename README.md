# Claude Resources

A personal, LLM-maintained Obsidian wiki of Claude/AI tips, workflows, features,
and techniques — collected from YouTube, Instagram, articles, and conversations.
Built on [Andrej Karpathy's LLM Wiki pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f):
the human curates sources and asks questions; the LLM (Claude Code) writes and
maintains every wiki page; nothing reaches the vault without a reviewed dry-run
diff.

## How it works

Three layers, straight from the gist:

| Layer | Where | Who writes it |
|---|---|---|
| Raw sources | `Ingested/` | Written once at ingest, then **immutable** |
| The wiki | `Pages/` | Claude, only via approved proposals |
| The schema | `CLAUDE.md` | Co-evolved by you and Claude, same approval flow |

Two navigation files: **`Index.md`** (content catalog — one line per page, read
first on every query; at this scale the index *is* the retrieval system, no
vector search by design) and **`log.md`** (append-only event log,
`grep "^## \[" log.md | tail -5` shows the last five events).

`Reports/` holds lint reports. `.staging/` holds pending proposals — files there
are **not** in the vault until applied. `tools/wiki` is the CLI.

## The three operations

Claude Code (opened in this vault, guided by `CLAUDE.md`) does the thinking;
`tools/wiki` does the mechanical gating. There are no LLM API calls in the
tooling — the agent session is the intelligence.

### ingest — add a source (text only)

Paste a transcript, article, summary, or point Claude at a plain-text file.
Claude interprets it (thesis, claims, actionable takeaways), reads `Index.md`
for related pages, and stages a proposal under `.staging/<slug>/`: the
`Ingested/` snapshot, new/updated `Pages/`, updated `Index.md`, and a
`_log_entry.md` line. Then:

```
tools/wiki status              # see what's staged
tools/wiki diff <slug>         # full dry-run diff — nothing written yet
tools/wiki apply <slug> --yes  # write it (refuses without --yes)
tools/wiki discard <slug>      # or throw it away
```

Video/reel links are out of scope: transcript extraction lives in the separate
`digital-brain` project and will be wired in later rather than reimplemented
here. Give Claude the transcript text instead.

### query — ask a question

Claude reads `Index.md` first, drills into only the pages it points at, and
answers citing them (`from [[Page A]], [[Page B]]`). Good answers can be filed
back into the wiki as new pages — via the same staging flow — so explorations
compound. Queries are logged.

### lint — health-check the vault

```
tools/wiki lint          # print the mechanical report (exit 1 if findings)
tools/wiki lint --write  # also save it to Reports/lint-<date>.md
```

Mechanical checks: broken wikilinks, orphan pages, pages missing from the
index, index entries pointing nowhere, missing provenance, off-whitelist tags,
missing frontmatter. Claude then reads the whole wiki and adds semantic
findings to the report: contradictions, superseded claims, merge/split
candidates, concepts that deserve their own page. **Lint never edits the wiki**
— every fix goes through the staging flow.

## Safety model

- `apply` requires the literal `--yes` flag; without it you get the review
  instructions and exit code 2. There is no auto-apply path anywhere.
- `log.md` is append-only — proposals stage log lines in `_log_entry.md`; a
  proposal containing a full `log.md` is rejected.
- Staged writes are confined to `Pages/`, `Ingested/`, `Reports/`, `Index.md`,
  `CLAUDE.md`, `README.md`. Path traversal and writes to `tools/`, `.obsidian/`
  or anywhere else are rejected before anything is copied.
- All paths are resolved relative to this vault; the tooling cannot touch other
  vaults or repos.

## Why CLI-only (no dashboard)

Deliberate choice, per the gist's own advice to stay minimal at small scale:

- `tools/wiki status` already answers "what state is everything in and what do
  I do next" in one screen, with the exact commands to run.
- Obsidian itself is the visual dashboard — graph view for the link structure,
  backlinks pane, tag pane.
- A web UI would be a third surface to maintain that duplicates those two, for
  a single-user vault currently holding a handful of pages.

Revisit if the vault approaches Karpathy's ~100-source threshold, at which
point proper search (e.g. [qmd](https://github.com/tobi/qmd)) matters before a
dashboard does.

## Schema quick reference

Every page carries YAML frontmatter: `type` (source/concept/tool/workflow/
comparison), `title`, `tags` (1–3 from the whitelist: prompting, workflow,
feature, tool-comparison, agents, context-management, claude-code,
model-behavior, integration, meta), provenance (`source_url` or `sources:`
list — required), `source_type`, `source_date`, `ingested`, `updated`,
`status` (current/superseded). Superseded pages are flagged, never deleted.
Full rules in `CLAUDE.md`.

## Setup

No dependencies — `tools/wiki` is Python 3 stdlib. Open the folder as an
Obsidian vault, open Claude Code in it, and ingest something. To create the
GitHub repo (first time only): `./tools/setup-github.sh` — initialises git,
pushes `main` once as bootstrap, enables branch protection, and leaves you on
a working branch; day-to-day changes go through PRs, never straight to `main`.
