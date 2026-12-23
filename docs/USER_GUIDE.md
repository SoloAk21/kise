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
| Red: *Not backed up* | Turn Google backup on. |

No passphrase is needed: the copy is locked with a random key that only travels inside Google's
end-to-end encrypted phone backup, which is opened with your phone's screen lock. If your phone has
no PIN, pattern or password yet, Kise asks you to set one first (**Set a screen lock**).

**Where it is:** on the phone in Kise's private folder (`files/cloud/kise-latest.kise`), and in your
Google account with your phone backup (Settings on the phone > Google > Backup > App data), usually
once a day while charging on Wi-Fi. The Backup page shows the file size and when it was last saved.

**Back up now:** Settings > Backup > **Back up now to Google**, then **Google account and phone
backup** > **Back up now**. The date under Google backup there shows when it last reached Google.

**Want a second copy?** Settings > Files and export > **Back up now**, or **Automatic backup** to a folder or Google Drive. These files use the same key as the Google backup, so no passphrase: they open on any phone where your Google backup came back.

**Backup password (optional).** Settings > Backup > **Backup password** adds a second way to open your
backups on any phone. Kise then shows a **recovery key** once: write it on paper. If someone may have
seen it, use **Make a new recovery key** and delete old backup files you don't need, because copies
made before still open with the old key.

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
- **Statements** (Settings > Files and export): a PDF for one month, or Excel for any period. Choose **Lock with a password** before sending one to anyone. Locked CSV and JSON files are zips: open them with 7-Zip, WinRAR or ZArchiver.
- **Is this payment real?** (open money you received): checks whether the balance adds up. Only your bank's own app can confirm that money arrived.
- **Your year with Kise** (Reports): the year in a few cards.
- **What were these for?** (Home, once a week, or Settings > Categories any time): payments without a category, grouped by person or shop. One tap files them all.
- **To check** (Home, when there are any): payments Kise wasn't fully sure about. Tap **Looks right**, or open one and **Fix amount**.
- **Teach Kise** (To check, on a message Kise couldn't read): pick money in or out and tap the amount (and the balance, if shown). Kise then reads messages like it by itself. Settings > Messages > **Formats you taught Kise** forgets them.
- **Import a statement** (Settings > Files and export): a PDF, Excel or CSV from your bank adds what SMS missed. Rows already in Kise are skipped.
- **Add from a screenshot**: in your gallery use *Extract text* (or Lens), select the bank message, **Share > Kise**.
- **Open receipt** (open a payment): the bank's receipt page, in your browser.
- **Find anything** (Activity): type a name, or `>1000` / `<500` for amounts; Filters add a period and account, with totals.
- **Banks and wallets** (Settings): every licensed bank, microfinance institution and mobile-money wallet, grouped by type. Payments to insurers, government offices and payment services are recognised and filed under Insurance, Taxes & fees or Bills.

## If your phone is lost or stolen
1. On any phone or computer, open google.com/android/find, sign in to your Google account, and lock or erase the phone.
2. Ask your operator to block the SIM, and tell your bank and wallet.
3. On the new phone, follow **New phone** above.

## If something looks wrong
| Problem | Fix |
|---|---|
| A joint (የጋራ), company or someone else's account is mixed into my money | Kise sorts these from the bank's greetings: messages that greet another person (a friend's SIM in your phone) go to their own *Someone else's* account; an account greeting you and another person is *Joint*; a company or group is *Business*. None of them count in your net worth, budgets, reports or exports. When Kise isn't sure, Wallets shows the account with a **Confirm** button: tap it to agree, or tap the row to change it. Your choice is kept. For a joint account you can switch on *Count in net worth* and set *My share* (the share applies to net worth; budgets and reports use the full payments). |
| Someone opened an account with my phone number | If its messages name them, Kise already files it as *Someone else's*. Open it in Wallets and tap **Remove and stop reading** to delete what Kise kept and skip its messages. To undo: Settings > Accounts > **Read again**. If its messages name nobody, Kise can't tell: it counts the account and marks it once in Wallets, so tap the row if it isn't yours. |
| Balance or net worth differs from the bank | When the bank's balance moved more than its messages explain, Home shows **balance differences**: each has a likely reason (cash from an ATM, a charge, a message Kise couldn't read) and a one-tap answer. If the late message arrives later, Kise replaces your answer with it. To set a balance yourself: Wallets > tap the account > pencil > type what your bank app shows. New messages carry on from it. An account that isn't yours (a shared SIM)? Turn off **Count in net worth** on the same page. |
| Wrong category | Open the transaction and pick the right one. Kise files the person's or shop's other payments the same way, except the ones you filed yourself; tap **Only this one** if you don't want that. To stop it later: Settings > Categories. |
| Alerts are late or missing | Settings > Alerts > **Keep alerts working**. |
| My bank isn't read | Settings > **Banks and wallets** > tap your bank's sender under *Found on your phone* and pick the bank (or *Another bank*). Its old messages are read at once. |
| A bank I don't use is read | Settings > **Banks and wallets** > turn its switch off. |
| A payment shows the wrong amount, or in instead of out | Open it > **Fix amount**. |
| I deleted something by mistake | Tap **Undo**, or Settings > Files and export > **Trash** (kept 30 days). |

More answers: **Settings > Help**. Report a problem: https://github.com/SoloAk21/kise/issues

## Privacy in one line
No internet permission, no account, no tracking, no OTPs kept. See **Settings > Is Kise safe?** Backups are locked before they leave the app.
Full policy: [PRIVACY.md](../PRIVACY.md)
