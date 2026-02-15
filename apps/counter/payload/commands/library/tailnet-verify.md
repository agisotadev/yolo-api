---
id: tailnet-verify
name: tailnet-verify
description: "Validate that services are reachable only from tailnet paths."
argument-hint: "domain or service name"
tags: ["network", "tailscale", "verification"]
targets:
  codex: true
  claude: true
  gemini: true
---
Verify tailnet-only exposure.

Checks:
1. Bind interface/IP is tailnet-only.
2. Reverse proxy ACL returns 200 in tailnet, 403 outside.
3. Management endpoints require key and tailnet path.
4. Firewall rules enforce same policy.
5. Provide explicit pass/fail report.
