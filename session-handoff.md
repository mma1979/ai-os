# Session Handoff Template

- **Last Updated**: `2026-11-20T12:25:00Z`
- **Current Objective**: Maintain 100% skill/persona routing integrity (296/296 skills), canonical plugin sync (`~/.agents/plugins/`), and 100/100 harness health across `D:\workspaces\agents`.
- **Recommended Next Step**: When installing new skills or plugins into `D:\workspaces\agents`, run `pwsh -NoProfile -File scripts/validate-workspace.ps1 -Sync`.

## Files Modified in Latest Session
- `plugins/cua-driver/*`, `plugins/marketplace.json`, `skills/cua-driver/*`
- `scripts/validate-workspace.ps1` (syncs `plugins/*` → `C:\Users\mma_7\.gemini\config\plugins\`, `personas/*.md` → `C:\Users\mma_7\.config\opencode\agents\`, `AGENTS.md` → `D:\workspaces\skills\AGENTS.md`)
- `personas/agent-engineer.md`, `personas/README.md`, `personas/skill-index.json`
- `README.md`, `skills/0xdarkmatter-tool-discovery/SKILL.md`, `references/agents-catalog.md`, `references/skills-catalog.md`
- Cross-agent `skills/cua-driver` junctions and MCP registrations (Antigravity, Claude Code, OpenCode, Codex, Gemini CLI, Hermes)
- `progress.md`, `session-handoff.md`

## Blockers
- None.

## Next Session Startup Checklist
1. Read `AGENTS.md` and `progress.md`.
2. Check `feature_list.json` for active or pending features.
3. Run `pwsh -NoProfile -File scripts/validate-workspace.ps1` (or `./init.sh`) to verify workspace state before and after changes.
