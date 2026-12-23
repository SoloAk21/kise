# Security policy

Kise handles financial data, so security reports are taken seriously.

## Reporting

Please report vulnerabilities privately to the maintainer through the repository's private
vulnerability reporting ("Security" tab → "Report a vulnerability") rather than a public issue.
Include steps to reproduce and the app version.

## Scope

In scope: the SMS parser, the encrypted database and key handling (`lib/security`,
`lib/data/database.dart`, `MainActivity.kt`), the backup format (`lib/core/backup`), and any
way to make the app send data off the device.

Out of scope: rooted devices, a compromised OS, and physical access to an unlocked phone with
the app open (see `docs/02-threat-model.md` §2.4).

## Design summary

* No `INTERNET` permission (checked on every release build by `tool/check_manifest.ps1`).
* Database: SQLite3MultipleCiphers (ChaCha20-Poly1305), random 256-bit key, wrapped by a
  non-exportable Android Keystore AES-256-GCM key; optional Argon2id passphrase layer.
* Backups: Argon2id (64 MiB, t=2, p=1; about 1.4 s on a desktop, a few seconds on a phone) → AES-256-GCM, header authenticated as AAD.
* Exports: optional password lock with AES-256 for PDF, Excel, CSV and JSON (`lib/core/export`).
