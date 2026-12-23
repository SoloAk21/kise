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
Every form with its exact answer, the signing key step and the path from closed test to production:
[publishing/google-play.md](publishing/google-play.md). Opening the account (US$25, identity check) and
submitting are the owner's own steps.

## F-Droid (needs the owner's GitLab account)
1. Fork https://gitlab.com/fdroid/fdroiddata, add `docs/publishing/io.github.soloak21.kise.yml`
   as `metadata/io.github.soloak21.kise.yml`, open a merge request titled "New app: Kise".
2. Known review points to expect: the `sqlite3` package (SQLite3MultipleCiphers) is built by a
   Dart build hook; F-Droid needs it compiled from source, not downloaded. Reviewers may ask for
   a `sqlite3` user-define that compiles from the bundled source. Answer questions in the MR.
3. F-Droid signs with its own key, so its APK can't update a GitHub/Play install and vice versa.
