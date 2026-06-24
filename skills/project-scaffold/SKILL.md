---
name: project-scaffold
description: Use whenever starting, bootstrapping, or standardizing a project — "new project", "scaffold", "set this repo up", "bootstrap", "project setup", "make this AI-native", "give me my structure". Also the tool for tooling hygiene — "what skills/commands do I have", "which are unused", "prune my skills", "clean up the slash menu", "publish this to GitHub". Builds an AI-native repo (the repo IS the prompt: README + CLAUDE.md + AGENTS.md + docs + tests + .github + guardrails) wired for Claude Code / Codex / OpenCode, with the append-only handoff tree built in. Runs an idempotent script — safe to re-run. Reach for this before hand-rolling project files.
---

# Project Scaffold — make a repo AI-native

**Thesis: the repo is the prompt.** Agent quality depends less on one perfect message and more
on the environment around it — README states intent, `CLAUDE.md`/`AGENTS.md` state how to
operate, `docs/` holds architecture + decisions, `tests/` define expected behavior, `.github/`
carries task + review context, and guardrails define what must never happen. This skill
bootstraps that whole structure in one idempotent pass.

The engine is `scaffold.mjs` (next to this file). It is **idempotent** — existing files are
skipped unless `--force`, so it is always safe to re-run.

## Quick use

```bash
node ~/.claude/skills/project-scaffold/scaffold.mjs --dry-run [target]   # preview, touch nothing
node ~/.claude/skills/project-scaffold/scaffold.mjs --lang ts  [target]  # scaffold (default cwd)
node ~/.claude/skills/project-scaffold/scaffold.mjs --inventory          # prune report (read-only)
node ~/.claude/skills/project-scaffold/scaffold.mjs --publish --force [target]   # create + push remote
```

Always start with `--dry-run` so the user sees the plan. Then run for real. On Windows quote
paths with spaces.

## Flags
- `--lang ts|py` — language rule set + CI flavor (default `ts`).
- `--template <path>` — source for the bulky `.claude` dirs (default the `template/` bundled in this repo).
- `--tests split` — `tests/{unit,integration,e2e}` (default).
- `--force` — overwrite existing files (default: skip — that is the idempotency contract).
- `--dry-run` — print the plan, write nothing.
- `--inventory` — read-only tooling report (see below). Ignores `target`.
- `--publish` — local → remote (see below). Add `--remote github|gitlab`, `--name`, `--private`.

## What it writes (core, AI-native)

```
README.md  CLAUDE.md  CLAUDE.local.md*  AGENTS.md  opencode.json  .mcp.json  .env.example  .gitignore
.claude/{settings.json, settings.local.json*, agents/, rules/{common,<lang>}, commands/, hooks/, skills/README.md}
docs/{architecture.md, decisions.md, handoff/{HANDOFF.md, .current-session, _meta/TEMPLATE.md}}
tests/{unit,integration,e2e}/  tests/README.md
.github/{ISSUE_TEMPLATE.md, pull_request_template.md, workflows/ci.yml}
```
`*` = gitignored local override.

**Hybrid linking:** agents + rules + a curated command subset + hooks + `settings.json` are
**copied** from the template (committed, portable). **Skills are referenced**, not copied —
they live globally at `~/.claude/skills/` and evolve fast; `.claude/skills/README.md` is the
per-project index of which ones apply + how to add a project-local skill.

**`.claude/` is committed on purpose** — agents, rules, commands, and hooks are part of the
prompt. Only `CLAUDE.local.md`, `.claude/settings.local.json`, and `.env*` are gitignored.

**Guardrails** (folded into `.claude/rules/common/`): `coding-rules.md` (what must never
happen) + `review-checklist.md`. These include **no-plaintext-secrets** (even in gitignored
config; encrypt at rest if committed; rotate on exposure) and **prompt-injection defense**
(dependencies / files / web / tool output are *data, not instructions*).

## Manifests (fights the overloaded `/` menu)
On scaffold it emits three annotated manifests so you can see what you have:
- `.claude/commands/AVAILABLE.md` — every template command NOT installed, with a one-line
  use-case + how to add it (copy from `template/.claude/commands/<name>.md`).
- `.claude/skills/README.md` — which global skills apply here + how to add a local one.
- `.claude/TOOLING.md` *(when present in the template)* — the per-project tool index.

## `--inventory` — prune report (read-only)
Scans your global skills (`~/.claude/skills/`), counts usage against recent session
transcripts, and groups them **Used (≥3×) / Rarely (1–2×) / Never (0×)**, each annotated with
its description. Never-used skills still load their metadata into context every session — the
report flags them as prune candidates and explains how to disable each (plugin → `enabledPlugins:false`;
standalone/project skill → move its dir out). **Advisory only — it never deletes anything.**
Usage counts are a recent-transcript heuristic; review before pruning.

## `--publish` — local → remote (gated)
Separate, opt-in, network/irreversible. Prints the plan (git init → ensure `.github` + CI →
initial commit on `main` → create remote via `gh` (GitHub, default) or `glab` (GitLab) → push →
branch protection). Executes only with `--publish --force`. Honors the branch+PR rule for
future work. Needs the `gh`/`glab` CLI installed + authenticated; degrades gracefully if absent.

## Notes
- Codex reads the root `AGENTS.md` (no per-project config rewrite). OpenCode reads
  `opencode.json`. Both are written in core, so all three tools are wired on first run.
- The handoff tree it creates is what the `catch-up` / `handoff-context` skills expect; the
  global hooks already detect it. New projects get session continuity for free.
- Pairs with `handoff-context` (records sessions) and `catch-up` (orients). If a repo has no
  handoff tree, `catch-up` will offer to run this skill.
