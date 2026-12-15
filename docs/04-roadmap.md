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

## Milestone 1.3 (v1.3.0) — done
- Production audit (docs/05-audit-1.3.md): security hardening, performance, brand badges, compact layouts,
  tablet/landscape and large-font support.

## Milestone 1.2 (v1.2.0) — done
- [x] Home: net worth with per-wallet bar and month-to-date change, hide-amounts toggle,
      runway ("N weeks until broke at X/day"), "Today you can spend" / "Spent without a budget",
      Day / Week / Month period cards
- [x] Wallets screen grouped by bank, per-account history, cash counting by birr note
- [x] Recurring tab: detected payments with match %, confirm / dismiss, manual entries, upcoming on Home
- [x] Plan: overall monthly spending cap, balance-linked goals (emergency fund), suggestions from
      your own spending, near limit / on track / achieved summary
- [x] People: totals sent to and received from each counterparty
- [x] Ethiopian calendar option (labels and month boundaries), JSON export with a plain-text warning
- [x] Schema v2 with in-place migration; older backups still restore

## Milestone 1.4 — done
- [x] Official logos for all 27 banks and wallets (`assets/providers/`, sources in its README)
- [x] Live: alert when a bank SMS arrives (app closed), live import while open
- [x] Google backup through Android's own backup service (one encrypted file), restore offer on a new phone
- [x] Restore on a new phone reads that phone's inbox again: no doubles, nothing lost
- [x] Parser: amount before currency, Dr/Cr, deposits; unrecognised messages re-read on every import
- [x] Only the user's own accounts are created (never the sender's account on money in)
- [x] Categories learned per person; whole-word keyword hints (more Ethiopian merchants)

## Milestone 1.5 — done
- [x] Equb and Idir groups: rounds paid, next payment, pot and my turn
- [x] Loans: lent / borrowed, due dates, repayments, overdue
- [x] Category budgets can carry unspent money into the next month
- [x] Reports: month summary (share of income kept, change from last month), month-end forecast,
      bank fees this year
- [x] Activity filters: account and amount range
- [x] Home warns when there has been no backup for 7 days
- [x] Unrecognised messages can be copied with names, numbers and references removed
- [x] Schema v3 with in-place migration; older backups still restore

## Milestone 2 — P1
- Reminders for recurring payments (local notifications only)
- More providers: Zemen, Wegagen, Coop Bank of Oromia, Hibret, Abay, Enat, Nib, Bunna, Apollo, Ebirr (needs real sample messages from users, via the redacted copy on Unrecognised messages)
- Parser definitions as data (JSON) so new formats can ship without code changes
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
