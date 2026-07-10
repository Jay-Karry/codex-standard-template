 param(
     [Parameter(Mandatory)]
     [string]$Name
 )

 $workspace = Split-Path -Parent $MyInvocation.MyCommand.Path
 $projectPath = Join-Path $workspace $Name
 $anyDeleted = $false

 Write-Host "=== Codex Remove ===" -ForegroundColor Cyan

 # 1. Delete project directory
 if (Test-Path $projectPath) {
     Write-Host "Deleting project: $projectPath" -ForegroundColor Yellow
     Remove-Item -Path $projectPath -Recurse -Force
     Write-Host "Project deleted." -ForegroundColor Green
     $anyDeleted = $true
 } else {
     Write-Host "Project not found: $projectPath" -ForegroundColor Yellow
 }

 # 2. Search for matching sessions
 $stateFile = "$env:USERPROFILE\.codex\.codex-global-state.json"
 if (Test-Path $stateFile) {
     Write-Host "Searching for matching sessions..." -ForegroundColor Gray
     try {
         $lines = Get-Content $stateFile
         $uuidPattern = '([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})'
         $foundSessions = @()

         for ($i = 0; $i -lt $lines.Count; $i++) {
             if ($lines[$i] -like "*$Name*") {
                 $uuidMatch = [regex]::Match($lines[$i], $uuidPattern)
                 if (-not $uuidMatch.Success -and $i -gt 0) {
                     $uuidMatch = [regex]::Match($lines[$i-1], $uuidPattern)
                 }
                 if ($uuidMatch.Success) {
                     $uuid = $uuidMatch.Groups[1].Value
                     if ($uuid -notin $foundSessions) {
                         $foundSessions += $uuid
                     }
                 }
             }
         }

         foreach ($uuid in $foundSessions) {
             Write-Host "Deleting session: $uuid" -ForegroundColor Cyan
             iex "codex delete $uuid 2>&1" | Out-Null
             Write-Host "  Session deleted." -ForegroundColor Green
             $anyDeleted = $true
         }

         if ($foundSessions.Count -eq 0) {
             Write-Host "No matching sessions found." -ForegroundColor Gray
         }
     } catch {
         Write-Host "Could not search sessions: $_" -ForegroundColor Yellow
     }
 } else {
     Write-Host "Session state file not found." -ForegroundColor Gray
 }

 if (-not $anyDeleted) {
     Write-Host "Nothing to delete." -ForegroundColor Gray
 }

 Write-Host "Done" -ForegroundColor Green
