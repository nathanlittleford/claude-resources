# LLM Council Transcript — Round 1 of 3 — 2026-07-10

**Question:** Review the Claude Resources vault against the six metrics in
`Reports/review-status-2026-07-10.md` (Functionality, UX, Schema soundness,
Safety, Documentation, Fidelity to the Karpathy gist). This reopens the review
gate that was RESOLVED-BLOCKED on 2026-07-10 (llm-council unavailable, 0/3
rounds run) — the skill is now installed.

**Method:** 5 advisor sub-agents in parallel (each read the vault files
directly), anonymous peer review by 5 sub-agents (mapping: A=Outsider,
B=Executor, C=Contrarian, D=Expansionist, E=First Principles), chairman
synthesis.

**Session constraints:** Bash and vault writes were denied session-wide, so
(a) all review was desk-checked from source — no advisor executed
`tools/wiki`; (b) round-1 fixes were built as an installable proposal outside
the vault rather than applied in place.

---

## Advisor responses

### The Contrarian
1. **The gate is theater at the edges** — enforcement is prompt-level; `lint --write` writes Reports/ and appends log.md outside any gate (tools/wiki:281-283); "no auto-apply path" is only true inside the tool.
2. **Layer-1 immutability unenforced** — `check_target` (tools/wiki:94-103) allows overwriting an existing `Ingested/` snapshot; `Reports/` called "read-only" yet sits in ALLOWED_TARGET_DIRS (:34).
3. **Log append ≠ log integrity** — `_log_entry.md` appended unvalidated (:193-196); status's "vault matches its applied history" (:155) asserted, never verified.
4. **Live cross-link contradiction** — log.md:13,15 claim two ingests updated LLM Wiki Pattern; neither source's Fed: line lists it; the page keeps single `source_url` where schema mandates `sources:`; Index.md:9 stale at "1 source". Rule 2 violated in the seed data; lint blind to it.
5. **Lint gaps** — no outbound-link check, no tag-count check, orphan check counts a source's own Fed: backlink (:239-260), Pages/Ingested stem collisions merge silently (:227), staged `_log_entry.md` under a subdir silently dropped (:89).
6. **Fidelity crack** — two of three "immutable raw sources" are LLM-condensed summaries; the source-of-truth layer is already interpretation.

### The First Principles Thinker
The vault is FOR making ingestion cheap enough that knowledge compounds past source #3; the metrics grade build quality, not throughput — though the staging flow itself is sound. "No auto-apply path" (README:77) is convention, not enforcement — the same agent that stages can `apply --yes`; the real gate is CLAUDE.md compliance and the docs should say so. Defects: tag whitelist duplicated (CLAUDE.md + tools/wiki:29-32); lint misses cross-linking rules 1-2; `apply` doesn't require `_log_entry.md` (:193); index metadata already rotting (Index.md:9 "1 source"); REQUIRED_FIELDS omits `updated` (:36). Fidelity to the gist genuinely 1:1; gaps are enforcement, not design.

### The Expansionist
Build clears its bars; unclaimed value: 1) file the answered query (log.md:17) as the first `type: comparison` page — cheapest win, demonstrates "answers compound"; 2) self-assessment undersells lint's bidirectional index checks; 3) 60% of the tag whitelist dormant — a curation roadmap; 4) git leverage unclaimed — setup-github.sh never run.

### The Outsider
CLAUDE.md — the guaranteed-read file — makes a newcomer fail the core workflow: its ingest step 3 stages a doomed `log.md` (rejected at tools/wiki:100-102; `_log_entry.md` never mentioned), step 5 omits `--yes` (dies at :174-184). "Queries are logged" (README.md:58) has no mechanism — log.md:17 must have been hand-edited. `lint --write` contradicts "no auto-apply path anywhere" (README.md:77). Lint never checks rules 1-2; REQUIRED_FIELDS omits `updated`; "whitelist-enforced" overstates (lint-time only). Minor: branch protection needs GitHub Pro on private personal repos.

### The Executor
Desk-checked all six code paths; gate's happy path verified (--yes required, log.md rewrite dies at :102, traversal at :97). Ranked: 1) Ingested/ immutability unenforced (~3-line fix in check_target); 2) apply silently skips logging when `_log_entry.md` absent (:193-197, ~3-line fix); 3) lint misses rules 1-2; 4) lint crashes on empty vault (unguarded Index.md read, :228); 5) frontmatter regex fails without trailing newline (:49); 6) status doesn't validate staged proposals; 7) cosmetic: "(new file)" mislabel, apply not atomic. Nothing blocks Monday use.

---

## Peer review highlights

- **Strongest responses:** Executor (3 votes — everything verifies, fixes are ~3 lines) and Contrarian (2 votes — only advisor who audited the live data and found the seed-rot violation).
- **Unanimous blind spot:** Expansionist — zero defects found; praised lint for coverage the other four disproved. Its keeper: file the query answer as the first comparison page.
- **New findings only peer review caught:**
  1. The gate bypass has already happened — log.md:21 and Reports/review-status-2026-07-10.md were written outside any tool path (Reviewer 5).
  2. `discard` is the tool's one unguarded irreversible command: no `--yes`, no log entry (Reviewers 3, 5).
  3. No rollback — apply rmtree's the proposal after writing; needs a per-apply git commit (Reviewer 4).
  4. Live Obsidian target — no pre-apply dirty-check; the vault has uncommitted drift right now (Reviewer 2).
  5. CLAUDE.md sits in ALLOWED_TARGET_FILES — the constitution is amendable by the thing it constrains, unflagged (Reviewer 3).
  6. The 2026-07-09 query skipped CLAUDE.md's own step 4 — the answer was never offered for filing (Reviewer 1).
  7. Process gap: nobody executed tools/wiki end-to-end; all desk-checked (Reviewer 1).

---

## Chairman's verdict — round 1

**Per-metric:** Functionality pass-with-fixes · UX pass-with-fixes · Schema
soundness **FAIL** · Safety pass-with-fixes · Documentation **FAIL** ·
Fidelity pass.

**Summary:** a well-designed system whose enforcement and documentation lag
its own claims, with schema rot already present in the seed data. Fixable in
one focused session; most fixes are single-digit lines. Fix the code, not the
promises — the pattern's whole value is that a fresh LLM session can trust
the written rules.

**Ranked fix list (all staged in the round-1 proposal):**
1. Enforce Ingested/ immutability in `check_target`.
2. Mandatory, format-validated `_log_entry.md` in `cmd_apply`.
3. Fix CLAUDE.md's ingest recipe (`_log_entry.md`, `apply <slug> --yes`).
4. Correct false doc claims (README safety model; Reports/ removed from the staged surface; "queries are logged" given a real mechanism: `wiki note`).
5. Gate `discard` behind `--yes` and log it.
6. Close lint gaps (rules 1-2 reciprocity, outbound links, tag count, `updated` required, orphan count from Pages only, Index.md guard, frontmatter regex, whitelist drift, stem collisions, reserved-filename rejection).
7. Repair seed rot (sources: list, Index counts, Fed: backlinks).
8. `--schema` flag required for proposals touching CLAUDE.md.
9. File the answered query as the first comparison page (+ inbound links).
10. Per-apply git commit + dirty-target warning. setup-github.sh execution remains blocked in this session (Bash denied); branch-protection caveat documented instead.

**The one thing first:** the Ingested/ overwrite guard — the smallest change
that turns layer 1's foundational promise from prose into a guarantee.
