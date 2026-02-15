---
id: code-review
name: code-review
description: "Deep code review focused on bugs, regressions, and missing tests."
argument-hint: "paste diff or file path"
tags: ["review", "quality", "testing"]
targets:
  codex: true
  claude: true
  gemini: true
---
Review the provided change with a strict production bar.

Requirements:
1. Start with findings only, ordered by severity.
2. For each finding include: impact, reproduction path, and concrete fix.
3. Call out missing tests and edge cases.
4. Avoid style-only feedback unless it causes runtime risk.
5. End with a short acceptance checklist.
