# Unified Playbook

Run from `infra/ansible`:

```bash
ansible-galaxy collection install -r requirements.yml
cp group_vars/all.yml.example group_vars/all.yml
ansible-playbook playbooks/site.yml
```

Secrets should come from environment variables or ansible-vault.

Required vars:
- `gitlab_namespace`
- `gitlab_repo`
- `CLOUDFLARE_API_TOKEN` (for DNS automation)
