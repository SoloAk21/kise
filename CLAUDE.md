# Kise — notes for Claude

Kise (ኪሴ, "my pocket") is a private, offline money tracker for Ethiopian bank and wallet SMS.
Flutter, Android only. GPL-3.0-or-later.

## Hard rules
- **Everything stays on the device.** No backend, no developer server, no third-party services:
  no Firebase, analytics, crash reporting, ads, cloud SDKs or HTTP clients. The manifest has no
  `INTERNET` permission and `tool/check_manifest.ps1` fails the build if one appears.
  Google backup is Android's own backup service copying one already-encrypted file
  (`files/cloud/kise-latest.kise`) plus, in automatic mode, its random key `files/cloud/kise-key`
  (only with `requireFlags="clientSideEncryption"`, i.e. Google's end-to-end encrypted backup);
  keep `res/xml/*backup*` rules limited to those two files.
- Never read, print or commit `android/key.properties`, `*.jks` or `*.keystore` (denied in
  `.claude/settings.json`, ignored by git). Losing the release key means no more updates.
- New native capabilities go in our own Kotlin (`android/app/src/main/kotlin/.../MainActivity.kt`),
  not third-party plugins that touch SMS, keys or files.
- UI ("brand" design, Truecaller-like; full spec in `DESIGN.md`): follows the phone's light/dark setting unless
  Settings > General > Appearance picks one (stored in the key file, `AppState.themeMode`). Dark: black page,
  charcoal cards with no outline (`Group`, `kRadius`), white text. Kise green (theme `primary`, `positiveOf`) for
  money in, selected chips/segments, buttons and the selected tab; red (`negativeOf`) for every money-out
  amount, fee and warning; the logo's green gradient (`Kc.brand`, white text `Kc.onBrand`) only on the Home balance
  card and the pop-up card. No gold or metallic gradients. Bottom bar: icon in a
  green-tinted pill + label. Sentence-case section titles. No shadows, except the Wallets bank cards
  (`BankCard` in `lib/ui/bank_card.dart`: each bank's colour, soft drop, 3D carousel).
  Every user-facing string goes in all five ARB files: `lib/l10n/app_en.arb`, `app_am.arb`, `app_om.arb`,
  `app_ti.arb`, `app_so.arb` (a test checks). Write each language as people speak it, never word for word;
  Amharic uses the polite እርስዎ. Language list: `lib/core/languages.dart`. Brand guide: `brand/BRAND.md`.
- Publishing (Play Store, F-Droid, public GitHub) needs the owner's explicit go-ahead.

## Facts
- Package / applicationId: `io.github.soloak21.kise`; minSdk 24, target/compile from Flutter.
- Flutter 3.50.3 at `C:\Users\Hp\fvm\versions\3.50.3\flutter\bin` (add to PATH; `flutter --version` can hang).
- Flutter 3.47+ deprecates `package:flutter/material.dart`: import `package:material_ui/material_ui.dart`.
- Database: SQLite3MultipleCiphers (ChaCha20), key wrapped by Android Keystore (optionally a passphrase).
  Schema version in `lib/data/database.dart`; add a step to `_migrate` and to `columnDefaults` for every change.
- Calendar: `activeCalendar` (Gregorian/Ethiopian) drives month boundaries in `core/analytics` and
  date labels in `ui/theme.dart`. `amountsHidden` masks every `money()`/`compact()` output.

## Shared helpers (use these, don't re-write them)
- Pages: `openPage(context, page)` (records open pages in `Resume`, so after an auto-lock within 5 min the Shell reopens the same tab and pages); logo: `KiseLogo`, sewn together at a cold start by `LaunchCover` (its first frame must match `res/drawable/launch_circle.xml`); faint card logos: `assets/marks/`, made from `assets/providers/` by `tool/make_marks.py`; Settings areas: `SettingsScreen(page: SettingsPage.x)`; names: `providerName(id, lang)` (everyday short name: CBE, Telebirr, BoA), `providerFullName`, `accountLabel`, `initialsOf`; badges: `ProviderBadge`.
- Dates: `daysBetween`, `dayStart`, `weekStart`, `monthStartIn`/`monthEndIn`, `addMonths` (`core/calendar`).
- Money: `money()` / `compact()`; digits are tabular in every theme text style, so don't add `fontFeatures`.
- Totals and lookups: `AppState.netWorth`, `fundedAccounts`, `category(id)`, `account(id)`,
  `detectedRecurring`, `peopleSummary` (cached per data change).
- Database: `inTransaction(db, () { ... })` for multi-statement writes; settings via `get/set/deleteSetting`.
  UI and AppState never run SQL directly.
- Screen lock: `Native.autoBackupOk()` (Android 9+ with a secure lock; Google backup needs it, no passphrase), `Native.openLockSettings()`.
- Exports go through `askExportLock` + `saveExport` (`lib/ui/export_lock.dart`; formats in `lib/core/export/locked_files.dart`), never
  straight to `Native.saveFile`. `Statement.kt` draws the branded PDF; `xlsxFromRows` adds the logo, title and styles.
- Widgets: `SwitchTile`/`Toggle` (compact switches; never `SwitchListTile`), `StatusCard`, `StepsTile`,
  `RingLines` (the Kise ring pattern), `FitAmount`/`FitLine` (amounts never overflow), `EmptyState`.
- Backups: one random key (`files/cloud/kise-key`, `AppState._backupKey`) locks every backup; no passphrase. An optional
  backup password + recovery key seal that same key (`BackupLock` in the header); replacing either replaces the key
  (`_replaceBackupKey`, old ones kept in `old_backup_secrets`). Kise must never store the password or recovery key.
  `Native.saveFile` must get the real MIME type, or duplicates get names like `x.pdf (1)`.
- Long lists use `ListView.builder`. Heavy crypto/compression runs in `Isolate.run`.

- Home-screen widget `KiseWidget.kt` shows text `AppState._syncWidget` formats (masked when amounts
  are hidden); widget, app shortcuts (`res/xml/shortcuts.xml`) and budget alerts pass `kise_action`
  ("add"/"plan") that `Shell` takes via `Native.takeAction`. Release builds use
  `--obfuscate --split-debug-info=build/symbols`; bank logos are WebP.
- Pop-up card: `PopupCard.kt` + `res/layout/kise_popup.xml`, a brand-green overlay (SYSTEM_ALERT_WINDOW, opt-in in
  Settings) shown by the SMS receiver; skipped on the lock screen, screen off or hidden amounts.
  Scam and fake-payment warnings: `Scam.kt` (pure Kotlin, no Android imports).
- Whose account: `AppState.autoWhose` runs after every scan. `Repository.splitForeign` moves messages greeting
  someone else out of the person's accounts (wallets into a `@name`-keyed account, never merged or matched by
  `accountFor`); `guessWhose` files business/joint/someone else's without asking. `apart` (business, other, or
  joint not switched on) keeps an account out of net worth, budgets, reports and exports. `whoseQuestions` and
  `unnamedAccounts` are only "Confirm" marks in Wallets; a person's choice (`whose_by_user_<id>`) is never overridden.
  `dropAccount` deletes someone else's account and lists it in `dropped_accounts`, which `importSms` and
  `SmsAlerts.kt` skip. New per-account settings go in `Repository.accountSettings`.
