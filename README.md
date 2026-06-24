# claude-skills

Two **Claude Code skills** that make agent-assisted projects faster and more consistent —
plus a self-contained `template/` so the scaffolder works on any machine.

> **The repo is the prompt.** Agent quality depends less on one perfect message and more on the
> environment around it — README states intent, `CLAUDE.md`/`AGENTS.md` state how to operate,
> `docs/` holds architecture + decisions, `tests/` define expected behavior, `.github/` carries
> task + review context, and guardrails define what must never happen.

## The skills

### `project-scaffold`
Bootstraps an **AI-native repo** in one idempotent pass: `README` + `CLAUDE.md` + `AGENTS.md` +
`opencode.json` + `.mcp.json` + `docs/` (with an append-only **handoff tree**) + `tests/` +
`.github/` + `.claude/` (agents, rules, curated commands, hooks) + guardrails. Wired for Claude
Code, Codex, and OpenCode. Includes:
- `--dry-run` — preview, write nothing
- `--inventory` — read-only report of your global skills (Used / Rarely / Never) + prune advice
- `--publish` — gated local → remote (git init → create repo via `gh`/`glab` → push)

The engine is `skills/project-scaffold/scaffold.mjs`. **Idempotent** — existing files are skipped
unless `--force`, so it's always safe to re-run.

### `handoff-to-issues`
While working on a project that has a `docs/handoff/` tree, harvests its **Next-steps / deferred /
blocked** tasks into **GitHub issues** with todo/subtask checklists. Dedups against existing
issues, proposes a batch, and creates them after **one confirm**. Read-only on the handoff tree.

These pair with the wider handoff-tree workflow:
- `handoff-context` — **writes** the tree (records sessions)
- `catch-up` / `deep-catch-up` — **read** the tree to orient
- `project-scaffold` — stands up a **new** project's structure
- `handoff-to-issues` — mirrors an **existing** tree's pending work into issues

## Install

Copy the skills into your global Claude Code skills dir (`~/.claude/skills/`). They auto-discover —
no registration needed.

```bash
# macOS / Linux / Git Bash
./install.sh
```
```powershell
# Windows PowerShell
./install.ps1
```

Or manually:
```bash
cp -r skills/project-scaffold skills/handoff-to-issues ~/.claude/skills/
```

Then in any project just ask Claude Code to *"scaffold this project"* or *"make issues from the
handoff"* — the skills trigger from their descriptions.

> `project-scaffold` copies its bulky `.claude/` dirs from `template/` in this repo by default.
> Point it elsewhere with `--template <path>`.

## Usage

```bash
# preview a scaffold, touch nothing
node ~/.claude/skills/project-scaffold/scaffold.mjs --dry-run ./my-app

# scaffold (TypeScript rules + CI), then publish
node ~/.claude/skills/project-scaffold/scaffold.mjs --lang ts ./my-app
node ~/.claude/skills/project-scaffold/scaffold.mjs --publish --force ./my-app

# audit your installed skills (read-only)
node ~/.claude/skills/project-scaffold/scaffold.mjs --inventory
```

`handoff-to-issues` has no script — it's a workflow skill. Trigger it in a repo with a
`docs/handoff/` tree; it needs the `gh` CLI authenticated (`repo` scope).

## Requirements
- Node.js (for `scaffold.mjs`)
- [`gh`](https://cli.github.com/) authenticated — for `--publish` and for `handoff-to-issues`
- Claude Code (skills live in `~/.claude/skills/`)

## License
MIT — see [LICENSE](./LICENSE).
