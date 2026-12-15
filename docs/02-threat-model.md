# 2. Threat model and security architecture

## 2.1 Assets

| Asset | Sensitivity |
|---|---|
| Parsed transactions (amounts, counterparties, balances, account suffixes) | High: reveals income, spending, relationships |
| Raw bank SMS bodies kept for re-parsing | High |
| Budgets, goals, categories, notes | Medium |
| Database key `K_db` | Critical: unlocks everything above |
| Backup passphrase | Critical for backups |
| Backup files on phone storage or a cloud drive | High, but ciphertext only |

## 2.2 Trust boundaries

```mermaid
flowchart LR
  subgraph Phone["User's Android phone (trusted while unlocked)"]
    SMS[(Android SMS store)] -->|READ_SMS, on device| Parser[Parser<br/>pure Dart, no I/O]
    Parser --> Repo[Repository]
    Repo <--> DB[(Encrypted SQLite<br/>SQLite3MultipleCiphers, 256-bit key K_db)]
    KS[[Android Keystore<br/>non-exportable AES key]] -->|unwraps| K[K_db in RAM only while unlocked]
    Pass([Optional passphrase]) -->|Argon2id| K
    K --> DB
    Repo --> Backup[Backup engine<br/>Argon2id + AES-256-GCM]
  end
  Backup -->|ciphertext .kise file via<br/>Storage Access Framework| Store[(Phone storage)]
  Backup -->|ciphertext only| SAF[User's storage app<br/>Drive / Nextcloud / USB]
  SAF -.-> Cloud[(User's own cloud<br/>untrusted)]
  Dev[App developers] -. no channel .-x Phone
```

The app has **no `INTERNET` permission**. The only way data leaves the app is as an
encrypted `.kise` file (or a CSV the user explicitly exports) handed to a destination the user
picks in the system file dialog. Uploading that file to a cloud is done by the user's own
storage app (for example Google Drive), which only ever sees ciphertext.

## 2.3 Adversaries and mitigations (STRIDE-style)

| # | Threat | Adversary | Mitigation | Residual risk |
|---|---|---|---|---|
| T1 | App or developer exfiltrates data | Developer, compromised dependency | No `INTERNET` permission in the merged manifest (checked in CI); no analytics/crash SDKs; GPL source; dependency list kept small and pinned in `pubspec.lock`; reproducible build notes | A malicious update could add the permission; Android shows new permissions, and F-Droid builds from source |
| T2 | Cloud provider reads backups | Google, Nextcloud host, anyone with the drive | Client-side AES-256-GCM; key from Argon2id(passphrase, random salt); header authenticated as AAD | Weak passphrase → offline guessing. The app enforces a minimum length, shows a strength meter, and offers a generated recovery key |
| T3 | Tampered backup file | Cloud attacker | GCM tag over header + body; restore aborts on any failure and never partially writes | None known |
| T4 | Lost/stolen phone, locked | Thief | Android file-based encryption + encrypted database; `K_db` wrapped by a Keystore key that cannot leave the secure hardware | Keystore extraction on rooted/old devices; passphrase mode closes this |
| T5 | Stolen phone, unlocked, app closed | Casual snooper | App lock (biometric or device credential) on launch and after 60 s in background | Lock is a UI gate in "device key" mode |
| T6 | Forensic copy of app data | Advanced attacker | In passphrase mode `K_db` also needs Argon2id(passphrase), so a disk image alone is useless | Memory capture while unlocked |
| T7 | Data leaks through Android backups | Google | Backup rules include exactly one file, `files/cloud/kise-latest.kise`, written only when the user turns on Google backup and already encrypted with their passphrase (Argon2id + AES-256-GCM). The database, its wrapped key and preferences are excluded | Weak passphrase → offline guessing by whoever holds the Google account copy; same mitigations as T2 |
| T13 | SMS alert on the lock screen shows an amount | Anyone near the phone | Notifications are `VISIBILITY_PRIVATE` with a public version that says only "New transaction"; "Hide amounts" also hides them in the full alert. The receiver reads no database and stores nothing | Someone using the unlocked phone sees the alert |
| T8 | Screenshots / recents thumbnail | Other apps, shoulder surfing | Optional `FLAG_SECURE` (on by default) | — |
| T9 | Spoofed bank SMS | Scammer texting a fake "CBE" message | Only SMS from known **alphanumeric sender IDs / short codes** are parsed; numbers like `09…`, `+251…` are ignored; user can delete/edit | Operators allowing sender-ID spoofing |
| T10 | Parser crash on hostile SMS | Scammer | Parser is pure, total (never throws to caller), bounded regexes, fuzz/property tests | — |
| T11 | Other apps read our files | Malware without root | App-private storage only; no exported components except the launcher activity | — |
| T12 | Wrong financial numbers | Format changes by banks | Raw SMS kept (encrypted) so it can be re-parsed after parser updates; unparsed messages shown in an "Unrecognised" list | — |

## 2.4 Out of scope

Rooted or malware-infected phones with live memory access, a compromised Android OS or
keyboard, coercion of the user, and attacks on the bank's SMS channel itself.

## 2.5 Security invariants (tested)

1. The release `AndroidManifest.xml` contains no `android.permission.INTERNET`
   (`tool/check_manifest.ps1` fails the build otherwise).
2. A backup cannot be decrypted with a wrong passphrase, and any flipped byte fails restore.
3. `K_db` is never written to disk unwrapped and never logged.
4. The parser never throws on arbitrary input (fuzz test with random strings).
