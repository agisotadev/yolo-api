# zed.md Monorepo Setup Guide

## Overview

This monorepo contains four rebranded applications:

| App | Original | Domain | Description |
|-----|----------|--------|-------------|
| Counter | codmate | counter.zed.md | macOS AI session manager |
| Yolo | quotio | yolo.zed.md | macOS menu bar for API proxy |
| YoloAPI | CLIProxyAPIPlus | api.zed.md | AI API proxy server |
| Control | Cli-Proxy-API-Management-Center | control.zed.md | Web management UI |

## Build Status

| App | Type | Build | Tests |
|-----|------|-------|-------|
| Counter | SwiftPM | ✅ Pass | - |
| Yolo | Xcode | ✅ Pass | - |
| YoloAPI | Go | ✅ Pass | ✅ Pass |
| Control | TypeScript | ✅ Pass | - |

## Quick Start

### 1. Configure GitLab

Edit `infra/ansible/group_vars/all.yml`:

```yaml
gitlab_namespace: "your-namespace"
gitlab_token: "your-gitlab-token"
```

### 2. Push to GitLab

```bash
cd infra/ansible
ansible-playbook playbooks/push-to-gitlab.yml
```

### 3. Configure DNS

Edit `infra/ansible/group_vars/all.yml` with your Cloudflare credentials:

```yaml
cloudflare_api_token: "your-cloudflare-token"
cloudflare_zone_id: "your-zone-id"
```

Run DNS setup:

```bash
ansible-playbook playbooks/setup-dns.yml
```

### 4. Build All Apps

```bash
# Counter (macOS Swift app)
cd apps/counter && make build

# Yolo (macOS Xcode app)
cd apps/yolo && xcodebuild -project Yolo.xcodeproj -scheme Yolo -configuration Debug build

# YoloAPI (Go server)
cd apps/yoloapi && go build -o yoloapi ./cmd/server/

# Control (React web UI)
cd apps/control && npm run build
```

## Directory Structure

```
.
├── apps/
│   ├── counter/          # macOS AI session manager (Swift)
│   ├── yolo/             # macOS menu bar app (SwiftUI)
│   ├── yoloapi/          # API proxy server (Go)
│   └── control/          # Management UI (React/TypeScript)
├── infra/
│   └── ansible/          # Automation playbooks
│       ├── playbooks/
│       ├── roles/
│       └── group_vars/
└── README.md
```

## Headscale-Only API Access

The `api.zed.md` endpoint is configured for headscale-only access:

1. Bind yoloapi to tailscale interface IP
2. Configure Cloudflare Access with headscale JWT validation
3. Or use Caddy/nginx with IP allowlisting for tailnet CIDR

See `infra/ansible/templates/Caddyfile.j2` for example configuration.

## Domain Routing

| Domain | Purpose | Destination |
|--------|---------|-------------|
| counter.zed.md | Source code | GitLab repo path |
| yolo.zed.md | Source code | GitLab repo path |
| api.zed.md | API endpoint | Local yoloapi (headscale only) |
| control.zed.md | Management UI | Local control service |

## Rebranding Notes

All apps have been fully rebranded from their original names:
- CodMate → Counter
- Quotio → Yolo
- CLIProxyAPIPlus → YoloAPI
- Cli-Proxy-API-Management-Center → Control

GitHub references updated to zed.md domains.

## Troubleshooting

### Ghostty Library (Counter)

Counter uses a stub ghostty library for building. For full terminal functionality, build the real library:

```bash
cd apps/counter/ghostty
# See README-LIBRARY.md for instructions
```

### Xcode Build Issues

If Yolo fails to build:
1. Open `apps/yolo/Yolo.xcodeproj` in Xcode
2. Resolve package dependencies (Sparkle)
3. Build with `Cmd+B`

### Go Tests

All tests should pass. If not:

```bash
cd apps/yoloapi
go test ./... -v
```

## Security Notes

- API keys and tokens are stored in `~/.cli-proxy-api/`
- OAuth tokens use platform keychains
- Management API requires secret key
- api.zed.md should be headscale-only
