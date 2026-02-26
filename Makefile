.PHONY: help init plan apply destroy test lint fmt clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

init: ## Initialise Terraform
	cd terraform && terraform init

plan: ## Run Terraform plan
	cd terraform && terraform plan

apply: ## Apply Terraform changes
	cd terraform && terraform apply

destroy: ## Destroy all infrastructure
	cd terraform && terraform destroy

fmt: ## Format Terraform and Python code
	cd terraform && terraform fmt -recursive
	ruff format src/ tests/

lint: ## Lint Python code
	ruff check src/ tests/

test: ## Run unit tests
	pytest tests/ -v

clean: ## Remove build artefacts
	rm -rf terraform/.build terraform/.terraform
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
