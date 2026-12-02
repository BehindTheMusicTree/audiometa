#!/usr/bin/env bash
# Single validation entry point: CI runs this same script.
# Usage: scripts/check.sh [lint|test] (no argument runs both).
set -euo pipefail
target="${1-}"
if [ $# -gt 1 ] || { [ $# -eq 1 ] && [ "$target" != lint ] && [ "$target" != test ]; }; then
  echo 'usage: scripts/check.sh [lint|test]' >&2
  exit 2
fi
cd "$(dirname "$0")/.."
command -v uv >/dev/null || { echo 'uv is required: https://docs.astral.sh/uv/' >&2; exit 1; }
[ -f uv.lock ] || { echo 'uv.lock is missing: run `uv lock` and commit it' >&2; exit 1; }
uv sync --frozen
if [ "$target" != test ]; then
  uv run --frozen python -c 'import pre_commit' || { echo 'check failed: if the error above is ModuleNotFoundError, add pre-commit to [dependency-groups] dev' >&2; exit 1; }
  uv run --frozen python -m pre_commit run --all-files
fi
if [ "$target" != lint ]; then
  # -P keeps the working directory off sys.path, so a broken install is not hidden.
  uv run --frozen python -P -m pytest
fi
