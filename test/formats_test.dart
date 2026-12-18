// Real wording from Ethiopian banks and wallets (names, numbers and references made up).
// Each line is a format people sent in or that banks use; every one must read fully.
import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/categorize/categorizer.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';

const corpus = <(String, String)>[
  (
    'telebirr',
    'Dear Solomon \nYou have received ETB 500.00 from Biniam Daniel(2519****2966)  on 17/12/2026 09:39:29. Your transaction number is DLH6OFVHWM. Your current E-Money Account balance is ETB 4,027.69.\nThank you for using telebirr\nEthio telecom',
  ),
  (
    'telebirr',
    'Dear Solomon\nYou have paid ETB 2.00 for package Telegram  Two hours  Package 480MB purchase made for 966036251 on 17/12/2026 08:38:21. Your transaction number is  DLH3OCNK59. Your current balance is ETB 3,663.69.To download your payment information please click this link: https://transactioninfo.ethiotelecom.et/receipt/DLH3OCNK59\nThank you for using telebirr\nEthio telecom\ntelecom',
  ),
  (
    'cbe',
    'Dear Mr Solomon your Account 1********1755 has been debited with ETB 40011.50 including Service charge 10.00 and VAT(15%) 1.50. Your Current Balance is ETB 9734.91. Thank you for Banking with CBE!. For feedback https://shorturl.at/auUX0',
  ),
  (
    'cbe',
    'Dear Solomon your Account 1*****1755 has been Credited with ETB 3,000.00 from Abebe Kebede, on 15/12/2026 at 10:22:11 with Ref No FT26349ABCDE Your Current Balance is ETB 12,734.91. Thank you for Banking with CBE! https://apps.cbe.com.et:100/?id=FT26349ABCDE12341755',
  ),
  (
    'cbe',
    'Dear Solomon your Account 1*****1755 has been debited with ETB 1,500.00. Your Current Balance is ETB 8,234.91. Thank you for Banking with CBE!',
  ),
  (
    'cbe',
    'Dear Solomon, You have transfered ETB 2,000.00 to Hana Girma on 15/12/2026 at 11:02:33 from your account 1*****1755. Your account has been debited with a S.charge of ETB 0 and 15% VAT of ETB0.00, with a total of ETB2000. Your Current Balance is ETB 6,234.91. Thank you for Banking with CBE! https://apps.cbe.com.et:100/?id=FT26349XYZAB12341755',
  ),
  (
    'cbe',
    'Dear Solomon your Account 1*****1755 has been Credited with ETB 25,000.00 for SALARY NOV 2026. Your Current Balance is ETB 31,234.91. Thank you for Banking with CBE!',
  ),
  (
    'cbe',
    'Dear Solomon your Account 1*****1755 has been debited with ETB 2,000.00 at ATM CBE BOLE BR on 12/12/2026. Your Current Balance is ETB 4,234.91.',
  ),
  (
    'cbe',
    'Dear Solomon your Account 1*****1755 has been debited with ETB 845.00 at SHOA SUPERMARKET BOLE (POS) on 12/12/2026. Your Current Balance is ETB 3,389.91.',
  ),
  ('cbe', 'ውድ ደንበኛችን ሂሳብ ቁጥርዎ 1*****1755 በ ብር 1,000.00 ገቢ ተደርጓል። ቀሪ ሂሳብዎ ብር 9,000.00 ነው።'),
  (
    'cbe',
    'Dear Solomon, You have transfered ETB 1,000.00 to telebirr account 251912345678 (Biniam Daniel) on 16/12/2026. Service charge of ETB 4.00 and VAT(15%) of ETB 0.60. Your Current Balance is ETB 5,000.00.',
  ),
  (
    'telebirr',
    'Dear Solomon You have paid ETB 345.00 to SHOA SUPERMARKET - BOLE BRANCH(12345) on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CD3. The service fee is ETB 0.00. Your current E-Money Account balance is ETB 3,318.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have paid ETB 1,250.00 for goods purchased from 512345 - KALDIS COFFEE BOLE on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CD4. Your current E-Money Account balance is ETB 2,068.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have bought airtime of ETB 25.00 for 251911223344 on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CD5. Your current E-Money Account balance is ETB 2,043.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have paid ETB 350.00 to pay bill for Ethiopian Electric Utility on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CD6. Your current E-Money Account balance is ETB 1,693.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have received ETB 2,000.00 from Commercial Bank of Ethiopia (1000****1755) on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CD7. Your current E-Money Account balance is ETB 3,693.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have transferred ETB 1,000.00 to Commercial Bank of Ethiopia account 1000****1755 (Solomon Asefa) on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CD8. Your current E-Money Account balance is ETB 2,693.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have transferred ETB 300.00 to Hana Girma(2519****4455) on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CD9. Your current E-Money Account balance is ETB 2,393.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have paid ETB 180.00 to Feres Transport(70011) on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CE1. Your current E-Money Account balance is ETB 2,213.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have withdrawn ETB 1,000.00 from agent Abel Shop (54321) on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CE2. Your current E-Money Account balance is ETB 1,213.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have paid ETB 99.00 for package Monthly Internet Package 12GB purchase made for 911223344 on 17/12/2026 08:38:21. Your transaction number is DLH3OCNK60. Your current balance is ETB 1,114.69.',
  ),
  (
    'boa',
    'Dear Solomon, your account 1*****78 was credited with ETB 5,000.00 by Abebe Kebede. Available Balance: ETB 15,000.00. Receipt: https://cs.bankofabyssinia.com/slip/?trx=FT26350ABCDE',
  ),
  (
    'boa',
    'Dear Solomon, your account 1*****78 was debited with ETB 300.00 for POS purchase at ZMALL. Available Balance: ETB 14,700.00',
  ),
  (
    'awash',
    'Dear Customer, your account 0132****001 has been credited with ETB 1,000.00 on 12-12-2026. Your balance is ETB 3,000.00',
  ),
  (
    'awash',
    'Dear Solomon, ETB 2,000.00 has been debited from your account 0132****001 for transfer to Hana Girma on 12/12/2026. Balance ETB 1,000.00',
  ),
  (
    'dashen',
    'Dear Solomon, Your account 50*****12 has been debited ETB 1,000.00 on 2026-12-12 15:20:11. Txn Ref: FT26346ABC12. Balance: ETB 4,000.00',
  ),
  (
    'dashen',
    'Dear Solomon, your account 50*****12 has been credited with ETB 7,500.00 from SELAM BEKELE. Balance: ETB 11,500.00',
  ),
  (
    'coop',
    'Dear Customer, Your Account 1000*****45 is Credited with ETB 2,000.00 on 12-Dec-2026. Your current balance is ETB 6,000.00. Thank you for banking with Coopbank.',
  ),
  (
    'mpesa',
    'UC12AB34CD Confirmed. You have received ETB 500.00 from ABEBE KEBEDE 251711223344 on 12/12/26 at 10:00 AM. New M-PESA balance is ETB 1,500.00.',
  ),
  (
    'mpesa',
    'UC12AB34CE Confirmed. ETB 200.00 sent to HANA GIRMA 251722334455 on 12/12/26 at 11:00 AM. New M-PESA balance is ETB 1,300.00. Transaction cost, ETB 1.00.',
  ),
  (
    'cbebirr',
    'You have received 500.00 Birr from Abebe Kebede 0911223344 on 12/12/2026. Your balance is 1,500.00 Birr.',
  ),
  (
    'hibret',
    'Dear Solomon, your account 1234****90 has been debited with ETB 600.00 for Ethio telecom airtime. Balance ETB 2,400.00',
  ),
  (
    'zemen',
    'Dear Customer, ETB 15,000.00 has been credited to your account 1234****90 for SALARY. Balance: ETB 20,000.00',
  ),
  (
    'wegagen',
    'Dear Customer, your account 0123****45 is debited by ETB 450.00 for transfer to Kebede Alemu. Balance: ETB 1,550.00',
  ),
  (
    'amhara',
    'Dear Solomon, you have sent ETB 750.00 to Almaz Tesfaye (9876****21). Ref: FT26350QWER1. Balance: ETB 3,250.00',
  ),
  (
    'cbe',
    'Dear Solomon your Account 1*****1755 has been debited with ETB 1,200.00 for Ethio telecom Postpaid bill. Your Current Balance is ETB 2,034.91.',
  ),
  (
    'telebirr',
    'Dear Solomon You have paid ETB 500.00 to Ethiopian Airlines(11111) on 15/12/2026 10:20:30. Your transaction number is DLF1AB2CE3. Your current E-Money Account balance is ETB 614.69.',
  ),
];

