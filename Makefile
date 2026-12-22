.DEFAULT_GOAL := help

SHELL := /usr/bin/env bash
SHELL_SCRIPTS := install.sh config/gnome/keybindings.sh
BASH_CONFIGS := config/bash/.bashrc config/bash/.bash_aliases config/bash/.profile

.PHONY: help install packages keyd gnome lint fmt test-docker

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1;36m%-14s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Link dotfiles into ~ (no sudo)
	./install.sh

packages: ## Install apt packages and link dotfiles (sudo)
	./install.sh --packages

keyd: ## Install /etc/keyd/default.conf and enable keyd service (sudo)
	sudo install -Dm644 config/keyd/default.conf /etc/keyd/default.conf
	sudo systemctl enable keyd
	sudo systemctl restart keyd

gnome: ## Apply keyboard-only GNOME workspace & window shortcuts
	./config/gnome/keybindings.sh

lint: ## Run bash -n and shellcheck on scripts and shell configs
	bash -n $(SHELL_SCRIPTS) $(BASH_CONFIGS)
	shellcheck -x $(SHELL_SCRIPTS)

fmt: ## Format shell scripts in place with shfmt
	shfmt -i 4 -w $(SHELL_SCRIPTS)

test-docker: ## Test install.sh --packages in a clean debian:trixie container
	docker run --rm -it -v "$(CURDIR):/root/dot-files:ro" debian:trixie \
		bash -c '/root/dot-files/install.sh --packages && exec bash -l'
