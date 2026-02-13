.PHONY: ansible-install ansible-run branding-report dev-up dev-down dev-status dev-open doctor

YOLOAPI_PID := /tmp/zed-yoloapi.pid
CONTROL_PID := /tmp/zed-control.pid
YOLOAPI_LOG := /tmp/zed-yoloapi.log
CONTROL_LOG := /tmp/zed-control.log
YOLOAPI_HOST ?= 127.0.0.1
YOLOAPI_PORT ?= 8317
CONTROL_HOST ?= 127.0.0.1
CONTROL_PORT ?= 5173
YOLO_MGMT_KEY ?= pizdariki
YOLO_API_KEY ?= dev-api-key

ansible-install:
	cd infra/ansible && ansible-galaxy collection install -r requirements.yml

ansible-run:
	cd infra/ansible && ansible-playbook playbooks/site.yml

branding-report:
	bash infra/ansible/scripts/branding_scan.sh "$$(pwd)" "$$(pwd)/infra/reports/branding"

dev-up: dev-down
	@echo "[dev-up] starting yoloapi on $(YOLOAPI_HOST):$(YOLOAPI_PORT)"
	@cd apps/yoloapi && { test -f config.yaml || cp config.example.yaml config.yaml; } && { test -x yoloapi || go build -o yoloapi ./cmd/server; } && perl -0pi -e 's/^host:\s*\"[^\"]*\"/host: \"$(YOLOAPI_HOST)\"/m; s/^port:\s*\d+/port: $(YOLOAPI_PORT)/m; s/^\s{2}secret-key:\s*\"[^\"]*\"/  secret-key: \"$(YOLO_MGMT_KEY)\"/m; s/^api-keys:\n(?:\s{2}-\s*\"[^\"]*\"\n)+/api-keys:\n  - \"$(YOLO_API_KEY)\"\n/m' config.yaml
	@nohup sh -c 'cd "$$(pwd)/apps/yoloapi" && ./yoloapi' > "$(YOLOAPI_LOG)" 2>&1 & echo $$! > "$(YOLOAPI_PID)"
	@sleep 1
	@echo "[dev-up] starting control on $(CONTROL_HOST):$(CONTROL_PORT)"
	@cd apps/control && { test -d node_modules || npm ci; }
	@nohup sh -c 'cd "$$(pwd)/apps/control" && npm run dev -- --host $(CONTROL_HOST) --port $(CONTROL_PORT)' > "$(CONTROL_LOG)" 2>&1 & echo $$! > "$(CONTROL_PID)"
	@sleep 1
	@$(MAKE) dev-status

dev-down:
	@echo "[dev-down] stopping local services"
	@if test -f "$(CONTROL_PID)"; then kill "$$(cat "$(CONTROL_PID)")" 2>/dev/null || true; rm -f "$(CONTROL_PID)"; fi
	@if test -f "$(YOLOAPI_PID)"; then kill "$$(cat "$(YOLOAPI_PID)")" 2>/dev/null || true; rm -f "$(YOLOAPI_PID)"; fi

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
	@curl -fsS "http://$(CONTROL_HOST):$(CONTROL_PORT)/" >/dev/null && echo "  control: ok" || (echo "  control: failed"; exit 1)
	@curl -fsS "http://$(YOLOAPI_HOST):$(YOLOAPI_PORT)/" >/dev/null && echo "  yoloapi: ok" || (echo "  yoloapi: failed"; exit 1)
	@curl -fsS -H "Authorization: Bearer $(YOLO_MGMT_KEY)" "http://$(YOLOAPI_HOST):$(YOLOAPI_PORT)/v0/management/config" >/dev/null && echo "  management: ok" || (echo "  management: failed (check YOLO_MGMT_KEY)"; exit 1)