// (direction, kind, amount, fee + vat, balance, counterparty, category) for each message above.
const expected = <(String, String, double, double, double?, String?, String)>[
  ('credit', 'transfer', 500, 0, 4027.69, 'Biniam Daniel', 'Money received'),
  ('debit', 'airtime', 2, 0, 3663.69, 'Telegram Two hours Package 480MB', 'Airtime & internet'),
  ('debit', 'transfer', 40000, 11.5, 9734.91, null, 'Transfers out'),
  ('credit', 'transfer', 3000, 0, 12734.91, 'Abebe Kebede', 'Money received'),
  ('debit', 'other', 1500, 0, 8234.91, null, 'Other spending'),
  ('debit', 'transfer', 2000, 0, 6234.91, 'Hana Girma', 'Transfers out'),
  ('credit', 'other', 25000, 0, 31234.91, null, 'Salary'),
  ('debit', 'withdrawal', 2000, 0, 4234.91, null, 'Cash withdrawal'),
  ('debit', 'payment', 845, 0, 3389.91, 'Shoa Supermarket Bole', 'Food & groceries'),
  ('credit', 'other', 1000, 0, 9000, null, 'Other income'),
  ('debit', 'transfer', 1000, 4.6, 5000, 'Biniam Daniel', 'Transfers out'),
  ('debit', 'payment', 345, 0, 3318.69, 'Shoa Supermarket - Bole Branch', 'Food & groceries'),
  ('debit', 'payment', 1250, 0, 2068.69, 'Kaldis Coffee Bole', 'Food & groceries'),
  ('debit', 'airtime', 25, 0, 2043.69, null, 'Airtime & internet'),
  ('debit', 'bill', 350, 0, 1693.69, 'Ethiopian Electric Utility', 'Bills & utilities'),
  ('credit', 'transfer', 2000, 0, 3693.69, 'Commercial Bank of Ethiopia', 'Money received'),
  ('debit', 'transfer', 1000, 0, 2693.69, 'Solomon Asefa', 'Transfers out'),
  ('debit', 'transfer', 300, 0, 2393.69, 'Hana Girma', 'Transfers out'),
  ('debit', 'payment', 180, 0, 2213.69, 'Feres Transport', 'Transport'),
  ('debit', 'withdrawal', 1000, 0, 1213.69, 'Abel Shop', 'Cash withdrawal'),
  ('debit', 'airtime', 99, 0, 1114.69, 'Monthly Internet Package 12GB', 'Airtime & internet'),
  ('credit', 'transfer', 5000, 0, 15000, 'Abebe Kebede', 'Money received'),
  ('debit', 'payment', 300, 0, 14700, 'Zmall', 'Food & groceries'),
  ('credit', 'other', 1000, 0, 3000, null, 'Other income'),
  ('debit', 'transfer', 2000, 0, 1000, 'Hana Girma', 'Transfers out'),
  ('debit', 'other', 1000, 0, 4000, null, 'Other spending'),
  ('credit', 'transfer', 7500, 0, 11500, 'Selam Bekele', 'Money received'),
  ('credit', 'other', 2000, 0, 6000, null, 'Other income'),
  ('credit', 'transfer', 500, 0, 1500, 'Abebe Kebede', 'Money received'),
  ('debit', 'transfer', 200, 1, 1300, 'Hana Girma', 'Transfers out'),
  ('credit', 'transfer', 500, 0, 1500, 'Abebe Kebede', 'Money received'),
  ('debit', 'airtime', 600, 0, 2400, null, 'Airtime & internet'),
  ('credit', 'other', 15000, 0, 20000, null, 'Salary'),
  ('debit', 'transfer', 450, 0, 1550, 'Kebede Alemu', 'Transfers out'),
  ('debit', 'transfer', 750, 0, 3250, 'Almaz Tesfaye', 'Transfers out'),
  ('debit', 'other', 1200, 0, 2034.91, null, 'Airtime & internet'),
  ('debit', 'payment', 500, 0, 614.69, 'Ethiopian Airlines', 'Transport'),
];

