#!/usr/bin/env bash
# Install the skills into the global Claude Code skills dir (~/.claude/skills/).
# Idempotent: re-running overwrites the skill copies (your other skills are untouched).
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/skills"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

mkdir -p "$DEST"
for s in project-scaffold handoff-to-issues; do
  rm -rf "${DEST:?}/$s"
  cp -r "$SRC/$s" "$DEST/$s"
  echo "installed: $DEST/$s"
done

echo
echo "Done. Skills auto-discover on the next Claude Code session."
echo "project-scaffold defaults --template to the bundled template/ in this repo;"
echo "pass --template <path> to use your own."
