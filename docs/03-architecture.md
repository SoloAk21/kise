# 3. Architecture, stack, key management and backups

## 3.1 Stack

| Layer | Choice | License | Why |
|---|---|---|---|
| UI | Flutter (stable), Material 3 | BSD-3 | Chosen by the project owner; single codebase leaves room for a later iOS build (manual entry + backups, since iOS cannot read SMS) |
| Language | Dart 3 | BSD-3 | Null-safe, sound types, `Isolate` for heavy crypto |
| Database | `sqlite3` package with the **SQLite3MultipleCiphers** build (`hooks: user_defines: sqlite3: source: sqlite3mc`) | MIT / public domain | Whole-file encryption, ChaCha20-Poly1305 with a 256-bit raw key; plain SQL, no code generation |
| Crypto | `cryptography` (Argon2id, AES-256-GCM, CSPRNG) | Apache-2.0 | Pure Dart, audited widely, no native blobs |
| Biometrics | AndroidX `BiometricPrompt`, called from our own Kotlin | Apache-2.0 | Biometric or device PIN, no extra Flutter plugin |
| Charts | Hand-written `CustomPainter` charts | — | No chart dependency to audit |
| Localisation | `flutter_localizations` + ARB files (English, Amharic) | BSD-3 | Official |
| Native glue | Own Kotlin code in `android/` (SMS reader, Keystore wrapper, file dialogs, FLAG_SECURE) | GPL-3.0 | Fewer third-party plugins with access to SMS and keys; ~300 lines to audit |

**Explicitly excluded:** Firebase, Google Play Services, Google Drive SDK, analytics, crash
reporting, ads, any HTTP client. The release manifest has no `INTERNET` permission.

## 3.2 Code layout

```
lib/
  core/            pure Dart, 100 % unit-tested, no Flutter imports
    sms/           provider registry + parsers (CBE, telebirr, CBE Birr, BoA, Awash, Dashen, M-PESA, generic)
    model/         Transaction, Account, Category, Budget, Goal
    categorize/    rule engine (keyword → category), default rules
    analytics/     monthly totals, fees, budget progress, recurring detection
    backup/        .kise format: encode/decode, Argon2id + AES-GCM
    csv/           CSV export
  data/            SQLite schema, migrations, repository
  platform/        MethodChannel wrappers (SMS, keystore, files, secure window)
  security/        key manager, app lock
  ui/              screens and widgets
  l10n/            app_en.arb, app_am.arb
android/app/src/main/kotlin/…   MainActivity + channels
test/              unit tests (parsers, backup crypto, repo on encrypted DB, analytics)
```

## 3.3 Data flow

1. **First run**: onboarding explains privacy → user picks protection mode → grants `READ_SMS`.
2. **Import**: Kotlin `SmsReader` queries `content://sms/inbox`, filtered to known sender IDs,
   returns `{id, address, body, date}`. Dart parser turns each into a `ParsedSms`.
3. **Deduplicate** on `(sms_id)` and on `(provider, reference)`.
4. **Categorise** with user rules first, then built-in rules, else "Uncategorised".
5. **Store** transaction + raw body (encrypted with the database).
6. **New SMS**: on every app resume the app imports messages newer than the last seen SMS id.
   No background service and no boot receiver are needed, which keeps permissions minimal.

## 3.4 Key management

```
             ┌───────────────────────────────┐
             │ K_db = 32 random bytes (CSPRNG)│
             └──────────────┬────────────────┘
       device mode          │           passphrase mode
 ┌──────────────────────┐   │   ┌───────────────────────────────────────┐
 │ wrapped = AES-GCM(    │   │   │ KEK = Argon2id(passphrase, salt,      │
 │   Keystore key, K_db) │◄──┴──►│        m=64 MiB, t=2, p=1)            │
 └──────────────────────┘       │ inner = AES-GCM(KEK, K_db)            │
                                │ wrapped = AES-GCM(Keystore key, inner)│
                                └───────────────────────────────────────┘
```

* The Keystore key is AES-256, generated inside `AndroidKeyStore` (StrongBox when
  available), non-exportable, `GCM/NoPadding`, random IV per wrap.
* The wrapped blob and the KDF salt/params live in an app-private file `kise_keys.json`
  next to the database (written atomically).
