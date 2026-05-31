INSTALL_DIR ?= $(HOME)/.local/bin
SCRIPTS      = towebp imgborder

.PHONY: help install uninstall test fixtures clean

## help: Show this help message (default)
help:
	@echo "Usage: make <target>"
	@echo ""
	@sed -n 's/^## //p' $(MAKEFILE_LIST) | column -t -s ':'
	@echo ""

## install: Symlink scripts to ~/.local/bin
install:
	@mkdir -p $(INSTALL_DIR)
	@for s in $(SCRIPTS); do \
		src="$$(pwd)/src/$$s"; \
		dest="$(INSTALL_DIR)/$$s"; \
		chmod +x "$$src"; \
		if [ -L "$$dest" ]; then \
			echo "Updating: $$dest -> $$src"; \
			rm "$$dest"; \
		elif [ -e "$$dest" ]; then \
			echo "Warning: $$dest exists and is not a symlink. Skipping."; \
			continue; \
		else \
			echo "Linking: $$dest -> $$src"; \
		fi; \
		ln -s "$$src" "$$dest"; \
	done
	@if ! echo "$$PATH" | tr ':' '\n' | grep -qx "$(INSTALL_DIR)"; then \
		echo ""; \
		echo "Note: $(INSTALL_DIR) is not in your PATH."; \
		echo "Add this to your shell profile (~/.zshrc, ~/.bashrc, etc.):"; \
		echo ""; \
		echo "  export PATH=\"\$$HOME/.local/bin:\$$PATH\""; \
	fi

## uninstall: Remove symlinks from ~/.local/bin
uninstall:
	@for s in $(SCRIPTS); do \
		dest="$(INSTALL_DIR)/$$s"; \
		if [ -L "$$dest" ]; then \
			rm "$$dest"; \
			echo "Removed: $$dest"; \
		elif [ -e "$$dest" ]; then \
			echo "Skipping: $$dest (not a symlink)"; \
		else \
			echo "Not found: $$dest"; \
		fi; \
	done

## test: Run all tests
test:
	bats tests/test_*.bats

## fixtures: Regenerate test fixture images
fixtures:
	@echo "Generating test fixtures..."
	magick -size 100x80 xc:red tests/fixtures/test.png
	magick -size 200x150 xc:blue tests/fixtures/test2.jpg
	magick -size 80x120 xc:green tests/fixtures/portrait.png
	@echo "Done."

## clean: Remove generated test artifacts
clean:
	rm -f tests/fixtures/*.webp
	@echo "Cleaned."
