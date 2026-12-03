param(
    [Parameter(Mandatory = $true)]
    [string]$PackagePath,
    [Parameter(Mandatory = $true)]
    [string]$Version,
    [string]$NotesFile = ''
)

$ErrorActionPreference = 'Stop'
$projectDir = Split-Path $PSScriptRoot -Parent
$repository = 'end-web/Bettbox-HarmonyOS'
$releaseTag = "ohos-$Version-$(Get-Date -Format 'yyyyMMdd-HHmmss')"

Push-Location $projectDir
try {
    $branch = & git branch --show-current
    if ($LASTEXITCODE -ne 0) { throw 'Git branch lookup failed.' }

    if ($NotesFile.Length -eq 0) {
        New-Item -ItemType Directory -Path "$projectDir\.dart_tool" -Force | Out-Null
        $NotesFile = "$projectDir\.dart_tool\ohos-release-notes.md"
        @"
Bettbox $Version HarmonyOS ARM64 Release build.

- Target: HarmonyOS 7 / API 26.
- Package: unsigned HAP, ready for the existing sideload signing workflow.
- Source: current HarmonyOS migration, committed with this release.
"@ | Set-Content -LiteralPath $NotesFile -Encoding utf8
    }

    & git add --all
    if ($LASTEXITCODE -ne 0) { throw 'Git staging failed.' }
    & git commit --quiet --allow-empty -m "Publish HarmonyOS $releaseTag"
    if ($LASTEXITCODE -ne 0) { throw 'Git commit failed.' }
    & git push --quiet --set-upstream origin $branch
    if ($LASTEXITCODE -ne 0) { throw 'Git push failed.' }

    & gh release create $releaseTag $PackagePath --repo $repository --target $branch --title "Bettbox $Version HarmonyOS ($releaseTag)" --notes-file $NotesFile --latest
    if ($LASTEXITCODE -ne 0) { throw 'GitHub Release publication failed.' }
} finally {
    Pop-Location
}
