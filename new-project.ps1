param(
    [Parameter(Mandatory)]
    [string]$Name,

    [Parameter(Mandatory)]
    [ValidateSet("web", "api", "tool", "ai", "exp", "docs")]
    [string]$Type
)

$root = "C:\Users\Administrator\Workspace"
$projectPath = Join-Path $root "$Type-$Name"
$templateDir = Join-Path $root "templates"

New-Item -ItemType Directory -Path $projectPath -Force | Out-Null
New-Item -ItemType Directory -Path "$projectPath\.codex" -Force | Out-Null

# Copy and process template files
$templateFiles = @{
    "AGENTS.md"              = "$projectPath\AGENTS.md"
    "CLAUDE.md"              = "$projectPath\CLAUDE.md"
    "README.md"              = "$projectPath\README.md"
    ".gitignore"             = "$projectPath\.gitignore"
    "config.toml"            = "$projectPath\.codex\config.toml"
    "requirements.toml"      = "$projectPath\.codex\requirements.toml"
}

foreach ($src, $dest in $templateFiles.GetEnumerator()) {
    $srcPath = Join-Path $templateDir $src
    if (Test-Path $srcPath) {
        $content = Get-Content -Path $srcPath -Raw -Encoding UTF8
        $content = $content.Replace("{project-name}", "$Type-$Name")
        $content = $content.Replace("{project-type}", "$Type")
        $content | Set-Content -Path $dest -Encoding UTF8 -NoNewline
    }
}

Write-Host "Created project: $projectPath" -ForegroundColor Green
Write-Host "Next: cd $projectPath && codex -C $projectPath" -ForegroundColor Cyan
