# Session Handoff Template

- **Last Updated**: `2026-12-05T14:06:00Z`
- **Current Objective**: All 4 phases of the `~/.agents` governance, persona, skill-budget, and CI-validator remediation (`FEAT-005` … `FEAT-008`) are complete.
- **Recommended Next Step**: Use `pwsh -NoProfile -File scripts/validate-workspace.ps1 -Check` for read-only CI checks and `-Sync` after editing `AGENTS.md`, `personas/`, or `skills/`.

## Files Modified in Latest Session
- `scripts/validate-workspace.ps1` (added `-Check` mode, reverse-mapping, handoff validation, persona-name collision check, description budget enforcement, large-body warnings, duplicate `~/.gemini/AGENTS.md` check, and mirror drift detection)
- `init.sh` (switched to `-Check` for read-only startup verification)
- `feature_list.json` (`FEAT-008`), `progress.md`, `session-handoff.md`

## Blockers
- None.

## Next Session Startup Checklist
1. Read `AGENTS.md` and `progress.md`.
2. Check `feature_list.json` for active or pending features.
3. Run `pwsh -NoProfile -File scripts/validate-workspace.ps1 -Check` (or `./init.sh`) and `node skills/harness-creator/scripts/validate-harness.mjs --target .`.
