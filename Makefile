.PHONY: ansible-install ansible-run branding-report

ansible-install:
	cd infra/ansible && ansible-galaxy collection install -r requirements.yml

ansible-run:
	cd infra/ansible && ansible-playbook playbooks/site.yml

branding-report:
	bash infra/ansible/scripts/branding_scan.sh "$$(pwd)" "$$(pwd)/infra/reports/branding"
