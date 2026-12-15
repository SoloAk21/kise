# 4. Roadmap

Priorities: P0 = MVP (in this release), P1 = next, P2 = later.

## Milestone 1: MVP (v1.0) — P0
- [x] Design docs: odit study, threat model, architecture, backup format
- [x] Parser engine with providers: CBE, telebirr, CBE Birr, Bank of Abyssinia, Awash, Dashen, M-PESA, plus a generic "debited/credited" fallback for other banks
- [x] Encrypted local database, Keystore-wrapped key, optional passphrase mode
- [x] App lock (biometric / device credential), FLAG_SECURE
- [x] SMS import (first scan + on every app resume), dedupe, "Unrecognised" review list
- [x] Dashboard: total balance, per-account balances, month in/out, fees paid
- [x] Transactions: list, search, filter, detail, edit category/note, exclude, delete, manual add
- [x] Categories with rules ("always put ETHIO TELECOM in Airtime")
- [x] Monthly budgets per category with progress bars
- [x] Saving goals
- [x] Reports: 6-month in/out bars, category breakdown, fees and VAT
- [x] Encrypted backup/restore (`.kise`) to any location, scheduled auto-backup to a chosen folder
- [x] CSV export
- [x] English and Amharic UI
- [x] No `INTERNET` permission, verified by a build check
- [x] Unit tests: parsers, crypto/backup, repository on encrypted DB, analytics

## Milestone 2 — P1
- Recurring payment detection with reminders (local notifications only)
- More providers: Zemen, Wegagen, Coop Bank of Oromia, Hibret, Abay, Enat, Nib, Bunna, Apollo, Ebirr (needs real sample messages from users; add a "share an unrecognised message as a redacted template" helper that copies to clipboard, never uploads)
- Parser definitions as data (JSON) so new formats can ship without code changes
- Re-parse all stored raw SMS after a parser update
- Home-screen widget for balance (opt-in, hides amounts by default)
- Reproducible build + F-Droid metadata (`fastlane/metadata/android`)

## Milestone 3 — P2
- WebDAV backup as a separate opt-in flavour (adds `INTERNET`, clearly labelled)
- Device-to-device transfer over local Wi-Fi/QR (encrypted, no server)
- Split transactions, multi-currency (USD accounts)
- iOS build: manual entry + receipt OCR (on-device) + backups, sharing the same `.kise` format
- Independent security review of crypto and key handling

## Release process
1. `flutter test` and `flutter analyze` clean.
2. `tool/build_release.ps1`: builds the APK, then fails if the merged manifest contains `INTERNET`.
3. Sign with the project's release key (kept offline by the maintainer; never in the repo).
4. Publish checksums next to the APK. Publishing to Play Store / F-Droid / public GitHub is a maintainer decision.
