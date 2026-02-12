# zed.md Unified Monorepo

This is the unified monorepo for the zed.md project, containing multiple applications and infrastructure automation for managing AI CLI proxy services and session management tools.

**Repository Structure:**
```
.
├── apps/                   # Application source code
│   ├── yoloapi/           # Go-based API proxy server (CLIProxyAPI Plus)
│   ├── control/           # React web UI for API management
│   ├── yolo/              # macOS menu bar app for CLIProxyAPI
│   └── counter/           # macOS desktop app for AI session management
├── infra/                 # Infrastructure and deployment
│   ├── ansible/           # Ansible automation playbooks
│   └── reports/           # Build/test reports
└── Makefile               # Top-level automation
```

---

## Apps Overview

### 1. YoloAPI (`apps/yoloapi/`)

A Go-based API proxy server that provides unified access to multiple AI providers (OpenAI, Anthropic, Google Gemini, GitHub Copilot, Kiro, etc.).

**Technology Stack:**
- **Language:** Go 1.24
- **Module:** `github.com/router-for-me/CLIProxyAPI/v6`
- **Key Dependencies:**
  - `gin-gonic/gin` - HTTP web framework
  - `gorilla/websocket` - WebSocket support
  - `go-git/go-git/v6` - Git operations
  - `jackc/pgx/v5` - PostgreSQL driver
  - `minio/minio-go` - S3-compatible storage
  - `tidwall/gjson/sjson` - JSON manipulation

**Build Commands:**
```bash
# Local build
cd apps/yoloapi
go build -o YoloAPI ./cmd/server/

# Docker build
./docker-build.sh

# Docker Compose deployment
docker compose up -d
```

**Configuration:**
- Main config: `config.yaml` (see `config.example.yaml` for reference)
- Auth files: `~/.cli-proxy-api/`
- Supports multiple provider configurations (Gemini, Codex, Claude, Kiro, etc.)

**Key Features:**
- Multi-provider AI API proxy
- OAuth web authentication
- Rate limiting and token refresh
- WebSocket relay support
- Docker deployment ready

---

### 2. Control (`apps/control/`)

A React + TypeScript single-page web UI for managing and troubleshooting the CLIProxyAPI via its Management API.

**Technology Stack:**
- **Framework:** React 19.2, TypeScript 5.9
- **Build Tool:** Vite 7.2
- **UI Libraries:** Chart.js, CodeMirror, GSAP
- **State Management:** Zustand
- **Routing:** React Router 7
- **Styling:** SCSS

**Build Commands:**
```bash
cd apps/control
npm install
npm run dev          # Development server
npm run build        # Production build (outputs dist/index.html)
npm run lint         # ESLint
npm run format       # Prettier formatting
npm run type-check   # TypeScript check
```

**Key Features:**
- Dashboard with server status and metrics
- Provider configuration (Gemini, Codex, Claude, OpenAI-compatible)
- OAuth flow management
- Log viewing and tailing
- Usage statistics and quota monitoring
- Single-file HTML output (via vite-plugin-singlefile)

---

### 3. Yolo (`apps/yolo/`)

A native macOS menu bar application (SwiftUI) for managing CLIProxyAPI - provides multi-provider OAuth, quota tracking, and CLI tool configuration.

**Technology Stack:**
- **Language:** Swift 6
- **Platform:** macOS 15+
- **Build System:** Xcode project
- **Dependencies:** Sparkle (auto-updater)

**Build Commands:**
```bash
cd apps/yolo
./scripts/build.sh           # Debug build
./scripts/release.sh         # Full release
xcodebuild -project Yolo.xcodeproj -scheme Yolo -configuration Debug build
```

**Key Features:**
- Menu bar integration for quick access
- Multi-provider OAuth (Gemini, Claude, OpenAI, Qwen, etc.)
- Quota monitoring per account
- CLI agent auto-configuration
- Real-time dashboard
- Sparkle auto-updates

---

### 4. Counter (`apps/counter/`)

A macOS SwiftUI desktop application for managing AI coding sessions from Codex, Claude Code, and Gemini CLI.

**Technology Stack:**
- **Language:** Swift 6 (with Swift 5 language mode)
- **Platform:** macOS 13.5+
- **Build System:** SwiftPM + Makefile
- **Dependencies:**
  - Ghostty (GPU-accelerated terminal)
  - MCP Swift SDK

