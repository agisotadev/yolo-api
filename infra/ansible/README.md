# Unified Rebrand/Build/Deploy (macOS)

## What this does
- Imports/reuses four apps under `apps/`.
- Scans and rewrites branding/link references.
- Runs per-app build/test checks.
- Prepares local runtime deploy for `yoloapi` + `control`.
- Enforces tailnet-only access on `api.zed.md` and `control.zed.md` via Caddy `remote_ip` ACL.
- Generates Caddy routing config for:
  - `counter.zed.md`
  - `yolo.zed.md` (Sparkle feed + release artifacts)
  - `api.zed.md` (headscale CIDR restricted)
  - `control.zed.md`

## Run
```bash
cd infra/ansible
ansible-galaxy collection install -r requirements.yml
cp group_vars/all.yml.example group_vars/all.yml
# Fill github_owner/github_repo and secrets (vault/env)
ansible-playbook playbooks/site.yml
```

Important variables in `group_vars/all.yml`:
- `yoloapi_tailnet_only` (default `true`)
- `headscale_cidr`
- `yoloapi_management_key`
- `yoloapi_api_key`

## Deploy Edge Origin (control.zed.md + api.zed.md + yolo.zed.md release gateway)
```bash
cd infra/ansible
cp inventory/origin.example.yml inventory/origin.yml
# Adjust host/user if needed
ORIGIN_YOLO_MGMT_KEY='pizdariki' ansible-playbook -i inventory/origin.yml playbooks/deploy-origin-edge.yml
```

What this playbook does:
- builds `apps/control` dist locally and uploads it to origin
- cross-compiles Linux `yoloapi` locally and installs it on origin via `systemd`
- configures `yolo.zed.md` to serve release files (`/appcast.xml`, `/yoloapi/latest.json`) and `/latest` redirect
- enables periodic R2 -> origin release sync (cron) when R2 env vars are provided
- falls back to periodic GitHub `releases/latest` sync when R2 settings are missing
- renders `/etc/caddy/Caddyfile` for `control.zed.md`, `api.zed.md`, and `yolo.zed.md`
- reloads Caddy and verifies local origin health checks

## Notes
- If `ansible-playbook` is missing, install Ansible first.
- Cloudflare DNS mutations are skipped if `CLOUDFLARE_API_TOKEN` is not set.
- Build logs/reports are written under `infra/reports/`.
- To sync release artifacts from R2 into local release gateway, set:
  - `R2_ENDPOINT`
  - `R2_BUCKET`
  - `R2_PREFIX` (optional, default `yolo/`)
  - `R2_ACCESS_KEY_ID`
  - `R2_SECRET_ACCESS_KEY`
- To sync private GitHub releases in fallback mode, set:
  - `ORIGIN_GITHUB_TOKEN` (repo read access)
  - `ORIGIN_GITHUB_SYNC_INTERVAL_MINUTES` (optional, default `10`)
