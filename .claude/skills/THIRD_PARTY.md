# Third-party agent skills (dev tools only, nothing ships in the app)

Copied unchanged except where noted, each with its MIT licence beside it. Reviewed before adding: the
Markdown is guidance only and the Python tools run locally with no network calls. Kise's rules in
CLAUDE.md win over any advice here (offline only, no network permission, no third-party SDKs).

| Skill | Source | Use it for |
|---|---|---|
| mobile-security-review, mobile-release-readiness, flutter-architecture-audit | github.com/leotyndale/mobile-agent-skills @ 1bd04ba | Security review, release readiness, Flutter structure |
| flutter-best-practices, android-permissions-audit, app-size-reduction, release-checklist | github.com/saizul/mobile-app-skills @ 8f17cde | `python3 -I .claude/skills/<skill>/scripts/*.py` audits |
| android-security-best-practices | github.com/krutikJain/android-agent-skills @ c5bf673 (example runner removed) | Exported components, backups, intents |
| mobile-development-skills | github.com/asiriPiyajanaka/mobile-development-skills @ 47f1146 | Quiet `flutter analyze`/test runs |

Left out: Jetpack Compose, Kotlin MVI and React Native packs (Kise is Flutter), Trail of Bits
(smart contracts, C and fuzzing; CC-BY-SA).

Known findings that are by design: READ_SMS / RECEIVE_SMS (the app's purpose; Play needs the SMS
declaration), SYSTEM_ALERT_WINDOW (opt-in pop-up card), `http://` strings in `xlsx_export.dart` (XML
namespaces, not network calls), signing passwords (read from the git-ignored key.properties).
