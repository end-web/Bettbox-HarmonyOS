# Bettbox 1.20.4 HarmonyOS port

This workspace ports mainline 1.20.4+2026120101 to HarmonyOS, using the native integration from community PR #403 as its starting point. The nine upstream commits through December 3, 2026, 09:19 China Standard Time are integrated.

## Delivered build

- Target: Mate 80, HarmonyOS 7, ARM64, SDK API 26.
- Bundle: `com.appshub.bett_box`.
- Build mode: Release (Dart AOT), unsigned.
- Output: `dist/Bettbox-1.20.4-HarmonyOS-arm64-release-unsigned.hap`.
- Device installation requires signing through the user's sideloading workflow. Release performance and VPN traffic verification on the phone remain pending.

Earlier packages remain in `dist`, and the 1.20.3 Release is available in GitHub release history. Use the 1.20.4 Release output listed above for daily use.

## Implemented integration

- Mainline Flutter UI and Go core, with HarmonyOS platform branches in the vendored Material and Cupertino UI packages.
- VPN extension, native descriptor transfer, gVisor TUN with MTU 1480, and ARM64 `libclash.so`.
- ARM64 Rust Code Forge library with QuickJS bindings for OHOS.
- Local configuration import/export, QR image import, system QR scanning, subscription URL activation, and screen wake lock.
- Clipboard permission declaration and purpose text enable the Flutter HarmonyOS authorization flow for subscription and configuration imports.
- Native ArkUI floating Tabs use the API 26 immersive material, system symbols, application theme colors, and the existing page selection and reselect actions. Flutter hybrid composition embeds the bar within the page layout and overlay hierarchy.
- On HarmonyOS, page content is clipped at the floating capsule's lower edge. The bottom safe area shows the page background, while the capsule retains its immersive material and existing position. The clip preserves the page's layout dimensions and scroll padding.
- HarmonyOS mobile headers use a static translucent gradient and a fine highlight across the existing status-bar and title-bar area. Theme surface colors provide light and dark appearances. A single decorated background provides the frosted look while retaining the existing layout and update behavior.
- HarmonyOS preferences, storage paths, URL launching, package information, and public device information.
- Mobile dashboard settings, VPN status and controls, node and iPerf scanner entry points, and touch selection in Code Forge.
- Background navigation, explicit exit cleanup, VPN extension stop events, and core foreground synchronization.
- Physical network DNS synchronization, network change events, and IPv6 routes controlled by the IPv6 setting.
- Foreground refresh continues on HarmonyOS while the application is visible and temporarily inactive, including dashboard data, connection lists, and automatic update tasks.
- Upstream YAML long-key output and small-window message overlay fixes, with desktop TUN shutdown, Android installer, and Windows signing changes retained in their platform branches.

HarmonyOS displays gVisor and MTU 1480 as fixed values. Settings and search expose the implemented platform capabilities; desktop tray controls, smart auto-stop, system time writes, and system proxy controls retain their supported platform scope.

Compilation establishes build compatibility. Runtime behavior on the target phone awaits sideloading. Android-specific platform features retain their platform scope.

## Local toolchain

- DevEco Studio: `D:\soft\DevEcoStudio-26.0.0-Release`, SDK 26.0.0.105.
- Flutter: `D:\Bettbox-Toolchain\flutter-ohos`, 3.47.9-ohos-1.0.0.
- Go: `D:\Bettbox-Toolchain\go`, 1.26.0.
- Rust: `D:\soft\rust-1.100.0`, OHOS ARM64 target.
- Package caches and native build output: `D:\Bettbox-Toolchain`.
- Build scripts use the local proxy at `127.0.0.1:7890` and the Flutter mirror configured in `tool/ohos_env.ps1`.

## Build commands

Run from PowerShell:

```powershell
Set-Location D:\Bettbox-HarmonyOS
& .\tool\build_ohos_hap.ps1
```

This command builds the unsigned Release HAP, commits the current project changes, pushes the branch to `end-web/Bettbox-HarmonyOS`, and uploads the package to a new GitHub Release. GitHub CLI uses the signed-in account. Each release uses an `ohos-<version>-<date>-<time>` tag, preserving previous downloads.

The private repository and package downloads are available to authorized GitHub accounts:

- Repository: https://github.com/end-web/Bettbox-HarmonyOS
- Latest package: https://github.com/end-web/Bettbox-HarmonyOS/releases/latest
- Release history: https://github.com/end-web/Bettbox-HarmonyOS/releases

`origin` points to this private repository. `upstream` retains the original Bettbox repository. Installation packages are attached to Releases; the source repository keeps the application code and build scripts. Local environment files and signing materials stay in the local workspace.

The HAP script uses the existing native libraries in `ohos/entry/libs/arm64-v8a`. Rebuild those libraries after editing Go or Rust sources:

```powershell
& .\tool\build_ohos_core.ps1
& .\tool\build_ohos_editor.ps1
& .\tool\build_ohos_hap.ps1
```

The Windows ARM64 AOT compiler comes from the official `3.47.4-ohos-1.0.4` release asset `ohos-arm64-release-windows-x64.zip` (Dart 3.13.3). The local Flutter SDK's `bin/internal/dart-sdk-url.ohos` maps `ohos-arm64-release/windows-x64.zip` to this asset. Keep this mapping when reinstalling the SDK:

```text
ohos-arm64-release/windows-x64.zip:https://atomgit.com/oh-flutter/flutter_flutter/releases/download/3.47.4-ohos-1.0.4/ohos-arm64-release-windows-x64.zip
```

The build uses `--release --no-codesign --no-tree-shake-icons`. Full icon fonts are retained because the bundled icon-subsetting tool has a separate runtime compatibility issue. Dart code uses AOT compilation; Go and Rust libraries use optimized builds.

The publishing script is `tool/publish_ohos_release.ps1`. It also accepts an existing package through `-PackagePath`, its application version through `-Version`, and optional release notes through `-NotesFile`.

Each completed update is published with its source and HAP package. Device execution remains a separate step in the sideloading workflow.
