# Kise 1.0.0: review and fix list

Kise was reviewed screen by screen as a user, a designer, a developer and a tester, then rebuilt as
version 1.0.0. Every item below is in this build.

## Accuracy: balances and messages

1. **Newest balance always wins.** Messages are now read oldest first, whatever order the phone gives
   them. An older message can never overwrite a newer balance or a balance you typed yourself.
2. **Messages without a balance keep the balance right.** Some wallet and bank messages leave the
   balance out. Kise now moves the last known balance by the amount, the service charge and the VAT.
   Before, the balance stayed on the old number.
3. **No missed messages.** A message that arrived while Kise was already reading the inbox used to wait
   until you refreshed by hand. Kise now reads the inbox again straight away.
4. Tests cover both balance rules: out-of-order messages, and messages without a balance.
5. Checked on the emulator. A Telebirr credit of 2,500 changed the balance to the 8,100 the message
   stated. A CBE debit and a CBE credit both left the balance at the newest figure, 30,900.

## Colours: in green, out red

6. Every money-out amount is now red. This covers transaction rows, the transaction page, the Home
   Day/Week/Month card, the Reports summary, the chart's out bars and legend, people with a negative
   balance, "Sent" on a person's page, and bank fees.
7. Every money-in amount stays green, in the same places.
8. The red is a shade deeper on the light page, so it stays readable (4.5:1 contrast). The warning
   amber is also darker on the light page.
9. Notification: the icon is tinted green for money in and red for money out.

## Names and wording

10. "telebirr" is now **Telebirr** everywhere: the app, its texts, account names and alerts.
11. Banks use one everyday name everywhere: **CBE**, **Telebirr**, **CBE Birr**, **BoA**, **Coopbank**,
    **Global Bank**, **Zamzam Bank**, Awash Bank, Dashen Bank and so on. Lists, account labels, alerts
    and the pop-up card all use it. The full official name is kept for screen readers.
12. Account names saved by older versions (for example "telebirr ••12" or "Commercial Bank of
    Ethiopia ••34") now show in the new style automatically. Names you typed yourself are not changed.
13. Monograms: "tb" is now "TB", and the Cooperative Bank of Oromia monogram is now "CO".
14. "4 weeks until broke at 1.6K/day" now reads **"Lasts 4 weeks at 1.6K a day"**.
15. "15 txns" now reads **"15 transactions"**.

## Reports

16. The long lines are gone, including "Expected at month end" with its explanation, "Spending up 12%
    from last month" and "4 transactions had a service charge, VAT or levy". The summary now has
    short tiles:
    - **Spending vs last month**: +12% (red) or −8% (green).
    - **Month-end estimate**: a figure.
    - **Fees this year**: a figure, with a note such as "5 charges".
17. The tiles sit two to a row on phones and all in one row on wide screens. A lone tile fills the row.
    Figures shrink to fit instead of wrapping.
18. "Kept 86% of what came in" is now **"Saved 86%"**, with a green progress bar.
19. Net is red when it is negative.
20. The "Fees by bank" list is a card with bank logos and red amounts. It is hidden when there are no
    fees, and its explanatory paragraph is removed.

## Look and theme

21. **Light, dark or "Same as phone"** (the default) is under Settings > General > Appearance. The lock
    screen follows the choice too.
22. **The real Kise logo**, the green pocket from the app icon, now appears in the Home header, on the
    lock screen, on the welcome screen and on the About page. The padlock icon on the lock screen is
    gone.
23. **The notification icon is now the Kise pocket.** It was a generic wallet.
24. Small bank badges in transaction rows show the real bank logo instead of a coloured dot.
25. The Home Day/Week/Month card lost its outline, matching every other card. Its In and Out figures
    are now coloured.

## Settings, redesigned like Truecaller

26. The first page is a short list of areas. Each has a round green icon, a name and a line saying how
    it is set now:
    - **General**: for example "English · Ethiopian · Same as phone".
    - **Privacy and security**.
    - **Alerts and messages**.
    - **Backup**.
    - **Accounts and categories**.
    - **About Kise**: shows the version number.
27. Language, calendar, appearance and protection are no longer cramped button bars. Each is a row
    showing its current value. Tapping it opens a sheet where the chosen option has a green tick.
28. Alerts and messages holds message access, transaction alerts, the pop-up card, "Check for new
    messages" and unrecognised messages.
29. Backup holds Google backup and automatic backup, then "Back up now" and "Restore", then an "Export"
    section.
30. About Kise shows the logo, the version and the privacy promise. "Erase all data" sits at the bottom
    in red.
31. Tapping the "backup is old" banner on Home goes straight to Backup.

## Version

32. **Version reset to 1.0.0.** The internal build number keeps rising (19), so the update installs over
    1.11 without losing data. Android refuses to install a lower build number.
33. The first 1.0.0 files from long ago were moved to `dist/1.0.0-first/`, so they are not confused
    with this build.

## Checked, unchanged

- No internet permission (the build check passes). The app is still signed with the same key.
- Analysis is clean and all 84 tests pass.
- On the emulator, these all worked:
  - In light: Home, Reports and Settings.
  - In dark: Home, Activity and Reports.
  - Live import while the app is open, the notification and the pop-up card.
- To see the pop-up card, turn it on in Settings > Alerts and messages > Pop-up card and allow
  "Display over other apps" once. It never shows on the lock screen or when amounts are hidden.
