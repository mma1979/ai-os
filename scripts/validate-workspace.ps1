param(
    [switch]$Sync,
    [switch]$Check,
    [int]$MaxDescriptionChars = 220,
    [int]$WarnBodyLines = 500,
    [int]$WarnBodyBytes = 25600
)

$ErrorActionPreference = 'Stop'
if ($Sync -and $Check) {
    Write-Error 'Cannot combine -Sync and -Check. Use -Check for read-only CI validation or -Sync to regenerate and sync mirrors.'
    exit 1
}

$root = 'd:\workspaces\agents'
$skillsDir = Join-Path $root 'skills'
$personasDir = Join-Path $root 'personas'
$opencodeAgents = 'C:\Users\mma_7\.config\opencode\agents'
$skillsMirrorAgentsMd = 'D:\workspaces\skills\AGENTS.md'
$agyPluginsDir = 'C:\Users\mma_7\.gemini\config\plugins'
$duplicateGeminiAgentsMd = 'C:\Users\mma_7\.gemini\AGENTS.md'
$globalInstructionMirrors = @(
    'C:\Users\mma_7\.gemini\GEMINI.md',
    'C:\Users\mma_7\.config\opencode\AGENTS.md',
    'C:\Users\mma_7\.claude\CLAUDE.md',
    'C:\Users\mma_7\.codex\AGENTS.md'
)

$errors = @()
$warnings = @()
$brokenLinks = @()

Write-Host '=== 1. PARSING PERSONAS, HANDOFFS & META SKILLS ==='
$personaFiles = Get-ChildItem $personasDir -Filter '*.md' | Where-Object { $_.Name -ne 'README.md' }
$personaNames = @($personaFiles | ForEach-Object { $_.BaseName })
$skillToPersonas = @{}
$personaSkillsMap = @{}
$personaCounts = @{}

