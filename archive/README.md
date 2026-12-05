# Archived Skills

These skills were moved out of `~/.agents/skills/` during **Phase 3 (`FEAT-007`)** to eliminate persona-name collisions, duplicate generic role-prompt packs, and catalog context bloat.

## How to Restore Any Skill
```powershell
Move-Item 'C:\Users\mma_7\.agents\archive\skills\<folder>' 'C:\Users\mma_7\.agents\skills\<folder>'
# Then re-add its slug to the target persona in personas/*.md and run:
pwsh -NoProfile -File C:\Users\mma_7\.agents\scripts\validate-workspace.ps1 -Sync
```

## Archived Manifest (27 skills)

| Folder | Slug | Reason |
|---|---|---|
| `business-analyst` | `business-analyst` | Collides with canonical business-analyst persona; superseded by ai-business-analytics |
| `data-engineer` | `data-engineer` | Collides with canonical data-engineer persona; superseded by data-engineer-pro |
| `devops-engineer` | `devops-engineer` | Collides with canonical devops-engineer persona; superseded by alirezarezvani-senior-devops |
| `frontend-developer` | `frontend-developer` | Collides with canonical frontend-developer persona; superseded by frontend-design & framework skills |
| `ml-engineer` | `ml-engineer` | Collides with canonical ml-engineer persona; superseded by davila7-senior-ml-engineer |
| `mlops-engineer` | `mlops-engineer` | Collides with canonical mlops-engineer persona; superseded by dedicated tracking/cloud/eval skills |
| `security-engineer` | `security-engineer` | Collides with canonical security-engineer persona; superseded by SAST/DAST/SCA & guardrail skills |
| `machine-learning-engineer` | `machine-learning-engineer` | Duplicate of davila7-senior-ml-engineer (script/reference-backed) |
| `ai-engineer` | `ai-engineer` | Generic role overlap with agent-engineer persona & davila7-senior-ml-engineer |
| `prompt-engineer` | `prompt-engineer` | Duplicate of alirezarezvani-senior-prompt-engineer (script/reference-backed) |
| `mcp-developer` | `mcp-developer` | Duplicate of mcp-builder (FastMCP/TS SDK reference-backed) |
| `context-manager` | `context-manager` | Duplicate of context-optimization & context-management |
| `agent-organizer` | `agent-organizer` | Duplicate of multi-agent-coordinator & subagent-driven-development |
| `task-distributor` | `task-distributor` | Duplicate of multi-agent-coordinator & subagent-driven-development |
| `workflow-orchestrator` | `workflow-orchestrator` | Duplicate of multi-agent-coordinator & subagent-driven-development |
| `code-reviewer` | `code-reviewer` | Duplicate of open-code-review, cavecrew-reviewer, and caveman-review |
| `architect-reviewer` | `architect-reviewer` | Duplicate of davila7-senior-architect & open-code-review |
| `sickn33-software-architecture` | `software-architecture` | 75-line duplicate of davila7-senior-architect (script/reference-backed) |
| `consiliency-c4-modeling` | `c4-modeling` | Duplicate of softaworks-c4-architecture |
| `cli-developer` | `cli-developer` | Duplicate of dammianmiller-cli-design-expert |
| `technical-writer` | `technical-writer` | Duplicate of documentation-engineer & doc-coauthoring |
| `devops-incident-responder` | `devops-incident-responder` | Duplicate of incident-responder |
| `sickn33-cloud-devops` | `cloud-devops` | 54-line duplicate of alirezarezvani-senior-devops (script/reference-backed) |
| `mobile-app-developer` | `mobile-app-developer` | Duplicate of mobile-developer & flutter-expert |
| `agent-desktop` | `agent-desktop` | Duplicate of cua-driver (MCP + CLI) |
| `find-skills` | `find-skills` | Duplicate of 0xdarkmatter-tool-discovery |
| `data-researcher` | `data-researcher` | Generic role overlap with data-analyst & data-scientist |
