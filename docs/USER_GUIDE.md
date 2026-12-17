# Kise user guide

Kise reads your bank and Telebirr SMS and turns them into balances, budgets and reports.
Everything stays on your phone.

## Start (2 minutes)
1. Install Kise and pick your language.
2. Allow **SMS**. Kise finds your bank messages by itself.
3. Allow **alerts** if you want a notice for every payment.
4. Keep **Google backup** on. That's all.

## Backup
**You don't need to do anything.** With Google backup on, Kise saves a locked copy every few
hours. Check it any time in **Settings > Backup**:

| You see | It means |
|---|---|
| Green: *Backed up automatically* | Safe. Nothing to remember. |
| Green: *Locked with your backup passphrase* | Safe. Keep the passphrase written down. |
| Red: *Not backed up* | Turn Google backup on. |

**Want a second copy?** Settings > Backup > Automatic backup > pick a folder or Google Drive.

## New phone
1. Sign in to the **same Google account**.
2. When the phone asks, enter your **old phone's screen lock** and restore your apps.
3. Open Kise and finish setup. Your history comes back by itself.

No Google backup? On the old phone tap **Back up now** and send the file to yourself (for
example Telegram Saved Messages). On the new phone: **Settings > Backup > Restore from backup**.

## Handy pages
- **Fees and VAT** (Reports): what charges cost you each week, month or year, per bank.
- **Phone packages** (Home): data, minutes and SMS left, from your 994 or Safaricom messages.
- **Split** (open a payment): share it with friends, or across categories.
- **Statements** (Settings > Files and export): a PDF for one month, or Excel for any period.
- **Your year with Kise** (Reports): the year in a few cards.
- **To check** (Home, when there are any): payments Kise wasn't fully sure about. Tap **Looks right**, or open one and **Fix amount**.
- **Import a statement** (Settings > Files and export): a PDF, Excel or CSV from your bank adds what SMS missed. Rows already in Kise are skipped.
- **Add from a screenshot**: in your gallery use *Extract text* (or Lens), select the bank message, **Share > Kise**.
- **Open receipt** (open a payment): the bank's receipt page, in your browser.
- **Find anything** (Activity): type a name, or `>1000` / `<500` for amounts; Filters add a period and account, with totals.
- **Banks and wallets** (Settings): every licensed bank, microfinance institution and mobile-money wallet, grouped by type. Payments to insurers, government offices and payment services are recognised and filed under Insurance, Taxes & fees or Bills.

## If something looks wrong
| Problem | Fix |
|---|---|
| Balance or net worth differs from the bank | Wallets > tap the account > pencil > type what your bank app shows. New messages carry on from it. An account that isn't yours (a shared SIM)? Turn off **Count in net worth** on the same page. |
| Wrong category | Open the transaction, pick the right one. Kise remembers. |
| Alerts are late or missing | Settings > Alerts > **Keep alerts working**. |
| My bank isn't read | Settings > **Banks and wallets** > tap your bank's sender under *Found on your phone* and pick the bank (or *Another bank*). Its old messages are read at once. |
| A bank I don't use is read | Settings > **Banks and wallets** > turn its switch off. |
| A payment shows the wrong amount, or in instead of out | Open it > **Fix amount**. |
| I deleted something by mistake | Tap **Undo**, or Settings > Files and export > **Trash** (kept 30 days). |

More answers: **Settings > Help**. Report a problem: https://github.com/SoloAk21/kise/issues

## Privacy in one line
No internet permission, no account, no tracking. Backups are locked before they leave the app.
Full policy: [PRIVACY.md](../PRIVACY.md)
