# Pre-commit Hooks

**IMPORTANT**: Run `uv sync` before committing. The Python hooks use `language: system` and run their tools through `uv run --frozen`. See [Virtual Environment](virtual-environment.md) rules for details.

All code must pass pre-commit hooks before committing:

- Tool and system dependency versions match their pins (`uv.lock`, verify-system-dependency-versions)
- CHANGELOG.md section order and format (verify-changelog)
- Basic file checks (pre-commit-hooks: yaml, json, toml, large files, merge conflicts, debug statements, trailing whitespace)
- Shell scripts (shellcheck, fix-shell-trailing-blank-lines)
- Assert statement check (no-assert - will fail if asserts are found in production code)
- Python formatting and linting (ruff-format, ruff - replaces isort, autoflake and flake8)
- Type checking (mypy)
- Docstring and comment formatting of `audiometa/` sources (pydocstringformatter, fix-long-comments)
- Markdown formatting (prettier)
- PowerShell scripts (py-psscriptanalyzer, py-psscriptanalyzer-format)

**Note:** Ruff handles unused imports/variables (replaces autoflake) and most linting rules (replaces flake8). The trailing-whitespace hook automatically removes trailing whitespace without failing. Ruff-format handles code formatting and EOF newlines automatically.

Run `bash scripts/check.sh lint` before committing to ensure all checks pass.

## Tool Version Alignment Pattern

**Critical:** CI and pre-commit hooks must use the exact same tool versions to prevent inconsistencies.

### Best Practice: Single Source of Truth

1. **Pin tool versions in `pyproject.toml`** (not `>=`), then run `uv lock` and commit `uv.lock`:

   ```toml
   [dependency-groups]
   dev = [
       "ruff==0.15.9",     # ✅ Pinned version
       "mypy==1.18.2",     # ✅ Pinned version
   ]
   ```

2. **Use local hooks in `.pre-commit-config.yaml`** that run the locked tools:

   ```yaml
   - repo: local
     hooks:
       - id: ruff-format
         name: ruff format
         entry: uv run --frozen python -m ruff format --force-exclude
         language: system
         files: ^audiometa/.*\.py$
   ```

3. **CI runs the same entry point**:
   ```yaml
   - name: Check
     run: bash scripts/check.sh lint
   ```

### Why This Works

- **Single source of truth**: Versions pinned in `pyproject.toml` and locked in `uv.lock`
- **Automatic alignment**: Both CI and pre-commit use the same locked tools
- **No version drift**: Impossible for environments to diverge
- **Easier maintenance**: Update version in one place

### What NOT to Do

```yaml
# ❌ BAD: External hook with pinned version (can drift from pyproject.toml)
- repo: https://github.com/astral-sh/ruff-pre-commit
  rev: v0.15.9 # Must manually sync with pyproject.toml
```

```toml
# ❌ BAD: Unpinned version (allows version drift)
dev = [
    "ruff>=0.4.0",  # CI might drift from pyproject.toml; use ==
]
```

### When to Use External Hooks

Only use external pre-commit hooks for:

- Non-Python tools (e.g., prettier for markdown)
- Tools not in your Python dependencies
- Tools that require special pre-commit integration

For all Python tools of the `dev` group, use local hooks.
