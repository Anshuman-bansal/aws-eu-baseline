SHELL := /usr/bin/env bash
.SHELLFLAGS := -eu -o pipefail -c

TF       ?= terraform
TG       ?= terragrunt
TFLINT   ?= tflint
YAMLLINT ?= yamllint

MODULES := $(wildcard modules/*)

.PHONY: help fmt fmt-check validate lint test hcl-validate yamllint check plan clean

help: ## List targets
	@echo "Targets: fmt fmt-check validate lint test hcl-validate yamllint check plan clean"

# --- checks, no AWS credentials needed ---------------------------------------

fmt: ## Format Terraform and Terragrunt files
	$(TF) fmt -recursive
	$(TG) hcl fmt --working-dir live

fmt-check: ## Fail if anything is not formatted
	$(TF) fmt -check -recursive
	$(TG) hcl fmt --check --working-dir live

validate: ## terraform validate for bootstrap and every module
	@for d in bootstrap $(MODULES); do \
		echo "==> $$d"; \
		$(TF) -chdir=$$d init -backend=false -input=false >/dev/null; \
		$(TF) -chdir=$$d validate; \
	done

lint: ## tflint across the repo
	$(TFLINT) --init
	$(TFLINT) --recursive --config "$(CURDIR)/.tflint.hcl"

test: ## terraform test in every module (mock provider, no AWS calls)
	@for d in $(MODULES); do \
		echo "==> $$d"; \
		$(TF) -chdir=$$d init -backend=false -input=false >/dev/null; \
		$(TF) -chdir=$$d test; \
	done

hcl-validate: ## Parse every Terragrunt unit (dependencies use mock outputs)
	$(TG) hcl validate --working-dir live

yamllint: ## Lint workflow and config YAML
	$(YAMLLINT) -s .

check: fmt-check validate lint test hcl-validate yamllint ## Everything CI runs

# --- needs credentials for the account ----------------------------------------

plan: ## terragrunt plan for every unit in live/prod
	$(TG) run --all --working-dir live/prod -- plan

clean: ## Remove local caches
	find . -type d \( -name .terraform -o -name .terragrunt-cache \) -prune -exec rm -rf {} +
