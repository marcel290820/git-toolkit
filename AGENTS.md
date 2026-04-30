# AGENTS.md

## Repo structure

Single-purpose shell utility repo. One entrypoint: `worktree-helper.sh`.

## Key conventions

- Script uses `set -euo pipefail` — all bash additions must preserve this.
- Branch naming: `feat/<sanitized-name>` (lowercase, non-alphanumeric collapsed to `-`, leading/trailing dashes stripped).
- Worktree paths: `<repo-parent-dir>/<repo-name>-<sanitized-feature>` (always sibling of the main repo, never inside it).
- Base branch defaults to `main` (override with `--base`).
- No branch/worktree existence checks — script intentionally skips collision detection for simplicity.
- VS Code opening: tries `code -n`, falls back to macOS `open -a "Visual Studio Code"`.

## Testing

No test suite. Verify changes by dry-running: `bash -x worktree-helper.sh --no-open test-feature` and inspecting output.

## Linting

Run `shellcheck worktree-helper.sh` before committing if available.
