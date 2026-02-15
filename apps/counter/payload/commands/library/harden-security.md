---
id: harden-security
name: harden-security
description: "Security hardening pass for code, configs, and runtime defaults."
argument-hint: "component or threat area"
tags: ["security", "hardening", "threat-model"]
targets:
  codex: true
  claude: true
  gemini: true
---
Perform a security hardening review.

Focus:
1. Trust boundaries and input validation.
2. Secret handling and token exposure risk.
3. AuthN/AuthZ, transport, and logging leakage.
4. Least-privilege defaults.
5. Concrete mitigations with priority and effort.
