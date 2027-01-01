.DEFAULT_GOAL := help

SHELL := /usr/bin/env bash
SHELL_SCRIPTS := install.sh config/apps/install.sh config/gnome/setup.sh config/ufw/setup.sh
BASH_CONFIGS := config/bash/.bashrc config/bash/.bash_aliases config/bash/.profile

.PHONY: help install minimal full apps keyd gnome ufw lint fmt test-docker

help: ## Show available targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1;36m%-14s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Link all dotfiles into ~ (no sudo)
	./install.sh --full

minimal: ## Install CLI apt packages and link minimal dotfiles (sudo)
	./install.sh --minimal --packages

full: ## Install CLI + desktop apt packages and link all dotfiles (sudo)
	./install.sh --full --packages

apps: ## Install optional non-apt desktop apps (VS Code, LocalSend, Obsidian, Clipboard Indicator)
	./config/apps/install.sh

keyd: ## Install /etc/keyd/default.conf and enable keyd service (sudo)
	sudo install -Dm644 config/keyd/default.conf /etc/keyd/default.conf
	sudo systemctl enable keyd
	sudo systemctl restart keyd

gnome: ## Apply keyboard-only GNOME desktop & workspace setup
	./config/gnome/setup.sh

ufw: ## Apply baseline UFW firewall rules and enable service (sudo)
	./config/ufw/setup.sh

lint: ## Run bash -n, shellcheck, and XML check on scripts and configs
	bash -n $(SHELL_SCRIPTS) $(BASH_CONFIGS)
	shellcheck -x $(SHELL_SCRIPTS)
	python3 -c "import xml.etree.ElementTree as ET; ET.parse('config/fontconfig/65-thai.conf')"

fmt: ## Format shell scripts in place with shfmt
	shfmt -i 4 -w $(SHELL_SCRIPTS)

test-docker: ## Test install.sh --minimal --packages in a clean debian:trixie container
	docker run --rm -it -v "$(CURDIR):/root/dotfiles:ro" debian:trixie \
		bash -c '/root/dotfiles/install.sh --minimal --packages && exec bash -l'
