# Kise (ኪሴ, "my pocket")

A private money tracker for Ethiopia. Kise reads the transaction SMS your bank and wallet
already send you (CBE, telebirr, Awash, Dashen, Bank of Abyssinia, M-PESA and more) and turns
them into balances, budgets, saving goals and reports, **entirely on your phone**.

* **No internet permission.** The app physically cannot send data anywhere.
* **No account, no server, no analytics, no ads, no proprietary SDKs.**
* **Encrypted at rest:** the whole database is encrypted (SQLite3MultipleCiphers, 256-bit key)
  and the key is held by the Android Keystore, optionally also by a passphrase you type.
* **Your backups, your cloud:** encrypted `.kise` backups (Argon2id + AES-256-GCM) that you
  save to phone storage, Google Drive, Nextcloud or any storage app, with an optional password and
  recovery key. PDF, Excel, CSV and JSON exports can be locked with a password too. Automatic backups to a folder you choose are supported.
* **See where you stand:** net worth across every bank and wallet, how long your money lasts at your
  current pace, what you can spend today under a monthly cap, recurring payments, and who you send
  money to most.
* **Gregorian or Ethiopian calendar**, and a one-tap switch that hides every amount.
* **English, Amharic, Afaan Oromoo, Tigrinya and Somali.**
* **Free software:** GPL-3.0-or-later.

## Download

Get the newest APK from [Releases](https://github.com/SoloAk21/kise/releases/latest). Most phones
want `kise-<version>-arm64-v8a.apk`; older 32-bit phones `armeabi-v7a`; if unsure, `universal`.
Each one installs over an earlier Kise as an update (same signing key), and `SHA256SUMS.txt`
lets you check the file you downloaded.

Every official Kise is signed with one certificate. Compare its SHA-256 with the one your copy shows
in **Settings > Is Kise safe?**:

```
15D5 8B53 39DD 4632 6F46 133D 96CC E989 2C85 9286 39AC F42C BBF9 A9AD D3C4 4390
```

Get Kise only from this page. A copy sent on Telegram, or one that shows another signature or asks
for internet access, is not ours.

## Documentation

| Doc | What's in it |
|---|---|
| [docs/02-threat-model.md](docs/02-threat-model.md) | Assets, adversaries, mitigations, trust-boundary diagram |
| [docs/03-architecture.md](docs/03-architecture.md) | Stack, code layout, key management, backup format, schema |
| [docs/04-roadmap.md](docs/04-roadmap.md) | MVP scope and what comes next |
| [SECURITY.md](SECURITY.md) | How to report a vulnerability |
| [docs/USER_GUIDE.md](docs/USER_GUIDE.md) | User guide: setup, backup, new phone, fixes |
| [PRIVACY.md](PRIVACY.md) | Privacy policy |
| [brand/BRAND.md](brand/BRAND.md) | Brand guide and logo files |
| [docs/publishing.md](docs/publishing.md) | Play Store and F-Droid release steps |

## Build

Requirements: Flutter 3.50 stable (Dart 3.14), JDK 17, Android SDK 36 (installed automatically by the first build).

```powershell
flutter pub get
flutter test
flutter build apk --release
powershell -File tool/check_manifest.ps1   # fails if any network permission slipped in
```

`tool/build_release.ps1` does all of the above and writes `dist/kise-<version>.apk` plus a
SHA-256 checksum.

### Release signing

Create a keystore once and keep it **offline** (losing it means you can never ship an update
to existing installs):

```powershell
keytool -genkeypair -v -keystore $HOME\kise-release.jks -keyalg RSA -keysize 4096 -validity 10000 -alias kise
```

Then create `android/key.properties` (git-ignored):

```
storeFile=C:\\Users\\you\\kise-release.jks
storePassword=...
keyAlias=kise
keyPassword=...
```

Without `key.properties` the release build is signed with the debug key, which is fine for
trying the app but not for distribution.

## Testing on an emulator

1. Create and boot an emulator (any x86_64 image), then set a screen lock so app lock can be tested: `adb shell locksettings set-pin 1234`.
2. Build a test APK that allows screenshots (release builds block them with FLAG_SECURE):
   `flutter build apk --release --target-platform android-x64 --dart-define=KISE_SCREENSHOTS=true`
3. Install it with `adb install -r build/app/outputs/flutter-apk/app-release.apk`.
4. Send fictional bank messages: `bash tool/emu_seed_sms.sh` (7 transactions, one OTP and one notice that must be ignored).

Never ship a `KISE_SCREENSHOTS` build: it turns off screenshot blocking and writes Flutter errors to logcat.

## Adding a bank

Parsers live in `lib/core/sms/`. Add the sender IDs to `providers.dart`, then add a test with
the bank's real wording (with names and numbers replaced) to `test/parser_test.dart`. Most
banks need no new code: the shared rules handle "debited with ETB", "credited by … with",
service charge, VAT, the 5 % disaster levy and balances.

## Privacy, verified

The permissions in the built APK are `READ_SMS` and `RECEIVE_SMS` (bank messages and alerts),
`POST_NOTIFICATIONS`, `SYSTEM_ALERT_WINDOW` (the optional pop-up card), `USE_BIOMETRIC` and
`USE_FINGERPRINT` (added by AndroidX Biometric for Android 8/9). There is no network permission.
Check any APK yourself:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0\aapt2.exe" dump permissions kise.apk
```
