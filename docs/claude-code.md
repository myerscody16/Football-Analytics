# Working on this repo with Claude Code

This repo is set up so Claude Code can do most of the build work without ever seeing
the API key or touching `test`/`prod`.

## What's in `.claude/`

| Path | Purpose |
| --- | --- |
| `CLAUDE.md` (repo root) | Project context, ground rules, conventions and commands. Loaded every session. |
| `.claude/settings.json` | Shared permissions and hooks. Your personal overrides go in `.claude/settings.local.json` (gitignored). |
| `.claude/hooks/guard_secrets.py` | `PreToolUse` hook. Blocks reads of `.env`, Terraform state, `~/.azure`, `~/.databrickscfg` and commands that print env vars or tokens. |
| `.claude/hooks/format_on_edit.py` | `PostToolUse` hook. Runs `ruff format` / `terraform fmt` on files Claude edits. |
| `.claude/agents/code-reviewer.md` | Read-only reviewer for a branch before a PR. |
| `.claude/agents/dbt-modeler.md` | Builds silver/gold dbt models to the project's conventions. |
| `.claude/agents/terraform-reviewer.md` | Read-only reviewer for Terraform changes. |
| `.claude/skills/explore-api/` | How to pull and profile API data through `scripts/fetch.py`. |
| `.claude/skills/new-dbt-model/` | Checklist for adding a dbt model. |
| `.claude/skills/cost-check/` | How to estimate cost against the $50/month ceiling. |

## Permission model in short

- **Allowed without asking**: lint, unit tests, `dbt parse/compile`, `terraform fmt/validate`,
  `databricks bundle validate`, local git (status, diff, add, commit, branch).
- **Asks first**: anything that costs money or changes cloud state in `dev`
  (`dbt build`, `terraform plan/apply`, `databricks bundle deploy/run`), dependency
  changes, `git push`, opening or merging PRs.
- **Denied**: reading secrets, printing env vars or tokens, `curl`/`wget` (use
  `scripts/fetch.py`), deploying or applying to `test`/`prod`, destroy, force-push.

Permission rules match command text, so the hook adds a second layer that inspects the
whole command. For OS-level enforcement on macOS/Linux/WSL, turn on the sandbox with
`/sandbox`.

## Prerequisites

- [`uv`](https://docs.astral.sh/uv/) on your PATH. The hooks run through
  `uv run --no-project python`, which sidesteps the Windows Store `python3` alias. If
  `uv` is missing the hooks fail open (nothing is blocked), so install it first.
- `pre-commit install` once per clone, so gitleaks runs before every commit.
- GitHub: turn on secret scanning and push protection for the repository.

## Suggested ways to work

1. **Local sessions** (now): run `claude` from the repo root. Start bigger tasks in plan
   mode, review the plan, then let it build. Ask the `code-reviewer` agent to review
   before you open a PR.
2. **Skills and subagents** (next): add skills as repeated workflows appear, e.g. a
   matchday-replay skill once streaming exists.
3. **Cloud sessions and PR review** (later): Claude Code on the web for unattended
   work, and Claude Code in GitHub Actions to review PRs.
