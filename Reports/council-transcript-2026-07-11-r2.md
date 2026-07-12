# LLM Council Transcript — Round 2 of 3 — 2026-07-11

**Question:** Re-review the fixed tree (round-1 proposal overlaid on the
vault) against the same six metrics. Anonymization: A=Executor,
B=First Principles, C=Outsider, D=Contrarian, E=Expansionist. Three peer
reviewers ran this round (session limits), all with file access to verify
claims.

## Advisor findings

**Contrarian** — All round-1 fixes verified genuinely in; docs match code;
mental lint clean. But: (1) the fix bundle cannot pass its own gate — it
amended two existing `Ingested/` files, which the new guard refuses; `apply`
dies and `diff` dies too (render_diff→check_target), crashing the mandated
review step. (2) Permanent deadlock: rule 2 required editing a source's
`Fed:` line whenever a new page cites an old source; lint flags the omission;
apply forbids the edit. (3) Minor: backdated `_log_entry.md` lines slip
through. Schema soundness FAIL.

**First Principles** — Ingest cost stays low; the round-1 honesty repair is
real. Root cause named: `Fed:` is wiki metadata living in the immutable
layer — exempt it or move it out. Schema FAIL.

**Expansionist** — Comparison page fully schema-compliant, compounding
demonstrated, per-apply git commit delivered. Same self-blocking-proposal
contradiction flagged. Cheap extras: auto-lint after apply, log line in
commit message.

**Outsider** — Ingest steps 1–5 now work as written; README claims verify
one-for-one. New catches: CLAUDE.md "Write discipline" said log.md gains
lines "only two ways" while the code has four writers (its own log-convention
section correctly listed four); the proposal stages `tools/wiki` and
`Reports/*` which are outside the staged surface (must land by hand — never
stated); `Fed:` format never defined. Documentation FAIL (narrowly).

**Executor** — Punch list: (1) `diff` dies instead of rendering invalid
proposals — you can't review the thing you must decide on; (2) interrupted
apply wedges a proposal against the immutability guard — byte-equality pass
needed; (3) `note` can smuggle a multi-line/malformed entry (unanchored
regex). Everything else verified sound; predicted lint on the fixed tree:
clean, exit 0. Functionality/UX pass-with-fixes, rest pass.

## Peer review

Unanimous strongest: **Contrarian (D)** — connected the fix-verification, the
diff crash, and the deadlock. Unanimous blind spots: Outsider missed the
deadlock entirely (Schema PASS); Executor traced the guard deepest yet graded
Schema PASS and its byte-equality fix papers over the design conflict.

New catches all five missed:
1. `wiki note apply "…"` can **forge tool events** — reserve those ops.
2. Lint never parses `Fed:` lines — the reciprocity check accepted any
   wikilink anywhere; "exempt Fed:-only appends" presupposes a parseable
   format that doesn't exist.
3. Per-apply git commits already provide tamper-evidence and revert — git is
   the real immutability layer, so the runtime guard can stay absolute.
4. The clean design is **derived** source→page links (computed from Pages'
   `## Sources` sections; Obsidian backlinks show them free), not
   stored-then-exempted.

## Chairman's verdict — round 2

| Metric | Verdict |
|---|---|
| Functionality | PASS (conditional on diff/wedge fixes) |
| UX | PASS |
| Schema soundness | **FAIL** |
| Safety | PASS |
| Documentation | PASS (narrow — one false sentence, mandatory fix) |
| Fidelity | PASS |

**Deadlock resolution — option (a), derived `Fed:`, decisively:** the only
option that is mechanically enforceable (no `Fed:` format exists to parse),
*increases* Karpathy fidelity (the gist mandates immutable sources, never
`Fed:` lines), and permanently deletes a synchronization obligation. Git
commits remain the tamper-evidence layer, so the guard stays absolute with
only a byte-equality pass for interrupted applies.

**Round-2 fix list:** 1) revert both Ingested amendments; restate rule 2 as
stored page→source + derived source→page; lint checks "unused sources"
instead of stored reciprocity. 2) `diff` renders invalid proposals with an
`!! apply will refuse` marker instead of dying. 3) Log hardening: `note`
rejects reserved ops (ingest/apply/discard/lint) and multi-line text;
`LOG_LINE_RE` anchored; `_log_entry.md` must be dated today. 4) Fix the
"only two ways" sentence (four writers). 5) State that `tools/wiki` and
`Reports/` land via git review, not `wiki apply`. 6) Nice-to-haves deferred:
auto-lint after apply, log line in commit message, branch guard.

**One thing first:** strip the Ingested amendments from the bundle — the
derived-`Fed:` decision made concrete; everything downstream follows.

*(All six fixes 1–5 were applied to the staged bundle immediately after this
verdict; round 3 reviews the re-staged bundle.)*
