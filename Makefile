SITE := https://laughing-and-coding.github.io/family-notes/

.PHONY: help build check preview deploy save passphrase share-link status

help: ## List commands
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-12s %s\n", $$1, $$2}'

build: ## Encrypt src/index.html -> dist/index.html
	@zsh scripts/build.sh

check: ## Safety checks (no secrets tracked, nothing readable in dist)
	@zsh scripts/check.sh

preview: build ## Serve the encrypted page at http://127.0.0.1:8765
	@echo "Open http://127.0.0.1:8765 (Ctrl-C to stop)"
	@cd dist && python3 -m http.server 8765 --bind 127.0.0.1

deploy: build ## Build, check, and publish to GitHub Pages (THE one command)
	@zsh scripts/deploy.sh

save: ## Commit tooling changes on main (never src/ or .env)
	@zsh scripts/check.sh
	@git add -A && git status --short && git commit -m "update tooling" || echo "Nothing to commit."
	@git push -q origin main && echo "Pushed main."

passphrase: ## Set or change the family passphrase (hidden input)
	@zsh scripts/set-passphrase.sh

share-link: ## Copy a one-tap login link to the clipboard (acts as the passphrase: family only!)
	@T="$$(mktemp -d)"; L="$$(STATICRYPT_PASSWORD="$$(sed -n 's/^STATICRYPT_PASSWORD=//p' .env)" \
	  npx --yes staticrypt@3.5.4 src/index.html -d "$$T" --config .staticrypt.json --share "$(SITE)" --share-remember 2>/dev/null | grep -o 'https://[^ ]*' | head -1)"; \
	  rm -rf "$$T"; \
	  case "$$L" in *staticrypt_pwd=*) printf '%s' "$$L" | pbcopy; echo "One-tap family link copied to clipboard. Paste it into the family iMessage group.";; \
	  *) echo "Could not generate the link." >&2; exit 1;; esac

status: ## Show what git would publish on main
	@git status --short; git log --oneline -3 2>/dev/null || true
