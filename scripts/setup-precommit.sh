#!/bin/bash
# Setup pre-commit hooks with the tool versions locked in uv.lock

set -e

cd "$(dirname "$0")/.."

echo "Synchronizing the environment from uv.lock..."
uv sync --locked

echo "Installing pre-commit hooks..."
uv run --frozen pre-commit install

echo "✓ Pre-commit setup complete!"
