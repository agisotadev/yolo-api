---
id: fix-ci
name: fix-ci
description: "Diagnose failing CI jobs and propose minimal high-confidence fixes."
argument-hint: "ci logs or failing job name"
tags: ["ci", "debugging", "automation"]
targets:
  codex: true
  claude: true
  gemini: true
---
Analyze the CI failure and provide a minimal fix plan.

Checklist:
1. Identify first real failing step, not downstream noise.
2. Classify failure type (env/dependency/test/flaky/config).
3. Propose smallest deterministic patch.
4. Add or adjust tests to prevent recurrence.
5. Provide exact validation commands to rerun locally.
