# Fails if the merged release manifest of the built APK asks for any network permission.
# Usage: powershell -File tool/check_manifest.ps1 [path-to-apk]
param([string]$Apk = "build/app/outputs/flutter-apk/app-release.apk")

$ErrorActionPreference = "Stop"
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { "$env:LOCALAPPDATA\Android\Sdk" }
$aapt = Get-ChildItem "$sdk\build-tools" -Directory | Sort-Object Name -Descending |
  ForEach-Object { Join-Path $_.FullName "aapt2.exe" } | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $aapt) { throw "aapt2 not found in $sdk\build-tools" }
if (-not (Test-Path $Apk)) { throw "APK not found: $Apk" }

$perms = & $aapt dump permissions $Apk
Write-Host "Permissions in $Apk :"
$perms | ForEach-Object { Write-Host "  $_" }

$forbidden = @("android.permission.INTERNET", "android.permission.ACCESS_NETWORK_STATE",
  "android.permission.ACCESS_WIFI_STATE", "com.google.android.gms.permission.AD_ID")
$bad = $forbidden | Where-Object { ($perms -join "`n") -match [regex]::Escape($_) }
if ($bad) {
  Write-Error "Forbidden permission(s) found: $($bad -join ', ')"
  exit 1
}
Write-Host "OK: no network permissions." -ForegroundColor Green
