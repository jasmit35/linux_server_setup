################################################################################
#  Makefile for linux_server_setup
#
include Makefile_hosts

PHONEY = *

#-------------------------------------------------------------------------------

my_ansible: ## Run all Ansible playbooks and roles for the specified hosts
	ansible-playbook ansible/playbooks/my_ansible.yaml -e HOSTS=${hosts}

#-------------------------------------------------------------------------------

firewall_user: ## Run ...
	ansible ${hosts} -m include_role -a name=ansible/roles/firewall_user 

#-------------------------------------------------------------------------------

remove_container: ## Remove the encrypted container (USE WITH GREAT CAUTION!!!)
	@echo "🚀 Removing the encrypted container..." 
	ansible-playbook playbooks/remove_encrypted_container.yaml -e HOSTS=meraki --ask-become-pass

#-------------------------------------------------------------------------------

encrypt_device: ## Encrypt a device
	@echo "🚀 Encrypting the device..." 
	ansible-playbook playbooks/encrypt_a_device.yaml -e HOSTS=meraki --ask-become-pass

#-------------------------------------------------------------------------------

build_usb_key: ## Store the encryption key on a usb 
	@echo "🚀 Adding the key to the usb device..." 
	ansible-playbook playbooks/encrypt_build_usb_key.yaml -e HOSTS=${hosts} --ask-become-pass

#-------------------------------------------------------------------------------

create_shared_storage: ## Create shared storage
	sudo ansible-playbook playbooks/create_shared_storage.yaml -e HOSTS=${hosts}

#-------------------------------------------------------------------------------

remove_shared_storage: ## Remove shared storage
	sudo ansible-playbook playbooks/remove_shared_storage.yaml -e HOSTS=${hosts}

#-------------------------------------------------------------------------------

linus_server_setup: ## Set up /etc/hosts and the NFS link to the shared storage on Synology
	sudo ansible-playbook playbooks/linux_server_setup.yaml -e HOSTS=${hosts}

#-------------------------------------------------------------------------------

network_config: ## Set up /etc/hosts 
	sudo ansible-playbook playbooks/network_config.yaml -e HOSTS=${hosts}

#-------------------------------------------------------------------------------

nfs_client: ## Set up NFS 
	sudo ansible-playbook playbooks/nfs_client.yaml -e HOSTS=${hosts}

#-------------------------------------------------------------------------------

.PHONY: generate_docs
generate_docs: ## Use the Markdown to generate the HTML and PDF documentation
	@echo "🚀 Generating documentation..."
	pandoc --toc=true -o '/Volumes/SharedSpace/project docs/Computer Server Projects/linux_server_setup/users_guide.pdf' '../docs/users_guide.md'
	pandoc -o '/Volumes/SharedSpace/project docs/Computer Server Projects/linux_server_setup/users_guide.html' '../docs/users_guide.md'
	pandoc --toc=true -o '/Volumes/SharedSpace/project docs/Computer Server Projects/linux_server_setup/system_guide.pdf' '../docs/system_guide.md'
	pandoc -o '/Volumes/SharedSpace/project docs/Computer Server Projects/linux_server_setup/system_guide.html' '../docs/system_guide.md'
	pandoc --toc=true -o '/Volumes/SharedSpace/project docs/Computer Server Projects/linux_server_setup/bugs_and_enhancements.pdf' '../docs/bugs_and_enhancements.md'
	pandoc -o '/Volumes/SharedSpace/project docs/Computer Server Projects/linux_server_setup/bugs_and_enhancements.html' '../docs/bugs_and_enhancements.md'


################################################################################

.PHONY: install
install: ## Install the virtual environment and install the pre-commit hooks
	@echo "🚀 Creating virtual environment using uv"
	@uv sync
	@uv run pre-commit install

.PHONY: check
check: ## Run code quality tools.
	@echo "🚀 Checking lock file consistency with 'pyproject.toml'"
	@uv sync --locked
	@echo "🚀 Linting code: Running pre-commit"
	@uv run pre-commit run -a
	@echo "🚀 Static type checking: Running mypy"
	@uv run mypy
	@echo "🚀 Checking for obsolete dependencies: Running deptry"
	@uv run deptry .

.PHONY: test
test: ## Test the code with pytest
	@echo "🚀 Testing code: Running pytest"
	@uv run python -m pytest --cov --cov-config=pyproject.toml --cov-report=xml

.PHONY: publish
publish: # Publish a release to PyPI.
	@echo "🚀 Publishing: Dry run."
	@uvx --from build pyproject-build --installer uv
	@echo "🚀 Publishing."
	@uvx twine upload --repository-url https://upload.pypi.org/legacy/ dist/*

#  .PHONY: build-and-publish
#  build-and-publish: build publish ## Build and publish.

.PHONY: dr-get-ip
dr-get-ip:
	@echo "🚀  Cionnecting to running docker container..."
	@docker inspect --format '{{ .NetworkSettings.IPAddress }}' jasmit/troloadtrans:latest

.PHONY: dr-status
dr-status:
	@echo "🚀  Checking the status of all docker containers..."
	@docker ps --all

.PHONY: dr-push-image
dr-push-image:
	docker push jasmit/troloadtrans:${app_version}

################################################################################

.PHONY: help
help:
	@uv run --no-sync python -c "import re; \
	[[print(f'\033[36m{m[0]:<20}\033[0m {m[1]}') for m in re.findall(r'^([a-zA-Z_-]+):.*?## (.*)$$', open(makefile).read(), re.M)] for makefile in ('$(MAKEFILE_LIST)').strip().split()]"

.DEFAULT_GOAL := help
