---
type: concept
title: Agents vs workflows (Anthropic's distinction)
tags: [agents, tool-comparison]
source_url: https://www.anthropic.com/engineering/building-effective-agents
source_type: article
source_date: 2024-12-19
ingested: 2026-07-09
updated: 2026-07-14
status: current
---

# Agents vs Workflows

**Thesis:** Anthropic's core distinction for agentic systems — *workflows*
follow predefined orchestration paths; *agents* let the LLM dynamically direct
its own process. Choose the least autonomous design that solves the task.

## Key claims

- Escalation ladder: single LLM call → workflow (prompt chaining, routing,
  parallelization, orchestrator-workers, evaluator-optimizer) → full agent.
  Most production wins come from the lower rungs.
- Simple, composable patterns beat complex frameworks; direct API calls keep
  what the model sees debuggable.
- The agent-computer interface (tool names, definitions, docs) deserves the
  same design care as a human UI — it is often the real performance lever.
- Transparency of planning steps is a requirement for trust and debugging,
  not a nice-to-have.

## Actionable takeaways

- When building anything agentic for clients, justify each step up the
  autonomy ladder — don't start at "agent".
- Budget real time for tool descriptions; treat them as prompts.

## Related

- [[Agent vs Workflow for Client Automation]] — this distinction applied to
  the concrete Luma Works client-work decision (filed from a query).
- [[MCP vs Traditional APIs]] — MCP is the standardization of the
  agent-computer interface: self-describing tools replace hand-written
  per-endpoint glue, cutting the cost of climbing the autonomy ladder.
- [[LLM Wiki Pattern]] — this vault is deliberately a *workflow*, not an
  agent: the LLM proposes, mechanical tooling gates the writes, the human
  approves. Least-autonomy design applied to knowledge management.
- [[Explore Plan Code Commit]] — the same keep-it-structured philosophy at
  the coding-session level.

## Sources

- [[Building Effective Agents (source)]] — Anthropic engineering essay,
  captured 2026-07-09.
