---
id: release-checklist
name: release-checklist
description: "Generate a release readiness checklist with risk gates."
argument-hint: "target version or branch"
tags: ["release", "ops", "checklist"]
targets:
  codex: true
  claude: true
  gemini: true
---
Produce a release checklist with go/no-go gates.

Include:
1. Build and test gates.
2. Artifact validation (checksums/signatures).
3. Runtime smoke tests.
4. Rollback plan.
5. Post-release monitoring and alerts.
