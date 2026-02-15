---
id: plan-feature
name: plan-feature
description: "Generate a decision-complete implementation plan for a feature."
argument-hint: "feature request text"
tags: ["planning", "spec", "architecture"]
targets:
  codex: true
  claude: true
  gemini: true
---
Create a decision-complete implementation plan.

Output format:
1. Summary and goals.
2. Public interface/API changes.
3. Data flow and failure modes.
4. Testing matrix (unit/integration/e2e).
5. Rollout and rollback steps.
6. Explicit assumptions/defaults.
