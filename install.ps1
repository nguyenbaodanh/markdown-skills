param(
  [string]$Target = (Get-Location).Path,
  [string]$Name = "",
  [switch]$Global,
  [switch]$UpdateSkills,
  [switch]$Force
)

$ErrorActionPreference = "Stop"
$RepoUrl = if ($env:MARKDOWN_SKILLS_REPO_URL) { $env:MARKDOWN_SKILLS_REPO_URL } else { "https://github.com/nguyenbaodanh/markdown-skills.git" }

$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { "" }
$TempClone = ""

if ($ScriptDir -and (Test-Path (Join-Path $ScriptDir "rules")) -and (Test-Path (Join-Path $ScriptDir "skills"))) {
  $SourceDir = $ScriptDir
} else {
  $TempClone = Join-Path ([System.IO.Path]::GetTempPath()) ("markdown-skills-" + [guid]::NewGuid().ToString("N"))
  Write-Host "[markdown-skills] Cloning $RepoUrl ..."
  git clone --depth 1 --quiet $RepoUrl $TempClone
  $SourceDir = $TempClone
}

function Copy-TemplateFile([string]$Src, [string]$Dst, [string]$ProjectName) {
  $parent = Split-Path -Parent $Dst
  if ($parent -and -not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
  if ((Test-Path $Dst) -and -not $Force) {
    Write-Host "  [skip] $Dst already exists (use -Force to overwrite)"
    return
  }
  $content = Get-Content -Path $Src -Raw -Encoding UTF8
  $content = $content.Replace("{{PROJECT_NAME}}", $ProjectName)
  Set-Content -Path $Dst -Value $content -Encoding UTF8 -NoNewline
  Write-Host "  [ok]   $Dst"
}

function Copy-StaticFile([string]$Src, [string]$Dst) {
  $parent = Split-Path -Parent $Dst
  if ($parent -and -not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
  Copy-Item -Path $Src -Destination $Dst -Force
  Write-Host "  [ok]   $Dst"
}

try {
  $skills = @("n3on", "taste-skill", "unslop-anything", "project-governance", "agents-md", "frontend-design", "ui-ux-pro-max", "impeccable", "ui-visual-designer")

  if ($Global) {
    $GlobalDir = Join-Path $HOME ".gemini\config"
    Write-Host "[markdown-skills] Installing Antigravity global config into $GlobalDir ..."
    if (-not $UpdateSkills) {
      Copy-TemplateFile (Join-Path $SourceDir "rules\AGENTS.template.md") (Join-Path $GlobalDir "AGENTS.md") "Global Workspace Default"
      Copy-TemplateFile (Join-Path $SourceDir "rules\GEMINI.template.md") (Join-Path $GlobalDir "GEMINI.md") "Global Workspace Default"
      Copy-StaticFile (Join-Path $SourceDir "rules\SECURITY_COMPLIANCE.md") (Join-Path $GlobalDir "rules\SECURITY_COMPLIANCE.md")
      Copy-StaticFile (Join-Path $SourceDir "rules\UI_UX_DESIGN_SYSTEM.md") (Join-Path $GlobalDir "rules\UI_UX_DESIGN_SYSTEM.md")
    }
    foreach ($skill in $skills) {
      Copy-StaticFile (Join-Path $SourceDir "skills\$skill\SKILL.md") (Join-Path $GlobalDir "skills\$skill\SKILL.md")
      $refsDir = Join-Path $SourceDir "skills\$skill\references"
      if (Test-Path $refsDir) {
        Get-ChildItem -Path $refsDir -File | ForEach-Object {
          Copy-StaticFile $_.FullName (Join-Path $GlobalDir "skills\$skill\references\$($_.Name)")
        }
      }
    }
    Write-Host "[markdown-skills] Global installation complete."
    return
  }

  if (-not (Test-Path $Target)) { New-Item -ItemType Directory -Path $Target -Force | Out-Null }
  $TargetPath = (Resolve-Path $Target).Path
  if (-not $Name) { $Name = Split-Path -Leaf $TargetPath }

  if ($UpdateSkills) {
    Write-Host "[markdown-skills] Updating skills & workflows in $TargetPath (preserving AGENTS.md/HANDOFF.md) ..."
  } else {
    Write-Host "[markdown-skills] Installing governance & skills into $TargetPath (project: $Name) ..."
    Copy-TemplateFile (Join-Path $SourceDir "rules\AGENTS.template.md") (Join-Path $TargetPath "AGENTS.md") $Name
    Copy-TemplateFile (Join-Path $SourceDir "rules\GEMINI.template.md") (Join-Path $TargetPath "GEMINI.md") $Name
    Copy-TemplateFile (Join-Path $SourceDir "rules\HANDOFF.template.md") (Join-Path $TargetPath "HANDOFF.md") $Name
    Copy-TemplateFile (Join-Path $SourceDir "presets\unslop-chart.template.md") (Join-Path $TargetPath ".unslop-anything\chart.md") $Name
    Copy-StaticFile (Join-Path $SourceDir "rules\SECURITY_COMPLIANCE.md") (Join-Path $TargetPath "SECURITY_COMPLIANCE.md")
    Copy-StaticFile (Join-Path $SourceDir "rules\UI_UX_DESIGN_SYSTEM.md") (Join-Path $TargetPath "UI_UX_DESIGN_SYSTEM.md")
  }

  foreach ($skill in $skills) {
    Copy-StaticFile (Join-Path $SourceDir "skills\$skill\SKILL.md") (Join-Path $TargetPath ".agents\skills\$skill\SKILL.md")
    $refsDir = Join-Path $SourceDir "skills\$skill\references"
    if (Test-Path $refsDir) {
      Get-ChildItem -Path $refsDir -File | ForEach-Object {
        Copy-StaticFile $_.FullName (Join-Path $TargetPath ".agents\skills\$skill\references\$($_.Name)")
      }
    }
  }

  Copy-StaticFile (Join-Path $SourceDir "workflows\plan.md") (Join-Path $TargetPath ".agents\workflows\plan.md")
  Copy-StaticFile (Join-Path $SourceDir "workflows\code.md") (Join-Path $TargetPath ".agents\workflows\code.md")
  Copy-StaticFile (Join-Path $SourceDir "scripts\audit-starter-hygiene.mjs") (Join-Path $TargetPath "scripts\audit-starter-hygiene.mjs")
  Copy-StaticFile (Join-Path $SourceDir "scripts\update-skills.mjs") (Join-Path $TargetPath "scripts\update-skills.mjs")

  Write-Host ""
  Write-Host "[markdown-skills] Done! Run: node scripts/audit-starter-hygiene.mjs | Update anytime: node scripts/update-skills.mjs"
} finally {
  if ($TempClone -and (Test-Path $TempClone)) {
    Remove-Item -Path $TempClone -Recurse -Force -ErrorAction SilentlyContinue
  }
}