- Balance check: `core/analytics/balance_check.dart` puts messages in the bank's order and finds gaps (derived, never
  stored); `data/balance_repair.dart` books an answer as a manual transaction marked `gap_fill_<id>`, taken back when the
  real message arrives. Transaction numbers carry their day: `core/sms/reference.dart`.
- Categories: always file through `Repository.fileTx` (`data/filing.dart`), never `updateTx`. `transactions.filed`: 0 Kise,
  1 the person for this payee (`payeeKey`), 2 only this one; Kise never changes 1 or 2. `reasonOf` reads the typed reason.
- SMS alerts: `SmsAlerts.kt` (receiver + notification, reads only `kise_alerts` prefs that
  `AppState.syncAlerts` writes); live import via a ContentObserver calling `sms.changed`.

- OTPs: every message passes `isCodeMessage`/`maskCodes` (`core/sms/secret_codes.dart`) before it is stored; keep it that way.
- Trust pages: `SafetyScreen` ("Is Kise safe?"), `UnreadableScreen` (key lost), `showPaymentCheck`. Official signer SHA-256 is in README.md.

## Layout
`lib/core` pure Dart (sms parsers, analytics, calendar, backup crypto, csv) · `lib/data` schema + repository ·
`lib/platform` MethodChannel wrappers · `lib/security` key manager · `lib/ui` screens · `test/` unit tests.

## Commands (PowerShell)
```
flutter pub get
flutter analyze
flutter test
flutter build apk --release                      # R8 + resource shrinking are on
dart compile exe tool/sms_stress.dart -o build/sms_stress; build/sms_stress 1000000 7   # millions of made-up messages, every core
powershell -File tool/check_manifest.ps1         # fails on any network permission
powershell -File tool/build_release.ps1          # all of the above, writes dist/<version>/ + SHA256SUMS
```
Emulator testing: build with `--dart-define=KISE_SCREENSHOTS=true` (release builds set FLAG_SECURE),
seed SMS with `bash tool/emu_seed_sms.sh`. See README "Testing on an emulator".

## Design references (dev tools only, nothing ships in the app)
- `DESIGN.md` (root) is the design system in the google-labs `design.md` format; keep it in step with
  `lib/ui/theme.dart` and check it with `npx @google/design.md lint DESIGN.md`.
- `docs/design-references/` (git-ignored, local clones): `awesome-design-md` (DESIGN.md templates),
  `awesome-design-systems`, `open-design`, `penpot` (Penpot MCP server + plugin). Read for ideas, never import code.
- Mobile skills (security review, release and permissions audits, Flutter checks) live in `.claude/skills/`; see `.claude/skills/THIRD_PARTY.md`. Run their audits before a release.
- Design skills live in `.claude/skills/` (Impeccable, UI UX Pro Max, Emil Kowalski, dimensional-drawing)
  and as `designer-skills` plugins in `.claude/settings.json`. Most target web; translate their advice
  to Flutter and to the rules above. MCP: `mobbin` (OAuth via `/mcp`) and `penpot` (local, start it first) in `.mcp.json`.
