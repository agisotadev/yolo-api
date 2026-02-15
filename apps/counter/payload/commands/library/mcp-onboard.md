---
id: mcp-onboard
name: mcp-onboard
description: "Generate onboarding steps for MCP servers and tool capabilities."
argument-hint: "server list or target workflow"
tags: ["mcp", "tools", "onboarding"]
targets:
  codex: true
  claude: true
  gemini: true
---
Create an MCP onboarding guide.

Must include:
1. Required binaries and env vars.
2. Example server definitions.
3. Capability matrix by provider.
4. Validation commands.
5. Common failure diagnostics.