foreach ($pf in $personaFiles) {
    $raw = Get-Content $pf.FullName -Raw
    if ($raw -match '(?s)## Skills(.*?)## When to spawn') {
        $block = $Matches[1]
        $cleanBlock = [regex]::Replace($block, '\(`[^`]+`\)', '')
        $slugs = @()
        foreach ($m in [regex]::Matches($cleanBlock, '`([a-z0-9.-]+)`')) {
            $s = $m.Groups[1].Value
            $slugs += $s
            if (-not $skillToPersonas.ContainsKey($s)) { $skillToPersonas[$s] = @() }
            $skillToPersonas[$s] += $pf.BaseName
        }
        $personaSkillsMap[$pf.BaseName] = $slugs
        $personaCounts[$pf.BaseName] = $slugs.Count
        Write-Host ("  Persona " + $pf.BaseName + ": " + $slugs.Count + " skills")
    }

    # Validate handoff targets in ## Rules
    if ($raw -match '(?s)## Rules(.*)') {
        $rulesBlock = $Matches[1]
        $handoffs = @()
        foreach ($hm in [regex]::Matches($rulesBlock, '(?:→|->)\s*`([a-z0-9-]+)`')) {
            $targetPersona = $hm.Groups[1].Value
            $handoffs += $targetPersona
            if ($personaNames -notcontains $targetPersona) {
                $errors += ("Broken handoff target in personas/" + $pf.Name + ": '" + $targetPersona + "' does not exist")
            }
        }
        $dupHandoffs = @($handoffs | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
        if ($dupHandoffs.Count -gt 0) {
            $errors += ("Duplicate handoff target(s) in personas/" + $pf.Name + ": " + ($dupHandoffs -join ', '))
        }
    }
}

$readmeRaw = Get-Content (Join-Path $personasDir 'README.md') -Raw
$metaSkills = @()
if ($readmeRaw -match '(?s)## Meta skills.*?\r?\n(.*?)## Skill sources') {
    $metaBlock = [regex]::Replace($Matches[1], '\(`[^`]+`\)', '')
    foreach ($m in [regex]::Matches($metaBlock, '`([a-z0-9.-]+)`')) {
        $ms = $m.Groups[1].Value
        $metaSkills += $ms
        if (-not $skillToPersonas.ContainsKey($ms)) { $skillToPersonas[$ms] = @() }
        $skillToPersonas[$ms] += 'meta'
    }
}
Write-Host ("  Meta skills: " + $metaSkills.Count)

Write-Host '=== 2. SCANNING ALL SKILL FOLDERS ==='
$skillFolders = Get-ChildItem $skillsDir -Directory | Sort-Object Name
$indexEntries = @()
$seenSlugs = @{}
$diskKeys = @{}
$totalDescChars = 0

foreach ($f in $skillFolders) {
    $md = Join-Path $f.FullName 'SKILL.md'
    if (-not (Test-Path $md)) {
        $errors += ("Missing SKILL.md in folder: " + $f.Name)
        continue
    }
    $raw = Get-Content $md -Raw
    $lines = Get-Content $md
    $byteLen = (Get-Item $md).Length
    $slug = $f.Name
    if ($raw -match '(?m)^name:\s*(.+)$') {
        $slug = $Matches[1].Trim().Trim('"').Trim("'")
    } else {
        $errors += ("Missing frontmatter name in: " + $f.Name)
    }
    if ($seenSlugs.ContainsKey($slug)) {
        $errors += ("Duplicate frontmatter name slug '" + $slug + "' in folders: '" + $seenSlugs[$slug] + "' and '" + $f.Name + "'")
    } else {
        $seenSlugs[$slug] = $f.Name
    }
    if ($personaNames -contains $slug) {
        $errors += ("Skill slug '" + $slug + "' in folder '" + $f.Name + "' collides with canonical persona name")
    }
    $diskKeys[$slug] = $true
    $diskKeys[$f.Name] = $true

    if ($raw -notmatch '(?m)^description:') {
        $errors += ("Missing frontmatter description in: " + $f.Name)
    }

    # Extract full description and check budget
    $fullDesc = ''
    $descText = ''
    if ($raw -match '(?s)^---\r?\n(.*?)\r?\n---') {
        $fm = $Matches[1]
        if ($fm -match '(?ms)^description:\s*[>|+-]*\s*(.+?)(?=\r?\n[a-zA-Z0-9_-]+:|\z)') {
            $fullDesc = ($Matches[1] -replace '\r?\n', ' ' -replace '\s+', ' ').Trim().Trim('"').Trim("'")
            $totalDescChars += $fullDesc.Length
            if ($fullDesc.Length -gt $MaxDescriptionChars) {
                $errors += ("Description exceeds " + $MaxDescriptionChars + " chars (" + $fullDesc.Length + ") in: " + $f.Name)
            }
            $descText = $fullDesc
            if ($descText.Length -gt 140) {
                $descText = $descText.Substring(0, 137) + '...'
            }
        }
    }

    if ($lines.Count -gt $WarnBodyLines -or $byteLen -gt $WarnBodyBytes) {
        $warnings += ("Large SKILL.md (" + $lines.Count + " lines, " + [math]::Round($byteLen / 1024, 1) + " KB): " + $f.Name)
    }

    $owners = if ($skillToPersonas.ContainsKey($slug)) { $skillToPersonas[$slug] } elseif ($skillToPersonas.ContainsKey($f.Name)) { $skillToPersonas[$f.Name] } else { @() }
    if ($owners.Count -eq 0) {
        $errors += ("Unmapped skill on disk: folder='" + $f.Name + "', slug='" + $slug + "'")
    }

    # Check relative links inside SKILL.md (outside fenced code blocks and inline code)
    $rawNoCode = [regex]::Replace($raw, '(?s)```.*?```', '')
    $rawNoCode = [regex]::Replace($rawNoCode, '`[^`]+`', '')
    foreach ($l in [regex]::Matches($rawNoCode, '\[([^\]]+)\]\(([^)]+)\)')) {
        $target = $l.Groups[2].Value.Trim()
        if ($target -notmatch '^(https?:|mailto:|#|\$|\{)') {
            $cleanTarget = ($target -split '#')[0]
            if ($cleanTarget -and $cleanTarget -notmatch '^/') {
                $fullTarget = [System.IO.Path]::GetFullPath((Join-Path $f.FullName $cleanTarget))
                if (-not [System.IO.File]::Exists($fullTarget) -and -not [System.IO.Directory]::Exists($fullTarget)) {
                    $brokenLinks += [PSCustomObject]@{ Skill = $f.Name; Link = $target }
                }
            }
        }
    }

    $indexEntries += [ordered]@{
        slug = $slug
        folder = $f.Name
        path = ("skills/" + $f.Name + "/SKILL.md")
        personas = @($owners)
        lines = $lines.Count
        summary = $descText
    }
}

# Reverse-mapping check: every skill listed in a persona must exist on disk
foreach ($pName in $personaSkillsMap.Keys) {
    foreach ($s in $personaSkillsMap[$pName]) {
        if (-not $diskKeys.ContainsKey($s)) {
            $errors += ("Persona '" + $pName + "' references missing skill not found on disk: '" + $s + "'")
        }
    }
}

# Prepare canonical global instructions body
$canonicalAgentsRaw = Get-Content (Join-Path $root 'AGENTS.md') -Raw
$globalAgentsBody = ([regex]::Replace($canonicalAgentsRaw, '(?s)\r?\n?<!-- WORKSPACE_AGENTS_ONLY_START -->.*?<!-- WORKSPACE_AGENTS_ONLY_END -->\r?\n?', '')).TrimEnd()

if (Test-Path $duplicateGeminiAgentsMd) {
    $errors += ("Duplicate global instruction file detected: " + $duplicateGeminiAgentsMd + " (causes double injection alongside GEMINI.md)")
}

if (-not $Check) {
    # Write personas/skill-index.json
    $jsonPath = Join-Path $personasDir 'skill-index.json'
    $indexObj = [ordered]@{
        generated_at = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
        total_skills = $indexEntries.Count
        skills = $indexEntries
    }
    $indexObj | ConvertTo-Json -Depth 5 | Set-Content -Path $jsonPath -Encoding UTF8
    Write-Host ("  Wrote " + $jsonPath + " (" + $indexEntries.Count + " skills)")

    # Write skills/0xdarkmatter-tool-discovery/references/skills-catalog.md
    $catLines = @(
        '# Workspace Skills Catalog (Auto-Generated)',
        '',
        ('Total installed skills: **' + $indexEntries.Count + '**'),
        '',
        '| Slug (`name`) | Folder (`skills/<folder>`) | Persona / Scope | Summary |',
        '|---|---|---|---|'
    )
    foreach ($e in ($indexEntries | Sort-Object { $_.slug })) {
        $pStr = ($e.personas -join ', ')
        $safeSum = $e.summary -replace '\|', '\|'
        $catLines += ('| `' + $e.slug + '` | `' + $e.folder + '` | `' + $pStr + '` | ' + $safeSum + ' |')
    }
    $catPath = Join-Path $skillsDir '0xdarkmatter-tool-discovery\references\skills-catalog.md'
    $catLines -join "`r`n" | Set-Content -Path $catPath -Encoding UTF8
    Write-Host ("  Wrote " + $catPath)

    # Write skills/0xdarkmatter-tool-discovery/reference.md as a compact pointer
    $refPointer = @(
        '# Tool Discovery Reference',
        '',
        '- Full Persona & Subagent Catalog: [references/agents-catalog.md](references/agents-catalog.md)',
        '- Full Skill Catalog: [references/skills-catalog.md](references/skills-catalog.md)',
        '- Machine-Readable Index: [../../personas/skill-index.json](../../personas/skill-index.json)'
    ) -join "`r`n"
    $refPointer | Set-Content -Path (Join-Path $skillsDir '0xdarkmatter-tool-discovery\reference.md') -Encoding UTF8
} else {
    Write-Host '=== 3. READ-ONLY DRIFT CHECK (-Check) ==='
    foreach ($mirrorPath in $globalInstructionMirrors) {
        $mirrorParent = Split-Path $mirrorPath -Parent
        if (Test-Path $mirrorParent) {
            if (-not (Test-Path $mirrorPath)) {
                $errors += ("Missing global instruction mirror: " + $mirrorPath)
                continue
            }
            $existingMirror = Get-Content $mirrorPath -Raw
            $sembleBlock = ''
            if ($existingMirror -match '(?s)(<!-- SEMBLE_START -->.*?<!-- SEMBLE_END -->)') {
                $sembleBlock = "`r`n`r`n" + $Matches[1].Trim()
            }
            $expected = ($globalAgentsBody + $sembleBlock).Replace("`r`n", "`n").Trim()
            $actual = $existingMirror.Replace("`r`n", "`n").Trim()
            if ($actual -ne $expected) {
                $errors += ("Global instruction mirror drifted out of sync: " + $mirrorPath + " (run validate-workspace.ps1 -Sync)")
            }
        }
    }
    Write-Host ("  Checked " + $globalInstructionMirrors.Count + " global instruction mirrors (read-only)")
}

if ($Sync) {
    Write-Host '=== 3. SYNCING MIRRORS ==='
    if (Test-Path $opencodeAgents) {
        $personaFiles | ForEach-Object {
            Copy-Item $_.FullName (Join-Path $opencodeAgents $_.Name) -Force
        }
        Write-Host ("  Synced " + $personaFiles.Count + " persona/subagent files to " + $opencodeAgents)
    }
    if (Test-Path (Split-Path $skillsMirrorAgentsMd -Parent)) {
        Copy-Item (Join-Path $root 'AGENTS.md') $skillsMirrorAgentsMd -Force
        Write-Host ("  Synced AGENTS.md to " + $skillsMirrorAgentsMd)
    }
    foreach ($mirrorPath in $globalInstructionMirrors) {
        $mirrorParent = Split-Path $mirrorPath -Parent
        if (Test-Path $mirrorParent) {
            $sembleBlock = ''
            if (Test-Path $mirrorPath) {
                $existingMirror = Get-Content $mirrorPath -Raw
                if ($existingMirror -match '(?s)(<!-- SEMBLE_START -->.*?<!-- SEMBLE_END -->)') {
                    $sembleBlock = "`r`n`r`n" + $Matches[1].Trim()
                }
            }
            ($globalAgentsBody + $sembleBlock + "`r`n") | Set-Content -Path $mirrorPath -Encoding UTF8 -NoNewline
            Write-Host ("  Synced global instructions to " + $mirrorPath)
        }
    }
    $canonicalPluginsDir = Join-Path $root 'plugins'
    if ((Test-Path $canonicalPluginsDir) -and (Test-Path $agyPluginsDir)) {
        $pluginDirs = Get-ChildItem $canonicalPluginsDir -Directory
        foreach ($pd in $pluginDirs) {
            $destPlugin = Join-Path $agyPluginsDir $pd.Name
            New-Item -ItemType Directory -Path $destPlugin -Force | Out-Null
            Copy-Item -Path (Join-Path $pd.FullName '*') -Destination $destPlugin -Recurse -Force
        }
        Write-Host ("  Synced " + $pluginDirs.Count + " canonical plugin(s) to " + $agyPluginsDir)
    }
}

Write-Host '=== 4. VALIDATION SUMMARY ==='
Write-Host ("  Mode: " + $(if ($Check) { 'READ-ONLY CHECK (-Check)' } elseif ($Sync) { 'VALIDATE & SYNC (-Sync)' } else { 'VALIDATE & INDEX' }))
Write-Host ("  Total Skills Indexed: " + $indexEntries.Count)
Write-Host ("  Description Catalog Budget: " + $totalDescChars + " chars (~" + [math]::Floor($totalDescChars / 4) + " tokens)")
Write-Host ("  Errors (mapping/slug/handoff/budget/drift): " + $errors.Count)
if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Host ("    ERROR: " + $_) }
}
Write-Host ("  Warnings (large SKILL.md >" + $WarnBodyLines + " lines or >" + [math]::Round($WarnBodyBytes / 1024, 0) + " KB): " + $warnings.Count)
if ($warnings.Count -gt 0) {
    $warnings | Select-Object -First 10 | ForEach-Object { Write-Host ("    WARN: " + $_) }
    if ($warnings.Count -gt 10) {
        Write-Host ("    ... and " + ($warnings.Count - 10) + " more")
    }
}
Write-Host ("  Broken Relative Markdown Links (outside code blocks): " + $brokenLinks.Count)
if ($brokenLinks.Count -gt 0) {
    $brokenLinks | Format-Table -AutoSize
}

if ($errors.Count -gt 0 -or $brokenLinks.Count -gt 0) {
    exit 1
}
Write-Host 'PASS: Workspace skills, personas, handoffs, budgets, mirrors, and links are 100% valid.'
