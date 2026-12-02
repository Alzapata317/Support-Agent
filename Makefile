.PHONY: install lint format typecheck guards test check

# One-time setup: Python deps (uv) and git hooks.
install:
	uv sync
	uv run pre-commit install

lint:
	uv run ruff check .
	uv run ruff format --check .

# Fix what can be fixed automatically.
format:
	uv run ruff format .
	uv run ruff check --fix .

typecheck:
	uv run mypy backend

guards:
	bash scripts/check_guards.sh

test:
	uv run pytest --cov --cov-report=term-missing

# Everything CI runs. Run this before pushing.
check: lint typecheck guards test
