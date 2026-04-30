# git-toolkit

A growing collection of shell utilities for common git workflows.

## Tools

### worktree-helper

Create git worktrees for one or more features and open each in a new VS Code window.

```sh
./worktree-helper.sh <feature1> [feature2 ...]
```

**What it does:**

1. Creates a branch `feat/<sanitized-name>` from a base branch (default: `main`)
2. Adds a git worktree at `<repo-parent>/<repo-name>-<sanitized-name>` (sibling of your repo, never inside it)
3. Opens the worktree in a new VS Code window

Feature names are sanitized automatically: lowercased, non-alphanumeric characters collapsed to `-`, leading/trailing dashes stripped.

**Options:**

| Flag | Description |
|------|-------------|
| `--base <branch>` | Branch to create from (default: `main`) |
| `--no-open` | Skip opening VS Code windows |
| `-h`, `--help` | Show usage info |

**Examples:**

```sh
# Single worktree from main
./worktree-helper.sh user-auth

# Multiple worktrees at once
./worktree-helper.sh user-auth payment-integration

# From a different base branch
./worktree-helper.sh --base develop hotfix-login

# Create without opening VS Code
./worktree-helper.sh --no-open refactor-api
```

**Requirements:** `git`, bash. VS Code opening uses `code -n` with a macOS fallback to `open -a "Visual Studio Code"`.

## Contributing

All scripts use `set -euo pipefail`. Run `shellcheck` on any changed scripts before committing.
