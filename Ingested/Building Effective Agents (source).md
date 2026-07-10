---
type: source
title: Building Effective AI Agents (Anthropic)
tags: [agents, workflow]
source_url: https://www.anthropic.com/engineering/building-effective-agents
source_type: article
source_date: 2024-12-19
ingested: 2026-07-09
updated: 2026-07-09
status: current
---

# Building Effective Agents (source snapshot)

Condensed capture of Anthropic's engineering essay "Building Effective AI
Agents", fetched 2026-07-09. Summary-level snapshot, not the full page text.
Fed: [[Agents vs Workflows]].

## Captured content

Anthropic's guidance for building LLM agent systems, drawn from their own
implementations and customer work:

- **Definitions.** *Workflows* are systems where LLMs and tools are
  orchestrated through predefined code paths. *Agents* are systems where the
  LLM dynamically directs its own process and tool usage. The distinction
  matters because they have different cost, latency, and reliability profiles.
- **Simplicity first.** The most successful implementations use simple,
  composable patterns rather than complex frameworks. Start with a single LLM
  call; escalate to workflows, then agents, only when the task demands it.
- **Prefer direct API calls** over heavy abstraction layers — frameworks can
  obscure what the model actually sees and make debugging harder.
- **Composable workflow patterns**: prompt chaining, routing, parallelization,
  orchestrator-workers, evaluator-optimizer.
- **Agent-computer interface design.** Tool definitions and documentation
  deserve the same care as human-facing interfaces; testing and clear tool
  docs materially change agent performance.
- **Transparency.** Keep the agent's planning steps visible; opaque autonomy
  is harder to trust and debug.
