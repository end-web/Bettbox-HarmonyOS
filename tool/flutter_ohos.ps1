. "$PSScriptRoot\ohos_env.ps1"
& "$env:FLUTTER_ROOT\bin\cache\dart-sdk\bin\dart.exe" "--packages=$env:FLUTTER_ROOT\packages\flutter_tools\.dart_tool\package_config.json" "$env:FLUTTER_ROOT\packages\flutter_tools\bin\flutter_tools.dart" @args
exit $LASTEXITCODE
