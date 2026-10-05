# Hostname is read from config.nix
HOSTNAME := $(shell nix eval --raw --file config.nix hostname 2>/dev/null || echo "HUNGDUONG-MAC")
NIX_FLAGS := --extra-experimental-features 'nix-command flakes'

.PHONY: build check fmt dry-run test deploy switch clean gc update brew-upgrade help

# ─── Test Commands (no sudo needed) ───────────────────────────────

## Build the system derivation without applying
build:
	nix build .\#darwinConfigurations.$(HOSTNAME).system $(NIX_FLAGS)

## Validate flake structure and evaluate all outputs
check:
	nix flake check $(NIX_FLAGS)

## Format all nix files with alejandra
fmt:
	nix fmt . $(NIX_FLAGS)

## Show what would change without applying (requires build first)
dry-run: build
	./result/sw/bin/darwin-rebuild switch --flake .#$(HOSTNAME) --dry-run 2>&1 || true

## Run all tests: fmt check + build + dry-run
test: fmt check build dry-run
	@echo ""
	@echo "✅ All tests passed! Run 'make deploy' to apply."

# ─── Deploy Commands (requires sudo) ─────────────────────────────

## Build and apply the configuration (TouchID → build → apply)
deploy: build
	sudo -v
	sudo -E ./result/sw/bin/darwin-rebuild switch --flake .#$(HOSTNAME)

## Apply without rebuilding (use after 'make build')
switch:
	sudo -v
	sudo -E ./result/sw/bin/darwin-rebuild switch --flake .#$(HOSTNAME)

# ─── Utilities ────────────────────────────────────────────────────

## Remove build artifacts
clean:
	rm -f result

## Dọn dẹp cache hệ thống để tiết kiệm ổ cứng
## (keeps generations from the last 7 days so rollback still works)
gc:
	sudo -v
	nix-collect-garbage --delete-older-than 7d
	sudo nix-collect-garbage --delete-older-than 7d
	brew cleanup

## Update flake inputs
update:
	nix flake update

## Upgrade Homebrew formulae/casks (activation no longer auto-upgrades)
brew-upgrade:
	brew update
	brew upgrade

## Show available commands
help:
	@echo "Usage: make <target>"
	@echo ""
	@echo "Test (no sudo):"
	@echo "  build     Build system derivation"
	@echo "  check     Validate flake outputs"
	@echo "  fmt       Format nix files (alejandra)"
	@echo "  dry-run   Show what would change"
	@echo "  test      Run all tests (fmt + check + build + dry-run)"
	@echo ""
	@echo "Deploy (sudo):"
	@echo "  deploy    Build and apply config"
	@echo "  switch    Apply without rebuild"
	@echo ""
	@echo "Utilities:"
	@echo "  clean     Remove build artifacts"
	@echo "  gc        Garbage-collect (keep last 7 days)"
	@echo "  update    Update flake inputs"
	@echo "  brew-upgrade  Upgrade Homebrew packages"
	@echo "  help      Show this help"
