# Install the skills into the global Claude Code skills dir (~/.claude/skills/).
# Idempotent: re-running overwrites the skill copies (your other skills are untouched).
$ErrorActionPreference = "Stop"

$src  = Join-Path $PSScriptRoot "skills"
$dest = if ($env:CLAUDE_SKILLS_DIR) { $env:CLAUDE_SKILLS_DIR } else { Join-Path $HOME ".claude\skills" }

New-Item -ItemType Directory -Force -Path $dest | Out-Null
foreach ($s in @("project-scaffold", "handoff-to-issues")) {
    $target = Join-Path $dest $s
    if (Test-Path $target) { Remove-Item -Recurse -Force $target }
    Copy-Item -Recurse (Join-Path $src $s) $target
    Write-Output "installed: $target"
}

Write-Output ""
Write-Output "Done. Skills auto-discover on the next Claude Code session."
Write-Output "project-scaffold defaults --template to the bundled template/ in this repo;"
Write-Output "pass --template <path> to use your own."