* `K_db` is passed to SQLite3MultipleCiphers with `PRAGMA cipher='chacha20'; PRAGMA hexkey=…`;
  it exists in RAM only while the app is unlocked and is zeroed on lock.
* **App lock** (both modes): biometric or device PIN through `local_auth` on start and after
  60 s in background. In passphrase mode the passphrase itself is the lock and is needed on
  every cold start, since that is what decrypts `K_db`.
* Changing the passphrase re-wraps `K_db`; the database itself is not re-encrypted.
* Forgetting the passphrase means the local database cannot be opened. Restore from a backup.

## 3.5 Backup format `.kise` (version 1)

```
offset  size  field
0       8     magic "KISEBK01"
8       4     header length N (big-endian uint32)
12      N     header, UTF-8 JSON:
              {"v":1,"kdf":"argon2id","m":65536,"t":2,"p":1,
               "salt":"<b64 16 bytes>",
               "created":"2026-12-14T15:00:00Z","app":"kise"}
12+N    12    random GCM nonce
24+N    …     AES-256-GCM ciphertext of gzip(JSON snapshot), 16-byte tag at end
              AAD = bytes 0 .. 12+N (magic + length + header)
```

* Backup key = Argon2id(backup passphrase, salt). It is independent of `K_db`, so a backup
  can be restored on a new phone with only the passphrase.
* Automatic backups cannot ask for the passphrase, so when the user sets them up the derived
  backup key and its salt are stored **inside the encrypted database** (never in a backup).
  Each automatic file still gets a fresh random nonce and opens with the passphrase alone.
* The snapshot holds every table (transactions incl. raw SMS, accounts, categories, rules,
  budgets, goals, settings except security material) and a schema version.
* Restore: parse header → reject unknown version or out-of-range KDF params (DoS guard) →
  derive key → decrypt (tag check) → gunzip → validate JSON → replace all rows in one
  SQL transaction. Any failure leaves the current database untouched.

### Destinations

| Destination | How | Network used by Kise |
|---|---|---|
| Phone storage / SD card / USB | Android "Create document" dialog | none |
| User's Google Drive, Nextcloud, Dropbox, OneDrive, Proton Drive… | Same dialog: the user's storage app appears as a location; that app uploads the ciphertext | none (the storage app does it) |
| Automatic backup | User picks a folder once (persisted SAF tree permission); on app open, if the last backup is older than the chosen interval (daily/weekly), a new file is written there and old ones beyond the last 5 are removed | none |
| Google backup (Android's own) | When turned on, every few hours the app writes one encrypted `.kise` file to `files/cloud/`. Android's backup service (already set up with the user's Google account) copies only that file, as `res/xml/data_extraction_rules.xml` and `backup_rules.xml` say, and puts it back when Kise is installed on a new or reset phone. After setup Kise offers to restore it; the passphrase opens it | none (Android does it) |
| WebDAV direct | Roadmap, as a separate opt-in build flavour that adds `INTERNET` | flavour only |

This keeps the default build fully offline while still giving "my own cloud" backups.

After any restore the SMS ids from the old phone are dropped and this phone's inbox is read
again from the start. Messages are matched by text and time (or bank reference), so nothing is
doubled and nothing received after the backup is lost.

## 3.6 Database schema (v1)

```sql
accounts(id PK, provider TEXT, label TEXT, number_hint TEXT, balance REAL, balance_at INT,
         is_hidden INT DEFAULT 0, UNIQUE(provider, number_hint))
categories(id PK, name TEXT, name_am TEXT, icon INT, color INT, kind TEXT /*expense|income*/,
           is_builtin INT)
transactions(id PK, account_id FK, sms_id INT UNIQUE, provider TEXT, direction TEXT,
             kind TEXT, amount REAL, fee REAL, vat REAL, balance_after REAL,
             counterparty TEXT, reference TEXT, occurred_at INT, category_id FK,
             note TEXT, raw TEXT, is_manual INT, is_excluded INT,
             UNIQUE(provider, reference))
rules(id PK, pattern TEXT, category_id FK, priority INT)
budgets(id PK, category_id FK UNIQUE, monthly_limit REAL)
goals(id PK, name TEXT, target REAL, saved REAL, deadline INT)
settings(key PK, value TEXT)
```
