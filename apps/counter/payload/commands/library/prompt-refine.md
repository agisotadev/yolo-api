---
id: prompt-refine
name: prompt-refine
description: "Refine a prompt for clarity, determinism, and measurable output quality."
argument-hint: "original prompt"
tags: ["prompt", "quality", "determinism"]
targets:
  codex: true
  claude: true
  gemini: true
---
Improve the provided prompt.

Return:
1. Improved prompt.
2. Why each change was made.
3. Optional strict output schema.
4. Failure fallback wording.
5. Suggested evaluation rubric.
