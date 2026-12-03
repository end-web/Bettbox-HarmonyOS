$ErrorActionPreference = 'Stop'
$projectDir = Split-Path $PSScriptRoot -Parent
Push-Location $projectDir
try {
    & "$PSScriptRoot\flutter_ohos.ps1" --no-version-check pub get
    if ($LASTEXITCODE -ne 0) { throw 'Flutter dependency installation failed.' }
    & "$PSScriptRoot\flutter_ohos.ps1" --no-version-check build hap --release --no-codesign --no-tree-shake-icons --no-pub
    if ($LASTEXITCODE -ne 0) { throw 'HarmonyOS HAP build failed.' }
    New-Item -ItemType Directory -Path "$projectDir\dist" -Force | Out-Null
    $version = (Select-String -LiteralPath "$projectDir\pubspec.yaml" -Pattern '^version:\s*([^+\s]+)').Matches[0].Groups[1].Value
    $destination = "$projectDir\dist\Bettbox-$version-HarmonyOS-arm64-release-unsigned.hap"
    Copy-Item -LiteralPath "$projectDir\build\ohos\hap\entry-default-unsigned.hap" -Destination $destination -Force
    Write-Output $destination
    & "$PSScriptRoot\publish_ohos_release.ps1" -PackagePath $destination -Version $version
} finally {
    Pop-Location
}
