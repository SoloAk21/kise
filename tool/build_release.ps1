# Builds a release APK, verifies it has no network permission, and writes SHA-256 checksums.
# Signing: put android/key.properties next to your keystore (see README). Without it the
# build is signed with the debug key, which is fine for testing but not for publishing.
$ErrorActionPreference = "Stop"
$flutter = if ($env:FLUTTER) { $env:FLUTTER } else { "flutter" }

& $flutter test
if ($LASTEXITCODE -ne 0) { throw "tests failed" }
& $flutter analyze
if ($LASTEXITCODE -ne 0) { throw "analyze failed" }
# Obfuscated, with debug symbols kept out of the APK (smaller download; symbols stay in build/symbols).
& $flutter build apk --release --obfuscate --split-debug-info=build/symbols
if ($LASTEXITCODE -ne 0) { throw "build failed" }

& "$PSScriptRoot\check_manifest.ps1" "build/app/outputs/flutter-apk/app-release.apk"
if ($LASTEXITCODE -ne 0) { throw "manifest check failed" }

New-Item -ItemType Directory -Force dist | Out-Null
$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value -replace '\+', '-'
Copy-Item build/app/outputs/flutter-apk/app-release.apk "dist/kise-$version.apk" -Force
Get-FileHash "dist/kise-$version.apk" -Algorithm SHA256 | ForEach-Object { "$($_.Hash.ToLower())  kise-$version.apk" } |
  Set-Content "dist/kise-$version.apk.sha256" -Encoding ascii
Write-Host "Built dist/kise-$version.apk" -ForegroundColor Green