void main() {
  final cats = [
    for (var i = 0; i < builtinCategories.length; i++)
      Category(id: i + 1, name: builtinCategories[i].$1, icon: '', color: 0, isIncome: builtinCategories[i].$5),
  ];
  final cz = Categorizer(rules: const [], categories: cats);

  test('every format reads with its name, amount and category', () {
    expect(expected.length, corpus.length);
    for (var i = 0; i < corpus.length; i++) {
      final (prov, body) = corpus[i];
      final (dir, kind, amount, charges, balance, cp, cat) = expected[i];
      final p = parseBody(prov, body);
      expect(p, isNotNull, reason: 'message ${i + 1}');
      final got = cz.categorize(counterparty: p!.counterparty, text: body, direction: p.direction, kind: p.kind);
      expect(
        (
          p.direction.name,
          p.kind.name,
          p.amount,
          double.parse((p.fee + p.vat).toStringAsFixed(2)),
          p.balance,
          p.counterparty,
          got == null ? null : cats[got - 1].name,
        ),
        (dir, kind, amount, charges, balance, cp, cat),
        reason: 'message ${i + 1} ($prov)',
      );
    }
  });

  test('names lose phone numbers and shouting, keep acronyms', () {
    expect(tidyName('ABEBE KEBEDE 251711223344'), 'Abebe Kebede');
    expect(tidyName('Biniam Daniel(2519****2966)'), 'Biniam Daniel');
    expect(tidyName('CBE BOLE BRANCH'), 'CBE Bole Branch');
    expect(tidyName('Selam  Awoke '), 'Selam Awoke');
  });
}
