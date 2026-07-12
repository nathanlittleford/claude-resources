---
type: workflow
title: Explore → Plan → Code → Commit
tags: [workflow, claude-code]
source_url: https://code.claude.com/docs/en/best-practices
source_type: docs
source_date: 2026-07-09
ingested: 2026-07-09
updated: 2026-07-11
status: current
---

# Explore Plan Code Commit

**Thesis:** run agentic coding in four explicit phases — explore, plan,
implement, commit — instead of letting the model code immediately, so it
solves the right problem before spending effort.

## The workflow

1. **Explore** — read the relevant files/context first; no writing yet.
2. **Plan** — produce and review a plan before implementation.
3. **Code** — implement against the agreed plan, verifying against tests or
   defined success criteria as you go.
4. **Commit** — commit at meaningful boundaries so progress survives crashes
   and wrong turns are cheap to revert.

## Why it works

- Most wasted agent effort comes from solving the wrong problem; the explore
  and plan phases are where that gets caught.
- Verification-in-the-loop (tests, visual diffs, success criteria) converts
  one-shot generation into iteration toward a target.

## Related

- [[Context Management in Claude Code]] — phase discipline is also context
  discipline: exploration output feeds a plan instead of polluting a long
  session.
- [[Agent vs Workflow for Client Automation]] — the phase harness is what
  keeps even agentic client work convergent; see that comparison for when to
  escalate autonomy.

## Sources

- [[Claude Code Best Practices (source)]] — official docs, captured 2026-07-09.
