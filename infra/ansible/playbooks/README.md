# Unified Playbook

Run from `infra/ansible`:

```bash
ansible-galaxy collection install -r requirements.yml
cp group_vars/all.yml.example group_vars/all.yml
ansible-playbook playbooks/site.yml
```

Deploy edge origin (remote host):
```bash
cp inventory/origin.example.yml inventory/origin.yml
ORIGIN_YOLO_MGMT_KEY='pizdariki' ansible-playbook -i inventory/origin.yml playbooks/deploy-origin-edge.yml
```

Optional env for autonomous release sync on origin (`yolo.zed.md`):
- `R2_ENDPOINT`
- `R2_BUCKET`
- `R2_PREFIX` (default `yolo/`)
- `R2_ACCESS_KEY_ID`
- `R2_SECRET_ACCESS_KEY`
- `ORIGIN_RELEASE_SYNC_ENABLED` (default `true`)
- `ORIGIN_RELEASE_SYNC_INTERVAL_MINUTES` (default `5`)
- `ORIGIN_GITHUB_TOKEN` (for private repo fallback sync from GitHub releases)
- `ORIGIN_GITHUB_SYNC_INTERVAL_MINUTES` (fallback cadence, default `10`)

Secrets should come from environment variables or ansible-vault.

Required vars:
- `gitlab_namespace`
- `gitlab_repo`
- `CLOUDFLARE_API_TOKEN` (for DNS automation)
