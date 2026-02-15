---
name: tailnet-hardening
description: Tailnet-only exposure hardening for API and control surfaces.
metadata:
  short-description: Enforce network isolation and verify access controls.
tags:
  - tailscale
  - network
  - security
---

# Tailnet Hardening

## Overview

Use this skill to enforce and verify that services are reachable only from trusted tailnet clients.

## Instructions

1. Validate bind interfaces and listener IPs.
2. Validate reverse-proxy ACL behavior (200 tailnet / 403 non-tailnet).
3. Validate management auth and secret handling.
4. Validate host firewall allow/deny rules.
5. Produce a pass/fail report with remediation steps.
