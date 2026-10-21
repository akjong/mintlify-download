# Justfile for docs-download

help:
    @echo "Available commands:"
    @just --list --unsorted

install:
    uv sync

dev-install:
    uv sync --group dev

lint:
    uv run ruff check .

lint-fix:
    uv run ruff check --fix .

format:
    uv run ruff format .

check:
    uv run ruff check . && uv run ruff format --check .

test:
    @echo "no test suite yet: add tests under tests/ and update this recipe"

clean:
    rm -rf dist/
    rm -rf *.egg-info/
    find . -type d -name __pycache__ -exec rm -rf {} +
    find . -type f -name "*.pyc" -delete

run:
    uv run mintlify-download --help

# Default recipe to display help
default:
  @just --list

# Build the package
build:
  uv build

# Sync all dependencies
sync:
  uv sync --all-groups

# Check for Chinese characters
check-cn:
  rg --line-number --column "\p{Han}"

# Full CI check
ci: lint test build

# Install all required development tools
setup:
  uv sync --all-groups
  cargo install typos-cli

# Lock dependencies
lock:
  uv lock

# Update all dependencies
update:
  uv lock --upgrade
