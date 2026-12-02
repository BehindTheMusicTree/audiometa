# Virtual Environment

**ALWAYS activate the project's virtual environment before running any Python commands, git commits, or development tasks.**

## Why This Matters

- `uv sync` creates `.venv` with the versions locked in `uv.lock`; the Python pre-commit hooks run through `uv run --frozen`
- Without an activated virtual environment, commands typed directly may use system-installed versions with incorrect Python interpreters or missing dependencies
- This can cause pre-commit hooks to fail (e.g., mypy failing due to missing Python 3.12 interpreter)

## Virtual Environment Location

The project uses `.venv` as the primary virtual environment:

```bash
source .venv/bin/activate
```

## When to Activate

**Always activate the virtual environment before:**

- Running git commits (pre-commit hooks need the correct environment)
- Running tests (`pytest`)
- Running linting/formatting tools (`ruff`, `mypy`)
- Installing dependencies (`uv sync`)
- Running any Python scripts or commands

## Checking Your Environment

Before running commands, verify you're in the virtual environment:

```bash
# Check if virtual environment is activated
echo $VIRTUAL_ENV
# Should show: /path/to/audiometa-python/.venv

# Check Python location
which python3
# Should show: /path/to/audiometa-python/.venv/bin/python3
```

## Pre-commit Hooks and Virtual Environments

The Python hooks run `uv run --frozen`, which uses:

- The project's `.venv`
- The tool versions locked in `uv.lock`
- A Python interpreter matching `requires-python`

**If pre-commit hooks fail with Python interpreter errors, check that:**

1. `uv sync` succeeds
2. The correct Python version is available (`uv run python --version`)

## Example Workflow

```bash
# 1. Navigate to project directory
cd /path/to/audiometa-python

# 2. Activate virtual environment
source .venv/bin/activate

# 3. Verify environment
which python3  # Should point to .venv/bin/python3

# 4. Run your commands
git commit -m "your message"
pytest
ruff check .
```

## Troubleshooting

**Problem**: Pre-commit hooks fail with "Executable not found" or "bad interpreter" errors

**Solution**:

1. Synchronize the environment: `uv sync`
2. Activate it: `source .venv/bin/activate`
3. Re-run the command

**Problem**: Different Python version than expected

**Solution**:

1. Check which Python is active: `which python3 && python3 --version`
2. If wrong, activate the correct virtual environment
3. If virtual environment doesn't exist, create it: `uv sync && source .venv/bin/activate`
