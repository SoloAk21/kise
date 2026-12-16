# Kise privacy policy

Effective 16 December 2026. Kise is free software; "we" means its developer.

**In short: Kise does not collect any data. Nothing you do in Kise is sent to us or to anyone else.**

## What Kise reads
- **SMS from banks and wallets.** With your permission, Kise reads transaction messages from
  senders it recognises (for example CBE, Telebirr, Awash, Dashen). Messages from people are
  never read. Messages are turned into transactions on your phone.
- **What you type:** transactions, budgets, goals, names of people and accounts, and your name if
  you add it to your profile.

## Where it is kept
Everything stays on your phone, in a database encrypted with a key held by the Android Keystore
(and, if you choose, a passphrase). The app has no internet permission, so it cannot send
anything over the network. There is no account, no analytics, no crash reporting and no ads.

## Backups
- **Google backup (optional, on by default during setup).** Kise writes one encrypted file, which
  Android's own backup service may copy to your Google account.
  - *Automatic mode* (Android 9 and later with a screen lock): the file is locked with a random key
    that Kise sends only inside Android's end-to-end encrypted backup, which is locked with your
    screen lock. Google cannot open it, and neither can we.
  - *Passphrase mode* (older phones, or if you choose a passphrase): the file is locked with your
    backup passphrase, and only that passphrase opens it.
  You can turn it off in Settings > Backup, and manage Android backup in your phone's settings.
- **Backups and exports you make yourself** go where you choose to save them. CSV and JSON exports
  are not encrypted.

## Permissions
SMS (read and receive bank messages), notifications (money alerts), display over other apps
(the optional pop-up card), biometrics (app lock). Kise asks for each and works without them.

## Deleting your data
Uninstalling Kise or clearing its storage deletes everything on the phone. Delete any backups
you saved elsewhere, and Kise's Android backup from your Google account settings.

## Children
Kise is not directed at children under 13.

## Contact
Open an issue at https://github.com/SoloAk21/kise/issues.
