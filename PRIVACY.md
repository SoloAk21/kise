# Kise privacy policy

Effective 23 December 2026 · applies to Kise 1.0.0 and later for Android.
Kise is free, open-source software (GPL-3.0). "We" means its developer.

**In short: Kise collects nothing. It has no internet permission, no account, no analytics, no
crash reporting and no ads. Your money data never leaves your phone unless you move it yourself,
and every backup is locked first.**

## 1. What Kise uses, and why
| Data | Why | Where it stays |
|---|---|---|
| Transaction SMS from banks and wallets it recognises (for example CBE, Telebirr, Awash, Dashen) | To turn them into transactions, balances and alerts | On your phone |
| What you type: transactions, budgets, goals, people, account names, your profile name | To show your own records | On your phone |
| Settings such as language, theme and alert choices | To remember how you like the app | On your phone |

Kise never uses contacts, location, photos, call logs or advertising IDs.

**About your other messages.** Android's SMS permission covers the whole inbox, so this is what Kise
does with it:
- It saves only messages from banks and wallets. Messages from people are never saved.
- Messages with a one-time code (OTP), PIN or password are skipped. A code inside a payment message
  is blanked out before anything is saved.
- If alerts are on, Kise looks at each new message for a moment to warn you about scams, such as a
  personal number sending what looks like a bank message. This happens on your phone and nothing is kept.
- When you search for a bank Kise doesn't know, it lists senders whose messages contain amounts.

## 2. What Kise does not do
- It cannot send anything over the network: the Android permission for internet access is removed
  from the app, and anyone can check this in the published source and APK.
- It does not sell, rent or share data, because we never receive any.
- It has no third-party code that collects data: no Firebase, no analytics, no crash reporting,
  no advertising SDKs.

## 3. How your data is protected
- The database is encrypted (ChaCha20, SQLite3 Multiple Ciphers). Its key is held by your phone's
  secure hardware (Android Keystore) and, if you choose, also by a passphrase.
- You can require your fingerprint or screen lock to open Kise, hide amounts, and block
  screenshots and the recent-apps preview.

## 4. Backups
- **Google backup (on by default during setup; you can turn it off).** Kise writes one encrypted
  file that Android's own backup service may copy to your Google account. Kise itself never
  contacts Google.
  - *Automatic mode* (Android 9 and later, with a screen lock): the file is locked with a random
    key. That key is included only in Android's end-to-end encrypted backup, which is locked with
    your screen lock, so neither Google nor we can open it. On a new phone, signing in to the same
    Google account with your old screen lock brings everything back.
  - *Passphrase mode* (older phones, phones without a screen lock, or if you choose it): the file is
    locked with your backup passphrase (Argon2id and AES-256-GCM). Only that passphrase opens it.
- **Automatic folder backups and "Back up now"** save the same kind of locked file wherever you
  choose, for example Google Drive. That service's own privacy policy then applies to the file.
- **Backup password (optional).** It adds a second way to open your backups, with a recovery key that
  Kise shows once. Kise keeps neither. A new recovery key closes backups made from then on; copies
  someone already has still open with the old one.
- **Exports (PDF, Excel, CSV, JSON).** Before each one Kise offers to lock the file with a password
  (AES-256). A file saved without a lock can be read by anyone who gets it.

## 5. When something leaves the app because you asked
- **Check for updates** and **Report a problem** open Kise's GitHub page in your browser. The
  browser, not Kise, connects, and GitHub's privacy policy applies there.
- **Send to the developer** (on a message Kise couldn't read) opens Android's share menu with the
  message text. Names, account and phone numbers and references are removed first, and you choose the app
  and the recipient.

## 6. Permissions
| Permission | Used for | Without it |
|---|---|---|
| SMS (read, receive) | Reading bank and wallet messages | You add transactions by hand |
| Notifications | Money and budget alerts | No alerts |
| Display over other apps | The optional pop-up card | No pop-up card |
| Biometrics | App lock | Kise uses your screen lock or passphrase |

## 7. Keeping and deleting your data
Your data stays as long as Kise is installed. You can delete everything at any time with
Settings > About Kise > Erase all data, or by uninstalling Kise. Delete any backups you saved
elsewhere yourself, and Kise's Android backup from your phone's Google backup settings.

## 8. Your rights
Because everything is on your device and under your control, you can see, correct, export
(CSV or JSON) and delete all of it yourself, in the app, without asking us. This follows the
principles of Ethiopia's Personal Data Protection Proclamation (No. 1321/2024) and similar laws:
data is used only for the purpose you see, kept on your device, and processed with your consent.

## 9. Children
Kise is not directed at children under 13 and does not knowingly collect anything from them.
It does not collect anything from anyone.

## 10. Changes
If this policy changes, the new version is published here with a new date, and the app's
changelog says so. We will never add data collection silently.

## 11. Contact
Open an issue at https://github.com/SoloAk21/kise/issues.
