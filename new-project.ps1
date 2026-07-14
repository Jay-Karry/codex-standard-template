param(
    [Parameter(Mandatory)]
    [string]$Name,

    [Parameter(Mandatory)]
    [ValidateSet("web", "api", "tool", "ai", "exp", "docs")]
    [string]$Type
)

$root = "C:\Users\Administrator\Workspace"
$normalizedName = $Name.Trim().Replace("_", "-")

if ($normalizedName -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') {
    throw "Invalid project name '$Name'. Use lowercase words separated by hyphens, for example: gateway-life"
}

if (@("test", "demo", "new-project", "untitled", "temp", "project1") -contains $normalizedName) {
    throw "Project name '$normalizedName' is reserved by Workspace naming rules."
}

$projectName = "$Type-$normalizedName"
$projectPath = Join-Path $root $projectName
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

foreach ($entry in $templateFiles.GetEnumerator()) {
    $src = $entry.Key
    $dest = $entry.Value
    $srcPath = Join-Path $templateDir $src
    if (Test-Path $srcPath) {
        $content = Get-Content -Path $srcPath -Raw -Encoding UTF8
        $content = $content.Replace("{project-name}", $projectName)
        $content = $content.Replace("{project-type}", "$Type")
        $content | Set-Content -Path $dest -Encoding UTF8 -NoNewline
    }
}

Write-Host "Created project: $projectPath" -ForegroundColor Green
Write-Host "Next: cd $projectPath && codex -C $projectPath" -ForegroundColor Cyan
