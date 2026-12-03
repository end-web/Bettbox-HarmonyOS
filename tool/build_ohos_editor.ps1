param(
    [string]$RustHome = 'D:\soft\rust-1.100.0'
)

$ErrorActionPreference = 'Stop'
$rootDir = Split-Path $PSScriptRoot -Parent
$nativeDir = Join-Path $env:DEVECO_HOME 'sdk\default\openharmony\native'
$llvmDir = Join-Path $nativeDir 'llvm\bin'
$env:Path = "$RustHome\bin;$llvmDir;D:\Bettbox-Toolchain\mingw64\bin;C:\Program Files\Git\mingw64\bin;$env:Path"
$env:CARGO_HOME = 'D:\Bettbox-Toolchain\cargo-cache'
$env:CARGO_TARGET_DIR = 'D:\Bettbox-Toolchain\code-forge-target'
$env:CARGO_TARGET_AARCH64_UNKNOWN_LINUX_OHOS_LINKER = Join-Path $llvmDir 'clang.exe'
$env:CARGO_TARGET_AARCH64_UNKNOWN_LINUX_OHOS_RUSTFLAGS = "-C link-arg=--target=aarch64-linux-ohos -C link-arg=--sysroot=$(Join-Path $nativeDir 'sysroot') -C link-arg=-Wl,-z,max-page-size=16384"
$env:CC_aarch64_unknown_linux_ohos = Join-Path $llvmDir 'clang.exe'
$env:AR_aarch64_unknown_linux_ohos = Join-Path $llvmDir 'llvm-ar.exe'
$env:CFLAGS_aarch64_unknown_linux_ohos = "--target=aarch64-linux-ohos --sysroot=$(Join-Path $nativeDir 'sysroot')"
$env:LIBCLANG_PATH = $llvmDir
$env:BINDGEN_EXTRA_CLANG_ARGS = "--target=aarch64-linux-ohos --sysroot=$($nativeDir.Replace('\', '/'))/sysroot -I$($nativeDir.Replace('\', '/'))/sysroot/usr/include -I$($nativeDir.Replace('\', '/'))/sysroot/usr/include/aarch64-linux-ohos"
$env:CARGO_HTTP_PROXY = 'http://127.0.0.1:7890'
$env:CARGO_HTTP_SSL_REVOKE = 'false'
& (Join-Path $RustHome 'bin\cargo.exe') build --manifest-path "$rootDir\plugins\code_forge\rust\Cargo.toml" --target aarch64-unknown-linux-ohos --release
if ($LASTEXITCODE -ne 0) { throw 'Code Forge HarmonyOS build failed.' }
New-Item -ItemType Directory -Path "$rootDir\ohos\entry\libs\arm64-v8a" -Force | Out-Null
Copy-Item -LiteralPath "$env:CARGO_TARGET_DIR\aarch64-unknown-linux-ohos\release\libcode_forge.so" -Destination "$rootDir\ohos\entry\libs\arm64-v8a\libcode_forge.so" -Force
