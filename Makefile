.PHONY: ansible-install ansible-run branding-report \
	dev-prepare-yoloapi dev-prepare-control \
	dev-up dev-down dev-status dev-open doctor \
	dev-launchd-install dev-launchd-uninstall dev-launchd-status dev-launchd-open \
	dns-up dns-status edge-deploy

YOLOAPI_PID := /tmp/zed-yoloapi.pid
CONTROL_PID := /tmp/zed-control.pid
YOLOAPI_LOG := /tmp/zed-yoloapi.log
CONTROL_LOG := /tmp/zed-control.log
REPO_ROOT := $(abspath $(CURDIR))
YOLOAPI_HOST ?= 127.0.0.1
YOLOAPI_PORT ?= 8317
CONTROL_HOST ?= 127.0.0.1
CONTROL_PORT ?= 5173
YOLO_MGMT_KEY ?= pizdariki
YOLO_API_KEY ?= dev-api-key
DOMAIN_LIST ?= yolo.zed.md api.zed.md control.zed.md counter.zed.md
LAUNCHD_DIR := $(HOME)/Library/LaunchAgents
YOLOAPI_LABEL := zed.md.yoloapi
CONTROL_LABEL := zed.md.control
YOLOAPI_PLIST := $(LAUNCHD_DIR)/$(YOLOAPI_LABEL).plist
CONTROL_PLIST := $(LAUNCHD_DIR)/$(CONTROL_LABEL).plist

ansible-install:
	cd infra/ansible && ansible-galaxy collection install -r requirements.yml

ansible-run:
	cd infra/ansible && ansible-playbook playbooks/site.yml

branding-report:
	bash infra/ansible/scripts/branding_scan.sh "$$(pwd)" "$$(pwd)/infra/reports/branding"

dev-prepare-yoloapi:
	@cd apps/yoloapi && { test -f config.yaml || cp config.example.yaml config.yaml; } && { test -x yoloapi || go build -o yoloapi ./cmd/server; } && perl -0pi -e 's/^host:\s*\"[^\"]*\"/host: \"$(YOLOAPI_HOST)\"/m; s/^port:\s*\d+/port: $(YOLOAPI_PORT)/m; s/^\s{2}secret-key:\s*\"[^\"]*\"/  secret-key: \"$(YOLO_MGMT_KEY)\"/m; s/^api-keys:\n(?:\s{2}-\s*\"[^\"]*\"\n)+/api-keys:\n  - \"$(YOLO_API_KEY)\"\n/m' config.yaml

dev-prepare-control:
	@cd apps/control && { test -d node_modules || npm ci; } && npm run build

dev-up: dev-down dev-prepare-yoloapi
	@echo "[dev-up] starting yoloapi on $(YOLOAPI_HOST):$(YOLOAPI_PORT)"
	@nohup sh -c 'cd "$$(pwd)/apps/yoloapi" && ./yoloapi' > "$(YOLOAPI_LOG)" 2>&1 & echo $$! > "$(YOLOAPI_PID)"
	@sleep 1
	@echo "[dev-up] starting control on $(CONTROL_HOST):$(CONTROL_PORT)"
	@cd apps/control && { test -d node_modules || npm ci; }
	@nohup sh -c 'cd "$$(pwd)/apps/control" && npm run dev -- --host $(CONTROL_HOST) --port $(CONTROL_PORT)' > "$(CONTROL_LOG)" 2>&1 & echo $$! > "$(CONTROL_PID)"
	@sleep 1
	@$(MAKE) dev-status

dev-down:
	@echo "[dev-down] stopping local services"
	@launchctl bootout "gui/$$(id -u)/$(YOLOAPI_LABEL)" 2>/dev/null || true
	@launchctl bootout "gui/$$(id -u)/$(CONTROL_LABEL)" 2>/dev/null || true
	@if test -f "$(CONTROL_PID)"; then kill "$$(cat "$(CONTROL_PID)")" 2>/dev/null || true; rm -f "$(CONTROL_PID)"; fi
	@if test -f "$(YOLOAPI_PID)"; then kill "$$(cat "$(YOLOAPI_PID)")" 2>/dev/null || true; rm -f "$(YOLOAPI_PID)"; fi
	@pkill -f 'node .*/apps/control/node_modules/.bin/vite --host $(CONTROL_HOST) --port $(CONTROL_PORT)' 2>/dev/null || true
	@pkill -f '/apps/yoloapi/yoloapi' 2>/dev/null || true

