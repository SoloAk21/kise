# Google Play: exact answers for every form

Checked against Google's help pages on 23 December 2026. Keep this in step with what the app does:
if a permission, the backup or the SMS handling changes, change the answers here first.

## Before the first upload
- **Account.** Personal account. Google requires an organization account for "financial products and
  services, including but not limited to banking, loans, stock trading" ([rule](https://support.google.com/googleplay/android-developer/answer/10788890)).
  Kise provides none of those; it is a record book. SMS-reading expense trackers whose store pages name an individual are on Play,
  from Ethiopia too ([example](https://play.google.com/store/apps/details?id=com.banksms.app)).
  Google has not confirmed this for Kise. If it asks for an organization later, a personal account
  [can be converted](https://support.google.com/googleplay/android-developer/answer/16260648) (needs a D-U-N-S number and a website).
- **Signing key.** Play App Signing must use Kise's own release key (certificate SHA-256 `15 D5 8B 53 … D3 C4 43 90`).
  Play Console > Play app signing > **Change key** > provide a copy of the key from a Java keystore.
  Do it before any tester installs. With Google's own key instead, a GitHub copy and a Play copy could
  not update each other, and "This copy's signature" in Kise would not match the published one.
  The choice is final once a release reaches open testing or production ([help](https://support.google.com/googleplay/android-developer/answer/9842756)).
- **Version codes** (`tool/build_release.ps1`): the bundle is 10000 + build × 10. A Play release of a newer
  build is above every GitHub file of an older one (build 51 = 10510; build 50 arm64 = 10502), so Play can
  update it. For the *same* build the arm64 GitHub file is higher, and Play waits for the next build.
- **Upload** `dist/1.0.0/kise-1.0.0.aab`. It targets API 36, which Play requires since 31 August 2026, and
  its native libraries are aligned for 16 KB pages.

## Main store listing
Text and graphics are in `fastlane/metadata/android/en-US/` and `am/` (title, short and full description,
`images/icon.png`, `images/featureGraphic.png`, `images/phoneScreenshots/`). The screenshots avoid bank
logos on purpose: Play's graphics rules warn against third-party logos.
Category **Finance**. Tags: budget, expense tracker. Contact email: the owner's (shown publicly).

## App content
| Section | Answer |
|---|---|
| Privacy policy | `https://github.com/SoloAk21/kise/blob/main/PRIVACY.md` |
| Ads | No, my app does not contain ads |
| App access | All functionality is available without special access |
| Target audience | 18 and over only |
| Content rating | Category "All other app types"; answer **No** to every question |
| Government app | No |
| Health | My app does not have any health features |
| Advertising ID | No |
| Financial features | Only **Support services > Other**, text below |
| Data safety | See below |
| Sensitive permissions (SMS) | See below |

**Financial features, "Other" text:** Personal budget and expense tracker. It shows the user their own
records. It holds no money, makes no payments or transfers, and offers no loans, investments, insurance
or financial advice.

(The form has no budgeting entry. "Other" is our judgement: the
[financial policy](https://support.google.com/googleplay/android-developer/answer/9876821) covers "the management
or investment of money", so "no financial features" could be called inaccurate.)

## Data safety
- *Does your app collect or share any of the required user data types?* **No**
- Result on the store page: "No data collected", "No data shared with third parties".

Why this is true: Google defines [collecting](https://support.google.com/googleplay/android-developer/answer/10787469)
as sending data off the phone from the app, and data processed only on the phone need not be declared.
Kise has no internet permission. Exports, shares and saved backups happen only when the person does
them. Android's own backup carries a file Kise has already encrypted; Google's page does not mention system
backup, so if a reviewer asks, say exactly that.

## SMS permissions declaration
- **Permissions:** READ_SMS, RECEIVE_SMS
- **Core functionality:** SMS-based money management ([allowed use](https://support.google.com/googleplay/android-developer/answer/10208820))
- **Video:** link to the demo video (YouTube unlisted is preferred by Google; an mp4 link also works)
- **Access:** all functionality is available without special access
- **Instructions for review:**

> Kise is an offline budget tracker for Ethiopia. Banks and wallets there report each transaction by SMS. Kise reads those SMS to build the user's transactions, balances and budgets, and alerts on new ones.
> It has no INTERNET permission. Only bank and wallet messages are saved; OTPs are skipped.
> To test: tap Agree and continue at setup, or skip it and add by hand. On an emulator, send an SMS from CBE: "Dear Abebe your Account 1*****5678 has been Credited by Selam Bekele with ETB 500.00. Your Current Balance is ETB 900.00."

**If Google asks why there is no other way:**

> Ethiopian banks and wallets offer no public API that a personal budgeting app can use to read a customer's transactions. Their SMS alerts are the only automatic record the customer receives. The SMS Retriever and User Consent APIs handle single verification messages, not a history of transactions. RECEIVE_SMS is needed to show a new transaction when it arrives; READ_SMS is needed to import past ones.

**If Google asks about "Display over other apps":** it is off until the person turns on the pop-up card, which shows a new bank transaction and closes with one tap. It never covers the lock screen and shows no ads.

## Path to production
1. Closed testing release (SMS review happens here and can take up to several weeks).
2. At least 12 testers opted in for 14 days in a row ([rule](https://support.google.com/googleplay/android-developer/answer/14151465)).
3. Apply for production access; answer from what really happened in the test. Review usually takes up to 7 days.
4. Production release. Register the package for downloads outside Play too:
   [developer verification](https://developer.android.com/developer-verification/guides) goes worldwide in 2027.
