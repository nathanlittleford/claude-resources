# Build & Review Status — 2026-07-10

Formal resolution of the build's review gate. Originally closed as *blocked,
not attempted* (llm-council skill unavailable); **reopened and run the same
day** once the skill was installed — see "Council status" below.

## Council status: RUN — see council reports in this folder

The build spec required review by the `llm-council` skill (5 advisors,
independent analysis + anonymous peer review + synthesis), max 3 rounds.

- **2026-07-09 → 2026-07-10 (morning):** skill not found anywhere; per the
  spec's "stop rather than substitute" instruction, closed as HARD BLOCKER,
  0/3 rounds run. (Preserved below for the record.)
- **2026-07-10 (this update):** `llm-council` located at
  `~/.claude/skills/llm-council` and executed. Round-by-round results live in
  `council-transcript-2026-07-10-r*.md` alongside this file.

### Council verdicts by round (chairman)

| Metric | Round 1 (2026-07-10) | Round 2 (2026-07-11) | Round 3 (2026-07-12, final) |
|---|---|---|---|
| 1. Functionality | pass-with-fixes | pass (conditional) | **pass** (conditional*) |
| 2. UX | pass-with-fixes | pass | **pass** |
| 3. Schema soundness | **fail** | **fail** | **pass** |
| 4. Safety | pass-with-fixes | pass | **pass** |
| 5. Documentation | **fail** | pass (narrow) | **pass** |
| 6. Fidelity to source | pass | pass | **pass** |

\* Conditional because every council check was desk-checked (the review
session had Bash denied): the verdict holds once `tools/wiki lint` exits 0 on
the installed tree and one real ingest→diff→apply cycle runs green.
**Closing verdict: SHIP — council loop closed, 3/3 rounds run.**

Round-1 findings were fixed in a single staged bundle (tools/wiki hardening,
CLAUDE.md/README corrections, seed-data provenance repair, first comparison
page). Round 2 found the round-1 hardening had created a new contradiction —
stored `Fed:` lines in the immutable layer deadlocked cross-linking rule 2 —
resolved by adopting **derived** source→page links, reverting the Ingested
amendments, making `diff` non-fatal, and closing log-spoofing holes. Round 3
reviewed the re-staged bundle; see `council-transcript-*-r3.md` for the
closing verdict.

### Standing caveats from the council

- The session running the council had Bash and vault writes denied, so all
  code review was desk-checked (never executed) and fixes were delivered as
  an installable proposal rather than applied in place. **First action after
  installing: run `tools/wiki lint` and one real ingest→diff→apply cycle.**
- `setup-github.sh` remains unexecuted; branch protection needs GitHub Pro on
  private personal repos (skip it — the per-apply local commits added in
  round 1 are the real version-history value).
- Obsidian rendering and multi-user UX remain untested.
- Video/link ingestion intentionally out of scope — deferred to a future
  `digital-brain` integration.

---

## Original self-assessment (superseded by the council run above)

Evidence-based (all runs happened during the 2026-07-09 build), but
self-graded — retained for provenance.

1. **Functionality** — ingest ran 3× on real content (Karpathy gist, Claude
   Code best-practices docs, Building Effective Agents essay), query
   demonstrated with citations, lint ran clean and, in a planted-defect test,
   caught all 6 seeded problems. The dry-run gate blocked: apply without
   `--yes` (exit 2), a staged `log.md` rewrite, and a staged write to
   `tools/wiki`.
2. **UX** — CLI-only by design; `tools/wiki status` shows counts, recent
   events, staged proposals, and the exact next commands. Untested with an
   actual second person.
3. **Schema soundness** — all 7 pages/sources carry provenance + dates; tags
   whitelist-enforced by lint; every page has inbound and outbound links.
   *(Council round 1 overturned this: the seed data violated the multi-source
   `sources:` rule and Fed: reciprocity, and lint could not detect either.)*
4. **Safety** — no auto-apply path exists; writes confined to the allowed
   surface with path traversal rejected. *(Council round 1 qualified this:
   true only for tool-mediated writes; `lint --write`, `discard`, and direct
   session writes sat outside the gate. Hardened in the round-1 fixes.)*
5. **Documentation** — README covers the pattern, operations, safety model,
   setup. *(Council round 1 overturned this: CLAUDE.md's ingest recipe was
   rejected by the tool itself; several README claims were false. Fixed.)*
6. **Fidelity to source** — schema/operations map 1:1 to the gist. *(Council
   round 1 upheld this.)*
