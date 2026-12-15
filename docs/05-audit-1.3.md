# Production audit — v1.3.0 (2026-12-15)

Scope: every file under `lib/`, `MainActivity.kt`, the manifest, Gradle config and the release build.
Checked on the `kise_test` emulator (Android 16): cold start, restart, phone, large font (150 %),
landscape, wallets, cash count, people, hide amounts, Ethiopian calendar.

## Security

| # | Finding | Severity | Status |
|---|---------|----------|--------|
| S1 | `_open` wiped the database key before using it, so new databases were encrypted with an all-zero key and failed to open after a restart (fixed in 1.2.0; affected databases are re-keyed on first open) | Critical | Fixed |
| S2 | Keystore wrap/unwrap ran on the UI thread (StrongBox can take hundreds of ms: jank or ANR) | Medium | Fixed: background executor |
| S3 | Backup import read the whole file into memory before the size check (OOM with a huge file) | Medium | Fixed: streamed, 64 MB cap |
| S4 | No tapjacking protection on PIN/passphrase/confirm screens | Low | Fixed: `filterTouchesWhenObscured` |
| S5 | Deleted rows stayed in free database pages until overwritten | Low | Fixed: `PRAGMA secure_delete = ON` |
| S6 | "Erase all data" deleted table by table without a transaction (could stop half-way) | Low | Fixed: one transaction |
| S7 | App lock is enforced in the app; the Keystore key itself is not bound to user authentication | Info | Documented. Binding it would lock users out after a fingerprint change and needs a migration; revisit for 2.0 |
| S8 | JSON export is unencrypted | Info | By design; the app warns before exporting |

Confirmed good: no INTERNET permission (checked at build), no logging of app data, cleartext off,
`allowBackup=false`, FLAG_SECURE by default, Argon2id (64 MiB, t=2) with sane bounds on imported headers,
AES-GCM with authenticated headers, parameterised SQL everywhere (table/column names come from constants only),
clipboard secrets marked sensitive and cleared after 60 s, release key files git-ignored and denied to Claude.

## Performance

| Finding | Fix |
|---------|-----|
| `MaterialApp` rebuilt both themes (`ColorScheme.fromSeed`) on every state change | Themes built once |
| Activity built a widget for every transaction up front | `ListView.builder`: only visible rows are built |
| `category()` / `account()` were linear scans, called per row | Map lookups |
| Recurring detection and People ran on every rebuild of three screens | Cached until the data changes |
| Auto-backup encrypted and compressed on the UI isolate | Runs in a background isolate |
| Date formats and logo manifest loaded one after another at start-up | Loaded in parallel |

## UI / UX

- Banks and wallets now have colour-coded badges (brand colour + monogram). Any logo file at
  `assets/providers/<id>.png` replaces the monogram automatically (see the README in that folder).
- Net worth bar and legend use each provider's colour.
- Day / Week / Month: one card with a switch instead of three cards that ran off the screen; in, out and net
  side by side with a spending bar.
- Transactions show the category icon with a small provider-colour dot.
- Wallets: one list (badge, last digits, date, balance) instead of a header per bank repeating the same total.
- People: one line per person; the sent/received split appears only when there are both.
- Tablets, foldables and landscape: content stays in a 720 dp column. Font scaling is capped at 160 %.

## Not changed (and why)

- Official bank logos are not bundled: they are trademarks, and Play can reject apps that use them without
  permission. The slot is ready for files the owner has the right to use.
- Spend map and leaderboards need internet and a server.
