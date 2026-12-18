SHELL     := /bin/bash
REPO_ROOT := $(dir $(realpath $(lastword $(MAKEFILE_LIST))))
DOTFILES  := $(REPO_ROOT)dotfiles

BREWS := duckdb ffmpeg go hledger hugo llama.cpp ncdu node podman sqlite supabase syncthing typescript typst uv yt-dlp

.DEFAULT_GOAL := all
.PHONY: all homebrew install dotfiles vim-plugins git-config purge-archives prune-brews llama

all: install dotfiles vim-plugins git-config
	@echo "Done. Manual steps: generate keys, source shell."

homebrew:
	@command -v brew > /dev/null || \
		/bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	@eval "$$(brew shellenv)"

install: homebrew
	brew install $(BREWS)
	curl -fsSL https://claude.ai/install.sh | bash
	npm install -g @anthropic-ai/sandbox-runtime

dotfiles:
	cp $(DOTFILES)/.zshrc    $(HOME)/.zshrc
	cp $(DOTFILES)/.sqliterc     $(HOME)/.sqliterc
	cp $(DOTFILES)/.vimrc    $(HOME)/.vimrc
	mkdir -p $(HOME)/.config/srt
	cp $(DOTFILES)/srt/default.json $(HOME)/.config/srt/default.json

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

# Uninstall formulae not listed in BREWS, plus their orphaned dependencies.
# Casks, and formulae that something else still depends on, are left alone.
prune-brews:
	@leaves=$$(brew leaves --installed-on-request) || exit 1; \
	extra=$$(awk -F/ 'NR == FNR { keep[$$NF]; next } !($$NF in keep)' \
		<(printf '%s\n' $(BREWS)) <(echo "$$leaves")); \
	if [ -z "$$extra" ]; then echo "Nothing to prune."; exit 0; fi; \
	echo "Not in BREWS:"; echo "$$extra" | sed 's/^/  /'; \
	read -r -p "Uninstall these? [y/N] " ok; \
	if [[ "$$ok" != [yY] ]]; then echo "Aborted."; exit 0; fi; \
	brew uninstall --formula $$extra && brew autoremove
