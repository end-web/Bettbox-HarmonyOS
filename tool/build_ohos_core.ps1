param(
    [string]$Go = 'D:\Bettbox-Toolchain\go\bin\go.exe'
)

$ErrorActionPreference = 'Stop'
$rootDir = Split-Path $PSScriptRoot -Parent
$coreDir = Join-Path $rootDir 'core'
$buildDir = Join-Path $rootDir '.dart_tool\ohos_core_build'
$nativeDir = Join-Path $env:DEVECO_HOME 'sdk\default\openharmony\native'
$llvmDir = Join-Path $nativeDir 'llvm\bin'
$env:GOPATH = 'D:\Bettbox-Toolchain\go-cache'
$env:GOPROXY = 'https://goproxy.cn,direct'
$env:CGO_ENABLED = '1'
$env:GOOS = 'android'
$env:GOARCH = 'arm64'
$env:CC = "$(Join-Path $llvmDir 'clang.exe') --target=aarch64-linux-ohos --sysroot=$(Join-Path $nativeDir 'sysroot')"
$env:CGO_CFLAGS = "-I$rootDir/tool/ohos_compat"
$env:CGO_LDFLAGS = "-L$buildDir/compat_lib"
New-Item -ItemType Directory -Path "$buildDir\compat_lib", "$rootDir\ohos\entry\libs\arm64-v8a" -Force | Out-Null
& (Join-Path $llvmDir 'llvm-ar.exe') rcs "$buildDir\compat_lib\liblog.a"
Push-Location $coreDir
try {
    $gvisorDir = & $Go list -m -f '{{.Dir}}' github.com/metacubex/gvisor
    if ($LASTEXITCODE -ne 0) { throw 'Go dependency resolution failed.' }
    if ([string]::IsNullOrWhiteSpace($gvisorDir)) {
        & $Go mod download github.com/metacubex/gvisor
        if ($LASTEXITCODE -ne 0) { throw 'gVisor download failed.' }
        $gvisorDir = & $Go list -m -f '{{.Dir}}' github.com/metacubex/gvisor
    }
    $patchedGvisor = Join-Path $buildDir 'gvisor'
    New-Item -ItemType Directory -Path $patchedGvisor -Force | Out-Null
    Copy-Item -Path "$gvisorDir\*" -Destination $patchedGvisor -Recurse -Force
    Get-ChildItem -LiteralPath $patchedGvisor -File -Recurse | ForEach-Object { $_.IsReadOnly = $false }
    & 'C:\Program Files\Git\usr\bin\patch.exe' --no-backup-if-mismatch -d $patchedGvisor -p1 -i "$coreDir\patches\gvisor-ohos-fstat.patch"
    if ($LASTEXITCODE -ne 0) { throw 'gVisor HarmonyOS adaptation failed.' }
    $modFile = Join-Path $coreDir '.ohos_core.mod'
    Copy-Item -LiteralPath "$coreDir\go.mod" -Destination $modFile -Force
    & $Go mod edit "-modfile=$modFile" "-replace=github.com/metacubex/gvisor=$patchedGvisor"
    & $Go build -mod=mod "-modfile=$modFile" -trimpath '-ldflags=-w -s -extldflags "-Wl,-z,max-page-size=16384"' '-tags=with_gvisor,ohos,netgo' -buildmode=c-shared -o "$rootDir\ohos\entry\libs\arm64-v8a\libclash.so"
    if ($LASTEXITCODE -ne 0) { throw 'Mihomo HarmonyOS build failed.' }
} finally {
    Pop-Location
}
