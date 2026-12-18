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
# The universal APK's version code is 5000 + build: split APKs are 1000/2000/4000 + build (one per
# CPU type), so a plain build number would rank the universal file below a split one already on the
# phone and Android would refuse it as an older version.
$build = [int]((Select-String -Path pubspec.yaml -Pattern '^version:\s*\S+\+(\d+)').Matches[0].Groups[1].Value)
& $flutter build apk --release --obfuscate --split-debug-info=build/symbols --build-number=$(5000 + $build)
if ($LASTEXITCODE -ne 0) { throw "build failed" }

& "$PSScriptRoot\check_manifest.ps1" "build/app/outputs/flutter-apk/app-release.apk"
if ($LASTEXITCODE -ne 0) { throw "manifest check failed" }

New-Item -ItemType Directory -Force dist | Out-Null
$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value -replace '\+', '-'
Copy-Item build/app/outputs/flutter-apk/app-release.apk "dist/kise-$version.apk" -Force
Get-FileHash "dist/kise-$version.apk" -Algorithm SHA256 | ForEach-Object { "$($_.Hash.ToLower())  kise-$version.apk" } |
  Set-Content "dist/kise-$version.apk.sha256" -Encoding ascii
Write-Host "Built dist/kise-$version.apk" -ForegroundColor Green
