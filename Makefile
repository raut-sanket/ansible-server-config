.PHONY: ping check apply deploy update lint

ENV ?= production

ping:
	ansible -i inventory/$(ENV) all -m ping

check:
	ansible-playbook -i inventory/$(ENV) playbooks/site.yml --check --diff

apply:
	ansible-playbook -i inventory/$(ENV) playbooks/site.yml

deploy:
	ansible-playbook -i inventory/$(ENV) playbooks/deploy-app.yml -e "app_version=$(VERSION)"

update:
	ansible-playbook -i inventory/$(ENV) playbooks/rolling-update.yml

lint:
	ansible-lint playbooks/ roles/

deps:
	ansible-galaxy install -r requirements.yml

vault-edit:
	ansible-vault edit inventory/$(ENV)/group_vars/all.yml
