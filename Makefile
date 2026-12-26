.PHONY: dev test

dev:
	@if [ -f package.json ]; then pnpm dev; else echo "No package.json yet: nothing to run"; fi

test:
	@if [ -f package.json ]; then pnpm test; else echo "No package.json yet: nothing to test"; fi