**Build Commands:**
```bash
cd apps/counter
make build           # SwiftPM debug build
make test            # Run tests
make run             # Build and launch
make app VER=1.2.3   # Create Counter.app
make dmg VER=1.2.3   # Create notarized DMG
make notices         # Regenerate THIRD-PARTY-NOTICES.md
```

**Key Features:**
- Multi-source session browsing (Codex, Claude Code, Gemini)
- Project and task organization
- Session search and filtering
- Git Changes review with commit support
- Embedded terminal (non-sandbox builds)
- Resume/New session actions

---

## Infrastructure (`infra/`)

### Ansible Automation (`infra/ansible/`)

Automated rebrand, build, test, and deployment for all apps.

**Prerequisites:**
```bash
cd infra/ansible
ansible-galaxy collection install -r requirements.yml
cp group_vars/all.yml.example group_vars/all.yml
# Edit all.yml with your configuration
```

**Run Playbook:**
```bash
cd infra/ansible
ansible-playbook playbooks/site.yml
```

**Roles:**
- `bootstrap` - Environment setup
- `branding_scan` - Scan for branding/link references
- `rebrand_apply` - Apply rebranding changes
- `build_test` - Run per-app build/test checks
- `deploy_local` - Local runtime deployment
- `dns_cloudflare` - Cloudflare DNS automation
- `verify` - Post-deployment verification

**Reports Generated:**
- `infra/reports/branding/` - Branding scan results
- `infra/reports/tests/` - Test summaries

---

## Root Makefile Commands

```bash
make ansible-install   # Install Ansible collections
make ansible-run       # Run the full Ansible playbook
make branding-report   # Run branding scan script
```

---

## Code Style Guidelines

### Go (yoloapi)
- Follow standard Go formatting (`gofmt`)
- Use meaningful variable names
- Group imports: standard library, third-party, internal
- Add tests for new functionality (`*_test.go` files)

### TypeScript/React (control)
- Use functional components with hooks
- Prefer `const` over `let`
- Use TypeScript strict mode
- Follow ESLint rules (run `npm run lint`)
- Use Prettier for formatting (run `npm run format`)

### Swift (yolo, counter)
- Use Swift 6 concurrency (`async/await`, actors)
- Mark UI classes with `@MainActor @Observable`
- Use SwiftPM for dependencies
- Follow MVVM architecture pattern
- Prefer `guard` over nested `if-let`

---

## Testing Instructions

### YoloAPI
```bash
cd apps/yoloapi
go test ./...
```

### Control
```bash
cd apps/control
npm run type-check
npm run lint
```

### Counter
```bash
cd apps/counter
make test
swift test
```

---

## Deployment

### YoloAPI (Docker)
```bash
cd apps/yoloapi
docker compose pull && docker compose up -d
```

### Control (Bundled)
The Control web UI is bundled with YoloAPI and served at `/management.html`.

### Counter & Yolo (macOS)
- Use `make dmg` to create distributable DMG files
- Notarization required for distribution
- Sparkle framework handles auto-updates (Yolo)

---

## Security Considerations

1. **API Keys:** Store in environment variables or config files outside version control
2. **OAuth Tokens:** Stored in `~/.cli-proxy-api/` or platform-specific keychains
3. **Management API:** Protected by secret key; enable remote access only when necessary
4. **Docker:** Use non-root user in production containers
5. **macOS Apps:** Sandboxing varies by build (Counter has sandboxed and non-sandboxed builds)

---

## Data Locations

### YoloAPI
- Config: `./config.yaml` (or mounted path in Docker)
- Auth files: `~/.cli-proxy-api/` (or `/root/.cli-proxy-api` in Docker)
- Logs: `./logs/` (when `logging-to-file: true`)

### Counter
- Sessions: `~/.codex/sessions`, `~/.claude/projects`, `~/.gemini/tmp`
- Notes: `~/.counter/notes/`
- Projects: `~/.counter/projects/`
- Cache: `~/Library/Caches/Counter/`

---

## Contributing

1. Make minimal, focused changes
2. Follow existing code conventions for each language
3. Update relevant documentation
4. Test thoroughly before submitting
5. Use conventional commit messages where applicable

---

## License References

- **YoloAPI:** MIT License
- **Control:** MIT License
- **Yolo:** MIT License
- **Counter:** Apache License 2.0

See individual app directories for full license texts.
