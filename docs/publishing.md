# Publishing Kise

Release files for each version are in `dist/<version>/` (made by `tool/build_release.ps1`).
Store text and screenshots are in `fastlane/metadata/android/en-US/`, which both F-Droid and
Play tooling read. Privacy policy: `PRIVACY.md`, public at
https://github.com/SoloAk21/kise/blob/main/PRIVACY.md.

## GitHub (done for 1.0.0)
Source at https://github.com/SoloAk21/kise, APKs and SHA256SUMS on the Releases page. For a new
version: bump `pubspec.yaml`, run `tool/build_release.ps1`, tag `vX.Y.Z`, then
`gh release create vX.Y.Z dist/X.Y.Z/* --notes-file fastlane/metadata/android/en-US/changelogs/<versionCode>.txt`.

## Google Play (needs the owner)
1. Create a Play Console developer account (one-time US$25, identity check):
   https://play.google.com/console/signup
2. Create the app "Kise", free, category Finance. Upload `dist/<version>/kise-<version>.aab`.
   Use Play App Signing; keep the upload key (the current release key) safe.
3. Store listing: copy `title.txt`, `short_description.txt`, `full_description.txt`, the icon and
   `phoneScreenshots/` from `fastlane/metadata/android/en-US/`. A 1024x500 feature graphic is
   needed too (brand green with the logo).
4. App content:
   - Privacy policy URL: the PRIVACY.md link above.
   - Data safety: "No data collected", "No data shared". Data is encrypted. Users can delete it
     by uninstalling. (Android backup is a platform feature, not collection by the app.)
   - Ads: none. Target audience: 18+. Content rating questionnaire: finance, no user content.
   - **SMS permissions declaration (the hard part).** Kise uses READ_SMS and RECEIVE_SMS.
     Play only allows these for listed exceptions. Choose **"SMS-based money management"**.
     Explain: "Kise reads transaction SMS from Ethiopian banks and mobile wallets (CBE, Telebirr,
     Awash, Dashen...) to build the user's budget and balance. It ignores messages from people,
     has no internet permission, and stores everything encrypted on the device." Record a short
     screen video: setup, the SMS permission prompt, imported transactions, budget screen.
     Review is case by case; expect questions.
   - SYSTEM_ALERT_WINDOW (pop-up card) is opt-in; mention it in the review notes.
5. Release to Internal testing first, then Production.

## F-Droid (needs the owner's GitLab account)
1. Fork https://gitlab.com/fdroid/fdroiddata, add `docs/publishing/io.github.soloak21.kise.yml`
   as `metadata/io.github.soloak21.kise.yml`, open a merge request titled "New app: Kise".
2. Known review points to expect: the `sqlite3` package (SQLite3MultipleCiphers) is built by a
   Dart build hook; F-Droid needs it compiled from source, not downloaded. Reviewers may ask for
   a `sqlite3` user-define that compiles from the bundled source. Answer questions in the MR.
3. F-Droid signs with its own key, so its APK can't update a GitHub/Play install and vice versa.
