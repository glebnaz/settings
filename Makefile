.PHONY: install link update reinstall help

# Default target — show help
help:
	@echo "dotfiles — available targets:"
	@echo "  make install    Full setup from scratch (idempotent)"
	@echo "  make link       Recreate symlinks only"
	@echo "  make update     Pull repo and upgrade brew packages"
	@echo "  make reinstall  Force reinstall: backup existing configs and rerun install"

# Full setup from scratch (safe to rerun)
install:
	@bash install.sh

# Only recreate symlinks (assumes packages already installed)
link:
	@bash install.sh --link-only

# Pull latest configs and upgrade packages
update:
	@git pull --ff-only
	@brew update && brew upgrade && brew bundle --file=Brewfile
	@echo "Update complete."

# Force a clean reinstall on a machine that already has zsh / dotfiles
reinstall:
	@bash install.sh --force
