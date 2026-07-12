---
type: comparison
title: Agent vs Workflow for Client Automation
tags: [agents, tool-comparison]
sources:
  - https://www.anthropic.com/engineering/building-effective-agents
  - https://code.claude.com/docs/en/best-practices
ingested: 2026-07-11
updated: 2026-07-11
status: current
---

# Agent vs Workflow for Client Automation

**Question this page answers:** for a client automation job (Luma Works
context: web builds, integrations, content pipelines), should the LLM run as a
self-directing *agent* or inside a predefined *workflow*? Filed back from the
2026-07-09 query, per the pattern's "good answers compound" rule.

## The comparison

| | Scripted workflow | Agent |
|---|---|---|
| Control flow | Predefined code path; LLM fills steps | LLM directs its own process and tool use |
| Cost / latency | Predictable, low | Variable, higher (loops, retries) |
| Reliability | High — failures are localized to a step | Lower — errors compound across self-directed steps |
| Debugging | Step boundaries make failures legible | Needs transparency work (visible planning) to debug |
| Right fit | Known, repeatable job shape | Open-ended tasks where steps can't be enumerated |

## The verdict (as answered 2026-07-09)

Default to a **workflow** for client work. Anthropic's own ladder — single LLM
call → workflow patterns (chaining, routing, parallelization,
orchestrator-workers, evaluator-optimizer) → full agent — says to pick the
least autonomous design that solves the task, and client automation almost
always has an enumerable job shape. Escalate to an agent only when the task
genuinely can't be pre-decomposed, and then budget for transparency and
tool-interface design. Phase discipline (explore → plan → code → commit)
applies either way: it is the workflow-shaped harness that keeps even agentic
sessions convergent.

Billing/client angle: workflows give predictable cost and failure modes you
can put an SLA on; agents don't yet.

## Related

- [[Agents vs Workflows]] — the underlying distinction and autonomy ladder.
- [[Explore Plan Code Commit]] — the phase harness that applies in both modes.
- [[LLM Wiki Pattern]] — this vault itself is the same call made for knowledge
  management: workflow, not agent.

## Sources

- [[Building Effective Agents (source)]] — the autonomy-ladder and
  least-autonomy guidance.
- [[Claude Code Best Practices (source)]] — the phase-discipline and
  verification framing.