dev-status:
	@echo "[dev-status] listeners"
	@lsof -nP -iTCP:$(CONTROL_PORT) -sTCP:LISTEN || true
	@lsof -nP -iTCP:$(YOLOAPI_PORT) -sTCP:LISTEN || true
	@echo "[dev-status] urls"
	@echo "  control: http://$(CONTROL_HOST):$(CONTROL_PORT)"
	@echo "  yoloapi: http://$(YOLOAPI_HOST):$(YOLOAPI_PORT)"

dev-open:
	@open "http://$(CONTROL_HOST):$(CONTROL_PORT)" || true
	@open "http://$(YOLOAPI_HOST):$(YOLOAPI_PORT)" || true

dev-launchd-install: dev-down dev-prepare-yoloapi dev-prepare-control
	@echo "[dev-launchd-install] installing launchd agents"
	@mkdir -p "$(LAUNCHD_DIR)"
	@printf '%s\n' \
		'<?xml version="1.0" encoding="UTF-8"?>' \
		'<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
		'<plist version="1.0">' \
		'<dict>' \
		'  <key>Label</key>' \
		'  <string>$(YOLOAPI_LABEL)</string>' \
		'  <key>ProgramArguments</key>' \
		'  <array>' \
		'    <string>$(REPO_ROOT)/apps/yoloapi/yoloapi</string>' \
		'  </array>' \
		'  <key>WorkingDirectory</key>' \
		'  <string>$(REPO_ROOT)/apps/yoloapi</string>' \
		'  <key>StandardOutPath</key>' \
		'  <string>/tmp/zed-yoloapi.launchd.out.log</string>' \
		'  <key>StandardErrorPath</key>' \
		'  <string>/tmp/zed-yoloapi.launchd.err.log</string>' \
		'  <key>RunAtLoad</key>' \
		'  <true/>' \
		'  <key>KeepAlive</key>' \
		'  <true/>' \
		'  <key>EnvironmentVariables</key>' \
		'  <dict>' \
		'    <key>PATH</key>' \
		'    <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>' \
		'  </dict>' \
		'</dict>' \
		'</plist>' > "$(YOLOAPI_PLIST)"
	@printf '%s\n' \
		'<?xml version="1.0" encoding="UTF-8"?>' \
		'<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
		'<plist version="1.0">' \
		'<dict>' \
		'  <key>Label</key>' \
		'  <string>$(CONTROL_LABEL)</string>' \
		'  <key>ProgramArguments</key>' \
		'  <array>' \
		'    <string>/bin/zsh</string>' \
		'    <string>-lc</string>' \
		'    <string>cd "$(REPO_ROOT)/apps/control" && npm run preview -- --host $(CONTROL_HOST) --port $(CONTROL_PORT)</string>' \
		'  </array>' \
		'  <key>WorkingDirectory</key>' \
		'  <string>$(REPO_ROOT)/apps/control</string>' \
		'  <key>StandardOutPath</key>' \
		'  <string>/tmp/zed-control.launchd.out.log</string>' \
		'  <key>StandardErrorPath</key>' \
		'  <string>/tmp/zed-control.launchd.err.log</string>' \
		'  <key>RunAtLoad</key>' \
		'  <true/>' \
		'  <key>KeepAlive</key>' \
		'  <true/>' \
		'  <key>EnvironmentVariables</key>' \
		'  <dict>' \
		'    <key>PATH</key>' \
		'    <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>' \
		'  </dict>' \
		'</dict>' \
		'</plist>' > "$(CONTROL_PLIST)"
	@launchctl bootout "gui/$$(id -u)/$(YOLOAPI_LABEL)" 2>/dev/null || true
	@launchctl bootout "gui/$$(id -u)/$(CONTROL_LABEL)" 2>/dev/null || true
	@launchctl bootstrap "gui/$$(id -u)" "$(YOLOAPI_PLIST)"
	@launchctl bootstrap "gui/$$(id -u)" "$(CONTROL_PLIST)"
	@launchctl kickstart -k "gui/$$(id -u)/$(YOLOAPI_LABEL)"
	@launchctl kickstart -k "gui/$$(id -u)/$(CONTROL_LABEL)"
	@sleep 2
	@$(MAKE) dev-launchd-status

