---
id: write-tests
name: write-tests
description: "Design and add focused tests for new or risky behavior."
argument-hint: "functionality or file path"
tags: ["testing", "unit", "integration"]
targets:
  codex: true
  claude: true
  gemini: true
---
Write tests with clear intent and regression coverage.

Rules:
1. Cover happy path, edge cases, and failure modes.
2. Keep fixtures minimal and readable.
3. Prefer deterministic assertions.
4. Explain what bug each test prevents.
5. Include command to run only the changed test targets.
