param(
    [string]$WorkspacePath = "$env:USERPROFILE\Workspace",
    [switch]$InstallGlobal
)

$templateDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$workspace = $WorkspacePath

if ([string]::IsNullOrWhiteSpace($workspace)) {
    $workspace = "$env:USERPROFILE\Workspace"
}

Write-Host "Installing Codex standard template to: $workspace" -ForegroundColor Cyan

if (-not (Test-Path $workspace)) {
    New-Item -ItemType Directory -Path $workspace -Force | Out-Null
}

# Copy core scripts
Copy-Item -Path "$templateDir\codex-new.cmd" -Destination "$workspace\codex-new.cmd" -Force
Copy-Item -Path "$templateDir\codex-create.cmd" -Destination "$workspace\codex-create.cmd" -Force
Copy-Item -Path "$templateDir\codex_sessions.py" -Destination "$workspace\codex_sessions.py" -Force
Copy-Item -Path "$templateDir\new-project.ps1" -Destination "$workspace\new-project.ps1" -Force
Copy-Item -Path "$templateDir\codex-remove.cmd" -Destination "$workspace\codex-remove.cmd" -Force
Copy-Item -Path "$templateDir\codex-remove.ps1" -Destination "$workspace\codex-remove.ps1" -Force
Copy-Item -Path "$templateDir\setup-global-codex-new.cmd" -Destination "$workspace\setup-global-codex-new.cmd" -Force
Copy-Item -Path "$templateDir\codex-session.cmd" -Destination "$workspace\codex-session.cmd" -Force
Copy-Item -Path "$templateDir\codex-project.cmd" -Destination "$workspace\codex-project.cmd" -Force
Copy-Item -Path "$templateDir\codex-project-helper.ps1" -Destination "$workspace\codex-project-helper.ps1" -Force
Copy-Item -Path "$templateDir\codex_sessions.py" -Destination "$workspace\codex_sessions.py" -Force

# Copy templates directory
$templatesSrc = Join-Path $templateDir "templates"
$templatesDst = Join-Path $workspace "templates"
if (Test-Path $templatesSrc) {
    if (-not (Test-Path $templatesDst)) {
        New-Item -ItemType Directory -Path $templatesDst -Force | Out-Null
    }
    Copy-Item -Path "$templatesSrc\*" -Destination $templatesDst -Force -Recurse
    Write-Host "Copied project templates." -ForegroundColor Gray
}

# Create root AGENTS.md
$rootAgents = "$workspace\AGENTS.md"
if (-not (Test-Path $rootAgents)) {
    Copy-Item -Path "$templateDir\AGENTS-root.md" -Destination $rootAgents -Force
}

# Path replacements
$oldWorkspace = "C:\Users\Administrator\Workspace"
$oldBin = "C:\Users\Administrator\bin"
$newBin = "$env:USERPROFILE\bin"

$filesToPatch = @(
    "$workspace\codex-remove.cmd",
    "$workspace\codex-remove.ps1",
    "$workspace\codex-new.cmd",
    "$workspace\codex-create.cmd",
    "$workspace\codex_sessions.py",
    "$workspace\new-project.ps1",
    "$workspace\setup-global-codex-new.cmd",
    $rootAgents
)

foreach ($file in $filesToPatch) {
    $content = Get-Content -Path $file -Raw -Encoding UTF8
    $content = $content.Replace($oldWorkspace, $workspace)
    $content = $content.Replace($oldBin, $newBin)
    $content = $content.Replace($oldWorkspace.Replace("\", "\\"), $workspace.Replace("\", "\\"))
    $content = $content.Replace($oldBin.Replace("\", "\\"), $newBin.Replace("\", "\\"))
    $content | Set-Content -Path $file -Encoding UTF8 -NoNewline
}

# Also patch templates config.toml
$tplConfig = Join-Path $workspace "templates\config.toml"
if (Test-Path $tplConfig) {
    $content = Get-Content -Path $tplConfig -Raw -Encoding UTF8
    $content = $content.Replace($oldWorkspace.Replace("\", "\\"), $workspace.Replace("\", "\\"))
    $content | Set-Content -Path $tplConfig -Encoding UTF8 -NoNewline
}

Write-Host "Installed successfully to $workspace" -ForegroundColor Green

if ($InstallGlobal) {
    Write-Host "Installing global codex-new command..." -ForegroundColor Cyan
    & "$workspace\setup-global-codex-new.cmd"
}

Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  cd $workspace" -ForegroundColor White
Write-Host "  codex-new web blog" -ForegroundColor White
Write-Host "  codex-create gateway-life" -ForegroundColor White
Write-Host "  python codex_sessions.py list" -ForegroundColor White
