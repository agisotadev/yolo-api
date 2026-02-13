.PHONY: ansible-install ansible-run branding-report dev-up dev-down dev-status

YOLOAPI_PID := /tmp/zed-yoloapi.pid
CONTROL_PID := /tmp/zed-control.pid
YOLOAPI_LOG := /tmp/zed-yoloapi.log
CONTROL_LOG := /tmp/zed-control.log

ansible-install:
	cd infra/ansible && ansible-galaxy collection install -r requirements.yml

ansible-run:
	cd infra/ansible && ansible-playbook playbooks/site.yml

branding-report:
	bash infra/ansible/scripts/branding_scan.sh "$$(pwd)" "$$(pwd)/infra/reports/branding"

dev-up: dev-down
	@echo "[dev-up] starting yoloapi on 127.0.0.1:8317"
	@cd apps/yoloapi && { test -f config.yaml || cp config.example.yaml config.yaml; } && { test -x yoloapi || go build -o yoloapi ./cmd/server; }
	@nohup sh -c 'cd "$$(pwd)/apps/yoloapi" && ./yoloapi' > "$(YOLOAPI_LOG)" 2>&1 & echo $$! > "$(YOLOAPI_PID)"
	@sleep 1
	@echo "[dev-up] starting control on 127.0.0.1:5173"
	@cd apps/control && { test -d node_modules || npm ci; }
	@nohup sh -c 'cd "$$(pwd)/apps/control" && npm run dev -- --host 127.0.0.1 --port 5173' > "$(CONTROL_LOG)" 2>&1 & echo $$! > "$(CONTROL_PID)"
	@sleep 1
	@$(MAKE) dev-status

dev-down:
	@echo "[dev-down] stopping local services"
	@if test -f "$(CONTROL_PID)"; then kill "$$(cat "$(CONTROL_PID)")" 2>/dev/null || true; rm -f "$(CONTROL_PID)"; fi
	@if test -f "$(YOLOAPI_PID)"; then kill "$$(cat "$(YOLOAPI_PID)")" 2>/dev/null || true; rm -f "$(YOLOAPI_PID)"; fi

dev-status:
	@echo "[dev-status] listeners"
	@lsof -nP -iTCP:5173 -sTCP:LISTEN || true
	@lsof -nP -iTCP:8317 -sTCP:LISTEN || true
	@echo "[dev-status] urls"
	@echo "  control: http://127.0.0.1:5173"
	@echo "  yoloapi: http://127.0.0.1:8317"
