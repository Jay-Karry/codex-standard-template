param([string]$Command = "list")

$workspace = "C:\Users\Administrator\Workspace"

if ($Command -in @("--help", "-h")) {
    Write-Host "Usage: codex-project list"
    exit 0
}

if ($Command -ne "list") {
    Write-Error "Usage: codex-project list"
    exit 1
}

$projects = Get-ChildItem -LiteralPath $workspace -Directory | Where-Object {
    $_.Name -notmatch "^(templates|__pycache__|\.)" -and
    (Test-Path -LiteralPath (Join-Path $_.FullName "AGENTS.md"))
} | Sort-Object Name

Write-Host "Workspace: $workspace"
Write-Host "Standard projects: $($projects.Count)"
Write-Host ""

if ($projects.Count -eq 0) {
    Write-Host "No standardized projects found."
    exit 0
}

$projects | Select-Object `
    @{Name="Name"; Expression={ $_.Name }}, `
    @{Name="Type"; Expression={ $_.Name.Split("-")[0] }}, `
    @{Name="Path"; Expression={ $_.FullName }}, `
    @{Name="Last Updated"; Expression={ $_.LastWriteTime }} | Format-Table -AutoSize