dev-launchd-uninstall:
	@echo "[dev-launchd-uninstall] removing launchd agents"
	@launchctl bootout "gui/$$(id -u)/$(YOLOAPI_LABEL)" 2>/dev/null || true
	@launchctl bootout "gui/$$(id -u)/$(CONTROL_LABEL)" 2>/dev/null || true
	@rm -f "$(YOLOAPI_PLIST)" "$(CONTROL_PLIST)"

dev-launchd-status:
	@echo "[dev-launchd-status] launchd services"
	@launchctl print "gui/$$(id -u)/$(YOLOAPI_LABEL)" 2>/dev/null | rg -n "state =|pid =|last exit code =" || echo "  $(YOLOAPI_LABEL): not loaded"
	@launchctl print "gui/$$(id -u)/$(CONTROL_LABEL)" 2>/dev/null | rg -n "state =|pid =|last exit code =" || echo "  $(CONTROL_LABEL): not loaded"
	@$(MAKE) dev-status

dev-launchd-open:
	@$(MAKE) dev-open

doctor:
	@echo "[doctor] toolchain"
	@go version
	@node -v
	@npm -v
	@swift --version
	@xcodebuild -version
	@echo "[doctor] listeners"
	@$(MAKE) dev-status
	@echo "[doctor] http checks"
	@curl -fsS --retry 10 --retry-delay 1 --retry-connrefused "http://$(CONTROL_HOST):$(CONTROL_PORT)/" >/dev/null && echo "  control: ok" || (echo "  control: failed"; exit 1)
	@curl -fsS --retry 10 --retry-delay 1 --retry-connrefused "http://$(YOLOAPI_HOST):$(YOLOAPI_PORT)/" >/dev/null && echo "  yoloapi: ok" || (echo "  yoloapi: failed"; exit 1)
	@curl -fsS --retry 10 --retry-delay 1 --retry-connrefused -H "Authorization: Bearer $(YOLO_MGMT_KEY)" "http://$(YOLOAPI_HOST):$(YOLOAPI_PORT)/v0/management/config" >/dev/null && echo "  management: ok" || (echo "  management: failed (check YOLO_MGMT_KEY)"; exit 1)

dns-up:
	@if [ -z "$$CLOUDFLARE_ZONE_ID" ] || [ -z "$$CLOUDFLARE_API_TOKEN" ]; then \
		echo "[dns-up] missing env vars"; \
		echo "  export CLOUDFLARE_ZONE_ID='...'" ; \
		echo "  export CLOUDFLARE_API_TOKEN='...'" ; \
		exit 1; \
	fi
	@cd infra/ansible && ansible-playbook playbooks/setup-dns.yml -c local

dns-status:
	@for d in $(DOMAIN_LIST); do \
		echo "=== $$d ==="; \
		echo "A: $$(dig +short A $$d | tr '\n' ' ' | sed 's/ *$$//')"; \
		echo "AAAA: $$(dig +short AAAA $$d | tr '\n' ' ' | sed 's/ *$$//')"; \
		echo "CNAME: $$(dig +short CNAME $$d | tr '\n' ' ' | sed 's/ *$$//')"; \
		echo; \
	done

edge-deploy:
	@if [ ! -f infra/ansible/inventory/origin.yml ]; then \
		echo "missing infra/ansible/inventory/origin.yml (copy from origin.example.yml)"; \
		exit 1; \
	fi
	@cd infra/ansible && ansible-playbook -i inventory/origin.yml playbooks/deploy-origin-edge.yml
	@for d in $(DOMAIN_LIST); do \
		echo "=== https://$$d ==="; \
		curl -sSIL --max-time 10 https://$$d | sed -n '1,8p' || true; \
		echo; \
	done
