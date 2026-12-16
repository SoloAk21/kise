# Kise 1.0.0: full audit and what was done

This is a review of Kise from five sides (engineering, security and privacy, money and pricing, design,
and the person using it), with each recommendation marked **Done** (changed in this release),
**Already in place** (checked and kept), or **Not done** (with the reason).

## Ground rules that shaped the decisions

Kise's promise is that money data never leaves the phone: no internet permission, no account, no
server. Two requests were adapted to keep that promise instead of breaking it:

- **"Connect with Google and auto-save by default."** Kise cannot sign in to Google without internet
  access and a Google SDK, and adding them would end the "nothing leaves this phone" promise. Instead,
  Kise uses **Android's own Google backup**, which already copies one encrypted Kise file into the
  person's Google account. It is now **on by default during setup**, and Settings can back up now, turn it
  off, or open the phone's Google account and backup page.
- **"Pricing, tiers and billing."** Kise is free GPL software with no payments. Billing needs network
  access and a payment SDK, so none was added. See section 3.

## 1. Engineering (architecture, performance, reliability, errors)

| Finding | Status |
|---|---|
| Money moved between two of your own accounts (CBE → Telebirr) counted twice: once as spending, once as income. The most common complaint about SMS money trackers. | **Done.** An out and an in of the same amount on two different accounts within 15 minutes are left out of totals automatically. Balances still move. There's a switch to turn it off, and each transaction can be included again. Two new tests. |
| First Google backup could overwrite an older one that Android had just restored onto a new phone. | **Done.** The backup turned on during setup starts only after the "Backup found" offer has been answered. |
| Flutter's own words (back button, text fields) crashed to a grey box in Oromo, Tigrinya and Somali. | **Done.** Fixed and covered by a test for all five languages. |
| Languages were hard-coded as "am or en" in eight places. | **Done.** One language list (`lib/core/languages.dart`). Dates, currency word and month names come from it. Flutter's own system words fall back to a close language for Oromo, Somali (English) and Tigrinya (Amharic) instead of crashing. |
| Startup time | **Already in place.** About 1.2 s to the first screen after the first launch (measured on the emulator). |
| Long lists use `ListView.builder`; heavy crypto runs off the UI thread; totals are cached per data change. | **Already in place.** |
| Errors in backup/restore show a clear message instead of a crash. | **Already in place.** |
| 97 tests pass; `flutter analyze` is clean. | **Done** (11 added: own transfers, every language, back buttons and text fields in every language). |

## 2. Security and privacy

| Finding | Status |
|---|---|
| No internet permission; the build fails if one appears (`tool/check_manifest.ps1`). | **Already in place**, checked on this build. |
| Database encrypted (SQLCipher-style ChaCha20) with a key held by Android Keystore or a passphrase. | **Already in place.** |
| Google backup is encrypted with the person's passphrase before Android copies it; Google can't read it. | **Already in place.** Setup now asks for that passphrase (or reuses the app passphrase). |
| The profile name could be a privacy leak. | **Done.** It's stored only in the encrypted database, never in the home-screen widget, notifications or backups' file names. |
| Screenshots blocked and app hidden in Recents (FLAG_SECURE); taps ignored while another app draws over Kise (tapjacking). | **Already in place.** |
| Scam warnings for "bank" messages from unknown senders asking for a PIN or link. | **Already in place.** |
| Safe defaults: alerts and the pop-up are asked for, not silently enabled; amounts can be hidden everywhere with one tap. | **Already in place.** |
| Release signing key unchanged (SHA-256 `15d58b53…c44390`). | **Checked.** |

## 3. Money and pricing

| Finding | Status |
|---|---|
| Kise is free and open source (GPL-3.0). Charging would need billing and network access, which breaks the privacy promise, and the app's audience is price-sensitive. | **Recommendation: stay free.** No tiers or billing added. If support is wanted later, a "Support Kise" link to a donation page on the project website (opened in the browser) keeps the app offline. That needs your go-ahead because it is publishing. |
| Clear cost awareness inside the app: bank fees, VAT and levies are pulled out of every message and totalled per bank and per year. | **Already in place.** |
| Fees and amounts read the same everywhere (ETB / ብር, tabular figures). | **Done** for the new languages too. |

## 4. Design and visuals

| Finding | Status |
|---|---|
| No place for the person themselves. | **Done.** Avatar (your initials) top right on Home opens a Profile: name, backup status first, preferences, saved items with counts, and the "everything stays on this phone" line. Settings is one tap away from there. |
| Brand identity existed only in code. | **Done.** `brand/BRAND.md` (exact colours with hex and RGB, type scale, spacing, motion, voice, usage rules) and the logo as SVG (colour and mono) and PNG (48–1024 px). |
| Transaction rows had a badge dot on the circle. | **Done in the previous build.** One logo per row. |
| Language picker in setup was a two-way switch. | **Done.** A menu listing each language in its own script. |
| Light/dark/system, red for money out, green for in, no gold. | **Already in place.** |

## 5. The person using it

| Friction | Status |
|---|---|
| "I moved money between my own accounts and Kise says I spent it." | **Done** (see Engineering). |
| "I lost my phone and lost everything." | **Done.** Google backup is on by default during setup, with a one-line explanation and a passphrase. |
| "I want Kise in my language." | **Done.** Amharic was reworded in everyday, polite language (111 strings: ባክአፕ instead of ምትኬ, ፎልደር, ስክሪን, የፈረንጆች, one polite voice instead of a mix). Afaan Oromoo, Tigrinya and Somali added for all 380 strings, built-in categories and Ethiopian month names. |
| "Home always opens on Month; I care about today." | **Done.** Settings > General > Home opens on (Day, Week, Month). |
| "Where do I see whether I'm backed up?" | **Done.** First thing on the Profile page; also a reminder on Home after 7 days without one (new installs get a week's grace). |
| Quick return to recent activity on Home | **Already in place.** Home's "Recent" section shows the latest transactions with "See all". |

## Not done, and why

- **Native-speaker review of Oromo, Tigrinya and Somali.** The texts were written to be natural, but a
  machine-assisted draft is not a substitute for a fluent reader. Before publishing, ask one speaker of
  each language to read the app for an hour; the strings are in `lib/l10n/app_om.arb`, `app_ti.arb` and
  `app_so.arb`.
- **Bank messages in Oromo, Tigrinya or Somali.** Banks send their SMS in English or Amharic, so the
  parsers did not need new languages.
- **Sign-in with Google, cloud sync, payments.** Each needs internet access (see "Ground rules").
