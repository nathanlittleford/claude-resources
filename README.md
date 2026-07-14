# Claude Resources

A personal, LLM-maintained Obsidian wiki of Claude/AI tips, workflows, features,
and techniques — collected from YouTube, Instagram, articles, and conversations.
Built on [Andrej Karpathy's LLM Wiki pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f):
the human curates sources and asks questions; the LLM (Claude Code) writes and
maintains every wiki page; nothing reaches the wiki without a reviewed dry-run
diff.

## How it works

Three layers, straight from the gist:

| Layer | Where | Who writes it |
|---|---|---|
| Raw sources | `Ingested/` | Written once at ingest, then **immutable** (apply refuses overwrites) |
| The wiki | `Pages/` | Claude, only via approved proposals |
| The schema | `CLAUDE.md` | Co-evolved by you and Claude, same approval flow + `--schema` |

Two navigation files: **`Index.md`** (content catalog — one line per page, read
first on every query; at this scale the index *is* the retrieval system, no
vector search by design) and **`log.md`** (append-only event log,
`grep "^## \[" log.md | tail -5` shows the last five events).

`Reports/` holds lint and review reports. `.staging/` holds pending proposals —
files there are **not** in the vault until applied. `tools/wiki` is the CLI.

## The three operations

Claude Code (opened in this vault, guided by `CLAUDE.md`) does the thinking;
`tools/wiki` does the mechanical gating. There are no LLM API calls in the
tooling — the agent session is the intelligence.

### ingest — add a source (text only)

Paste a transcript, article, summary, or point Claude at a plain-text file.
Claude interprets it (thesis, claims, actionable takeaways), reads `Index.md`
for related pages, and stages a proposal under `.staging/<slug>/`: the
`Ingested/` snapshot, new/updated `Pages/`, updated `Index.md`, and a
`_log_entry.md` with the log line to append (mandatory — apply refuses a
proposal without one, and validates its `## [date] op | title` format). Then:

```
tools/wiki status                    # see what's staged (flags invalid proposals)
tools/wiki diff <slug>               # full dry-run diff — nothing written yet
tools/wiki apply <slug> --yes        # write it (refuses without --yes;
                                     #   add --schema if it touches CLAUDE.md)
tools/wiki discard <slug> --yes      # or throw it away (irreversible, so also
                                     #   gated on --yes; the discard is logged)
```

If the vault is a git repo, every successful `apply` is committed automatically
(`wiki apply <slug>`), so any apply can be reverted with plain git.

Video/reel links are out of scope: transcript extraction lives in the separate
`digital-brain` project and will be wired in later rather than reimplemented
here. Give Claude the transcript text instead.

### ingest from Clippings/ — YouTube clips, one double-click

`Clippings/` is the inbox the Obsidian Web Clipper saves YouTube notes into
(embed + frontmatter + a "Transcript" heading of timestamped lines). Those
already contain a transcript, so they skip the extraction question entirely:

```
tools/wiki process-clippings                        # scan: READY / STAGED / SKIP
                                                    #   (exit 3 when clips are READY)
tools/wiki process-clippings --extract "<file>"     # parsed transcript for one clip
```

Clips without a parseable transcript are **skipped and reported**, never fail
the batch. For each READY clip, Claude interprets the extracted transcript like
any pasted text and stages a normal proposal with one addition:
`_ingested_clippings.txt` at the proposal root lists the clip filename(s). On
apply — after the `Ingested/` snapshot (original clip content, schema
frontmatter) is safely written — the original is removed from `Clippings/`:
content moved into the immutable raw layer, inbox cleared. Apply refuses the
manifest if a listed clip is missing or the proposal stages nothing into
`Ingested/`.

**`run-clippings.command`** (vault root) is the no-Terminal path: double-click
it in Finder. It scans `Clippings/`, hands READY clips to `claude -p` to
interpret and stage (with tool permissions limited to reading, staging writes
under `.staging/`, and the scan/diff/status subcommands — `apply` and `discard`
are not in its allowlist), prints the dry-run diff and vault status, and waits
for a keypress so you can read the output. It never applies anything; you
review and run `tools/wiki apply <slug> --yes` yourself.

### query — ask a question

Claude reads `Index.md` first, drills into only the pages it points at, and
answers citing them (`from [[Page A]], [[Page B]]`). Queries are logged with
`tools/wiki note query "<question>"`. Good answers can be filed back into the
wiki as new pages — via the same staging flow — so explorations compound.

### lint — health-check the vault

```
tools/wiki lint          # print the mechanical report (exit 1 if findings)
tools/wiki lint --write  # also save it to Reports/lint-<date>.md
```

Mechanical checks: broken wikilinks, orphan pages, pages missing from the
index, index entries pointing nowhere, missing provenance, off-whitelist or
mis-counted tags, missing frontmatter, outbound-link rule, unused sources
(no page cites them — the derived half of the cross-linking rule),
Pages/Ingested stem collisions, and tag-whitelist drift between CLAUDE.md and
the tool. Claude then reads the whole wiki and adds semantic
findings to the report: contradictions, superseded claims, merge/split
candidates, concepts that deserve their own page. **Lint never edits the wiki**
— every fix goes through the staging flow.

## Safety model

Be precise about what is mechanical and what is discipline:

**Mechanically enforced by `tools/wiki`** (for anything that goes through it):

- `apply` requires the literal `--yes` flag; without it you get the review
  instructions and exit code 2. Proposals touching `CLAUDE.md` — the schema
  that governs the gate itself — additionally require `--schema`.
- Every apply must carry a `_log_entry.md`; its entries are format-checked,
  must be dated today (no backdating), and are appended to `log.md`. A
  proposal containing a full `log.md` is rejected. `note` refuses the ops the
  tool logs itself (ingest/apply/discard/lint) and multi-line text, so the
  log can't be spoofed through the side door.
- Staged writes are confined to `Pages/`, `Ingested/`, `Index.md`, `CLAUDE.md`,
  `README.md`. Path traversal, reserved filenames, and writes to `tools/`,
  `Reports/`, `Clippings/`, `.obsidian/` or anywhere else are rejected before
  anything is copied. The only thing apply ever does to `Clippings/` is remove
  a clip its proposal has snapshotted into `Ingested/` (via
  `_ingested_clippings.txt`, validated first). Overwriting an existing `Ingested/` snapshot is refused (layer-1
  immutability; a byte-identical restage passes so an interrupted apply can
  be re-run). Nothing in the workflow ever needs to edit a source: the
  source→page direction of cross-linking is derived, not stored. `diff`
  renders invalid proposals with an `!! apply will refuse` marker instead of
  dying, so you can always review what you're rejecting.
- `discard` is irreversible, so it is also gated on `--yes` and logged.
- Each apply is git-committed when the vault is a repo, so it can be reverted.
- All paths resolve relative to this vault; the tooling cannot touch other
  vaults or repos.

**Discipline, enforced by `CLAUDE.md`, not code:** nothing physically stops an
agent session from writing vault files directly, bypassing the CLI. The schema
forbids it (see "Write discipline" in `CLAUDE.md`); the sanctioned exceptions
are `Reports/` (lint and review output) and `tools/wiki note` (append one
formatted log line for file-less events like queries). Changes to `tools/wiki`
itself and to this documentation's supporting scripts land through ordinary
git review, not `wiki apply` — the gate cannot approve changes to the gate.
If you see wiki content change without a matching log entry and git commit, a
session broke discipline — `git log` will show it.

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
model-behavior, integration, meta — canonical copy in `tools/wiki`, drift
linted), provenance (`source_url` or `sources:` list — required), `source_type`,
`source_date`, `ingested`, `updated`, `status` (current/superseded). Superseded
pages are flagged, never deleted. Full rules in `CLAUDE.md`.

## Setup

No dependencies — `tools/wiki` is Python 3 stdlib. Open the folder as an
Obsidian vault, open Claude Code in it, and ingest something. To create the
GitHub repo (first time only): `./tools/setup-github.sh` — initialises git,
pushes `main` once as bootstrap, enables branch protection, and leaves you on
a working branch; day-to-day changes go through PRs, never straight to `main`.
Note: branch protection on **private personal repos requires GitHub Pro** — if
the API call fails, skip it; the per-apply local commits are where the real
version-history value lives.
