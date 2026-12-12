SHELL     := /bin/bash
REPO_ROOT := $(dir $(realpath $(lastword $(MAKEFILE_LIST))))
DOTFILES  := $(REPO_ROOT)dotfiles

BREWS := bat duckdb fzf go hledger llama.cpp node podman ripgrep stats sqlite syncthing typescript typst uv

.DEFAULT_GOAL := all
.PHONY: all homebrew install dotfiles vim-plugins git-config purge-archives llama

all: install dotfiles vim-plugins git-config
	@echo "Done. Manual steps: generate keys, source shell."

homebrew:
	@command -v brew > /dev/null || \
		/bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	@eval "$$(brew shellenv)"

install: homebrew
	brew install $(BREWS)
	brew tap supabase/tap
	brew install supabase
	npm install -g @anthropic-ai/claude-code

dotfiles:
	mkdir -p $(HOME)/.config/fish
	cp $(DOTFILES)/.zshrc    $(HOME)/.zshrc
	cp $(DOTFILES)/.sqliterc     $(HOME)/.sqliterc
	cp $(DOTFILES)/.vimrc    $(HOME)/.vimrc

VIM_PACK := $(HOME)/.vim/pack/plugins/start

vim-plugins:
	mkdir -p $(VIM_PACK)
	@if [ -d $(VIM_PACK)/llama.vim ]; then git -C $(VIM_PACK)/llama.vim pull --ff-only; \
	else git clone --depth 1 https://github.com/ggml-org/llama.vim $(VIM_PACK)/llama.vim; fi

# FIM completion server for llama.vim (listens on llama.vim's default endpoint)
llama:
	llama-server -hf ggml-org/Qwen2.5-Coder-0.5B-Q8_0-GGUF \
		--port 8012 -ngl 99 -fa on -ub 1024 -b 1024 \
		--ctx-size 0 --cache-reuse 256

git-config:
	git config --global user.name  "Benjamin Maccini"
	git config --global user.email "benjaminmaccini@gmail.com"

purge-archives:
	uv cache prune
	podman machine init
	podman machine start
	podman system prune --all
	podman machine stop

