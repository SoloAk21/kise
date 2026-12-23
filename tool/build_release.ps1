# Builds the release: one APK per CPU type, the universal APK and the app bundle, checks that none has
# a network permission, and writes them to dist/<version>/ with SHA256SUMS.txt.
# Signing: put android/key.properties next to your keystore (see README). Without it the
# build is signed with the debug key, which is fine for testing but not for publishing.
$ErrorActionPreference = "Stop"
$flutter = if ($env:FLUTTER) { $env:FLUTTER } else { "flutter" }

& $flutter test
if ($LASTEXITCODE -ne 0) { throw "tests failed" }
& $flutter analyze
if ($LASTEXITCODE -ne 0) { throw "analyze failed" }

# A million new messages every time (about a minute on four cores): one read wrongly, a gap in a balance
# missed or a false alarm too many, and there is no release.
$dart = Join-Path (Split-Path (Get-Command $flutter).Source) 'cache\dart-sdk\bin\dart.exe'
New-Item -ItemType Directory -Force build | Out-Null
& $dart compile exe tool/sms_stress.dart -o build/sms_stress.exe
if ($LASTEXITCODE -ne 0) { throw "sms_stress did not compile" }
& build/sms_stress.exe 1000000 (Get-Random -Minimum 1000 -Maximum 1000000)
if ($LASTEXITCODE -ne 0) { throw "messages were read wrongly (above); the seed in the first line repeats the run" }

# Version codes: 10000 + build * 10 + CPU digit (universal 0, armeabi-v7a 1, arm64-v8a 2, x86_64 4).
# Any file of a newer build updates any file of an older one, whichever was installed, and within a
# build a CPU-specific APK updates the universal one. The old scheme (CPU * 1000 + build, universal
# 5000 + build) put the universal file above every split one, so a phone with the universal APK
# refused the arm64 APK as an older version. Every code here is above 5000 + build until build 4000.
$build = [int]((Select-String -Path pubspec.yaml -Pattern '^version:\s*\S+\+(\d+)').Matches[0].Groups[1].Value)
$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*([^+\s]+)').Matches[0].Groups[1].Value
$base = 10000 + $build * 10
$out = "dist/$version"
New-Item -ItemType Directory -Force $out | Out-Null
$common = @('--release', '--obfuscate', '--split-debug-info=build/symbols')

# Each CPU-specific APK is its own build so it can carry its own version code.
$targets = [ordered]@{
  'universal'   = @{ digit = 0; platform = $null }
  'armeabi-v7a' = @{ digit = 1; platform = 'android-arm' }
  'arm64-v8a'   = @{ digit = 2; platform = 'android-arm64' }
  'x86_64'      = @{ digit = 4; platform = 'android-x64' }
}
foreach ($name in $targets.Keys) {
  $t = $targets[$name]
  $buildArgs = $common + @("--build-number=$($base + $t.digit)")
  if ($t.platform) { $buildArgs += "--target-platform=$($t.platform)" }
  & $flutter build apk @buildArgs
  if ($LASTEXITCODE -ne 0) { throw "build $name failed" }
  & "$PSScriptRoot\check_manifest.ps1" "build/app/outputs/flutter-apk/app-release.apk"
  if ($LASTEXITCODE -ne 0) { throw "manifest check failed ($name)" }
  Copy-Item build/app/outputs/flutter-apk/app-release.apk "$out/kise-$version-$name.apk" -Force
}

& $flutter build appbundle @common "--build-number=$base"
if ($LASTEXITCODE -ne 0) { throw "app bundle build failed" }
Copy-Item build/app/outputs/bundle/release/app-release.aab "$out/kise-$version.aab" -Force

Get-ChildItem $out -File | Where-Object { $_.Extension -in '.apk', '.aab' } | Sort-Object Name | ForEach-Object {
  "$((Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower()) *$($_.Name)"
} | Set-Content "$out/SHA256SUMS.txt" -Encoding ascii
Write-Host "Built $out (version codes $base-$($base + 4))" -ForegroundColor Green
