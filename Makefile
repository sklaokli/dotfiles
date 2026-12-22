.DEFAULT_GOAL := help

SHELL := /usr/bin/env bash
DT := ./dt/dt
SHELL_SCRIPTS := install.sh dt/dt $(wildcard dt/lib/*) $(shell find dt/cmd -type f | LC_ALL=C sort)
BASH_CONFIGS := config/bash/.bashrc config/bash/.bash_aliases config/bash/.profile

.PHONY: help install packages health lint fmt sync sync-dry test-docker

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1;36m%-14s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Link dotfiles and dt into ~ (no sudo)
	./install.sh

packages: ## Install apt packages and link dotfiles (sudo)
	./install.sh --packages

health: ## Validate syntax, ShellCheck, permissions, conventions, and symlinks
	$(DT) dot health

lint: ## Run bash -n and shellcheck on all scripts
	bash -n $(SHELL_SCRIPTS) $(BASH_CONFIGS)
	shellcheck -x -P SCRIPTDIR $(SHELL_SCRIPTS)

fmt: ## Format shell scripts in place with shfmt
	shfmt -i 4 -w $(SHELL_SCRIPTS)

sync: ## Sync config/apt/packages.txt with installed apt packages
	$(DT) dot sync

sync-dry: ## Preview config/apt/packages.txt sync without modifying it
	$(DT) dot sync --dry-run

test-docker: ## Test install.sh --packages in a clean debian:trixie container
	docker run --rm -it -v "$(CURDIR):/root/dotfiles:ro" debian:trixie \
		bash -c '/root/dotfiles/install.sh --packages && exec bash -l'
