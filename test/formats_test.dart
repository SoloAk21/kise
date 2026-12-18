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
  (
    'telebirr',
    'Dear Solomon,   \nYour outstanding credit amount has been paid successfully.  The paid amount is ETB 1,052.00, your monthly outstanding amount is ETB 0.00 and your total outstanding principal amount was ETB 0\nThank you for using telebirr \nEthio telecom in partnership with Siinqee Bank\nBank',
  ),
  (
    'telebirr',
    'Dear Eyasu You have received ETB 200.00 from Eyasu Zerihun(2519****4460) 101705 on 21/11/2026 16:56:57. Your transaction number is DKL9HC21YD. Your current E-Money Account balance is ETB 239.52. Thank you for using telebirr Ethio telecom',
  ),
  (
    'cbe',
    'Dear Peniel A debit transaction of ETB 3300.0. has occurred on your account 1********0152. Service charge of ETB 10.00 and VAT(15%) of ETB1.50 and Disaster Recovery(5%) of 0.50 with total of ETB3312.00 . Your current balance is ETB2,285.16. Thanks for Banking with CBE.',
  ),
  (
    'cbe',
    'Dear Miss Peniel your Account 1********0152 has been credited with ETB 10. Your Current Balance is ETB 2295.16. Thank you for Banking with CBE!',
  ),
  ('boa', 'Dear Peniel, your account 8*****97 was credited with ETB 200.00 by Peniel.'),
  (
    'telebirr',
    'Dear Peniel You have transferred ETB 2,500.00 to NITSHUFIKER GIRMA on 29/06/2026. The service fee is ETB 5.22 and 15% VAT on the service fee is ETB 0.78. Your current E-Money Account balance is ETB 103.60.',
  ),
  (
    'telebirr',
    'You have paid ETB 300.00 for goods purchased from 867087 - YEBAZ PLC. Your transaction number is DFT8D94VM1.',
  ),
  (
    'telebirr',
    'You have received ETB 2,500.00 by transaction number DFT8D94VMO from Bank of Abyssinia to your telebirr Account. Your current balance is ETB 2,609.60.',
  ),
  (
    'mpesa',
    'Dear Peniel, you have sent 2,353.00 Birr to Commercial Bank of Ethiopia on 28/6/26. Transaction number UFS08HMUXK. Transaction Fee 2.35 Birr. Your new M-PESA balance is 177,728.39 Birr.',
  ),
  (
    'mpesa',
    'Dear Peniel, you have paid 490.00 Birr to 50045 - London Cafe. Transaction Fee 0.00 Birr. Your M-PESA balance is 1,143.53 Birr.',
  ),
  (
    'mpesa',
    'Dear Peniel, you have received salary of 180,926.81 Birr from SAFARICOM on 24/6/26. Your new M-PESA balance is 181,990.34 Birr.',
  ),
  (
    'mpesa',
    'Dear Peniel, you have received 100.00 Birr from Abel on 16/6/26. Your current M-PESA balance is 1,633.53 Birr.',
  ),
  ('cbe', 'Your CBE account 100099884321 has been debited ETB 1200.00 paid to Ethio Net Supply. Ref: FT261199AB.'),
  (
    'awash',
    'Awash Bank: Account 0132*****9988 credited with ETB 9,000.00. Available Balance is ETB 90,000.00. Ref: AW7712AB',
  ),
  (
    'cbe',
    'Your Account 1000***456 Credited with Birr 750.25 by Mobile Banking. Ref No: FT98765ZYXW. Commercial Bank of Ethiopia.',
  ),
  (
    'awash',
    'Dear Customer, your transfer of 500 ETB was successful. View receipt: https://awashpay.awashbank.com:8225/-E4092F0CEBDB-205TGG',
  ),
  (
    'dashen',
    'Dear Customer, your transfer of 1,600 ETB was successful. View receipt: https://receipt.dashensuperapp.com/receipt/641OBTS2518100WH',
  ),
  ('telebirr', 'ውድ ደንበኛችን ከ አበበ ከበደ(2519****1234) 500.00 ብር ተቀብለዋል። የግብይት ቁጥርዎ DLH6OFVHW1 ነው። ቀሪ ሂሳብዎ 4,527.69 ብር ነው።'),
  ('telebirr', 'ውድ ደንበኛችን ለ ሀና ግርማ(2519****4455) 300.00 ብር ልከዋል። የግብይት ቁጥርዎ DLH6OFVHW2 ነው። ቀሪ ሂሳብዎ 4,227.69 ብር ነው።'),
  (
    'telebirr',
    'Dear Solomon, You have received a loan of ETB 1,000.00 from Endekise. Your transaction number is DLH6OFVHW3. Your current E-Money Account balance is ETB 5,227.69. Ethio telecom in partnership with Dashen Bank',
  ),
  (
    'cbe',
    'Dear Solomon, ETB 5300.00 is paid on 12 Dec, 2026 for Loan Id LD2634500001. Your Current Balance is ETB 4,434.91.',
  ),
  (
    'cbe',
    'Dear Solomon your Account 1*****1755 has been debited with ETB 5,000.00 at CBE ATM BOLE on 12/12/2026 for cash withdrawal. Your Current Balance is ETB 434.91.',
  ),
  (
    'telebirr',
    'Dear Solomon You have paid ETB 1,500.00 for Ethiopian Electric Utility bill. Your transaction number is DLH6OFVHW4. Your current E-Money Account balance is ETB 3,727.69.',
  ),
  (
    'telebirr',
    'Dear Solomon You have paid ETB 3,000.00 to Addis Ababa Water and Sewerage Authority(10101) on 15/12/2026. Your transaction number is DLH6OFVHW5. Your current E-Money Account balance is ETB 727.69.',
  ),
  (
    'coop',
    'Dear Customer, Your account 1000***1234 has been debited with ETB 750.00 for Fund Transfer to ABEBE KEBEDE. Your current balance is ETB 5,250.00. Thank you for Banking with Coopbank.',
  ),
  (
    'abay',
    'Dear Customer, You have received ETB 1,250.00 from SAMUEL TADESSE to your account 2011****45 on 13-Dec-2026. Available balance: ETB 8,600.00',
  ),
  (
    'zemen',
    'Dear Customer, ETB 3,000.00 has been withdrawn from your account 1234****90 at ATM ZB BOLE on 12/12/2026. Balance: ETB 7,000.00',
  ),
  (
    'enat',
    'Dear Customer, your account 0123***45 has been credited with ETB 4,500.00 via RTGS from Dashen Bank. Balance ETB 9,500.00',
  ),
  (
    'wegagen',
    'Dear Customer, a POS purchase of ETB 1,230.00 at SAFEWAY SUPERMARKET was made from your account 0123***45 on 14/12/2026. Balance: ETB 8,270.00',
  ),
  (
    'hibret',
    'Dear Customer, ETB 2,000.00 has been transferred from your account 1234***90 to 1000***5678 - MEKDES ALEMU on 15/12/2026. Ref: FT26349HB001. Balance: ETB 3,000.00',
  ),
  (
    'awash',
    'Dear Customer, You have received ETB 750.00 from 0911***456 - Tigist Haile on 2026-12-13 10:10:10. Your Available Balance is ETB 2,850.00. Transaction ID: 2612ABCD9',
  ),
  (
    'boa',
    'Dear Customer, your account 1*****78 was credited with ETB 18,000.00 for Salary of December 2026 by ABC TRADING PLC. Available Balance: ETB 20,000.00',
  ),
  (
    'dashen',
    'Dear Customer, You have made a purchase of ETB 650.00 at KALDIS COFFEE using your Dashen card ending 1234 on 14/12/2026. Balance: ETB 3,350.00',
  ),
  (
    'cbebirr',
    'You have paid 120.00 Birr to Merchant 12345 SHOA SHOPPING CENTER on 12/12/2026. Your balance is 380.00 Birr.',
  ),
  (
    'telebirr',
    'Dear Solomon You have bought ETB 50.00 airtime for 251922334455 on 15/12/2026. Your transaction number is DLF1AB2CF1. Your current E-Money Account balance is ETB 950.00.',
  ),
  (
    'telebirr',
    'Dear Solomon You have received ETB 5,000.00 from Commercial Bank of Ethiopia account 1000****1755 (Solomon Asefa) on 15/12/2026. Your transaction number is DLF1AB2CF2. Your current E-Money Account balance is ETB 5,950.00.',
  ),
  (
    'mpesa',
    'UC12AB34CF Confirmed. You bought ETB 20.00 of airtime on 12/12/26 at 11:30 AM. New M-PESA balance is ETB 1,280.00.',
  ),
  (
    'cbe',
    'Dear Solomon your Account 1*****1755 has been credited with ETB 500.00 as reversal of a failed transaction. Your Current Balance is ETB 935.91.',
  ),
  (
    'siinqee',
    'Dear Customer, Your Siinqee Bank account 1***234 has been debited with ETB 1,000.00 for transfer to telebirr 251911223344. Balance: ETB 2,000.00',
  ),
  (
    'cbe',
    'Dear Solomon your Account 1*****1755 has been debited with ETB 300.00 for Airtime purchase for 0911223344. Your Current Balance is ETB 635.91.',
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
  ('debit', 'bill', 1200, 0, 2034.91, null, 'Airtime & internet'),
  ('debit', 'payment', 500, 0, 614.69, 'Ethiopian Airlines', 'Transport'),
  ('debit', 'loan', 1052, 0, null, 'Siinqee Bank', 'Loan repayment'),
  ('credit', 'transfer', 200, 0, 239.52, 'Eyasu Zerihun', 'Money received'),
  ('debit', 'transfer', 3300, 12, 2285.16, null, 'Transfers out'),
  ('credit', 'other', 10, 0, 2295.16, null, 'Other income'),
  ('credit', 'transfer', 200, 0, null, 'Peniel', 'Money received'),
  ('debit', 'transfer', 2500, 6, 103.6, 'Nitshufiker Girma', 'Transfers out'),
  ('debit', 'payment', 300, 0, null, 'Yebaz PLC', 'Other spending'),
  ('credit', 'transfer', 2500, 0, 2609.6, 'Bank of Abyssinia', 'Money received'),
  ('debit', 'transfer', 2353, 2.35, 177728.39, 'Commercial Bank of Ethiopia', 'Transfers out'),
  ('debit', 'payment', 490, 0, 1143.53, 'London Cafe', 'Food & groceries'),
  ('credit', 'transfer', 180926.81, 0, 181990.34, 'Safaricom', 'Salary'),
  ('credit', 'transfer', 100, 0, 1633.53, 'Abel', 'Money received'),
  ('debit', 'payment', 1200, 0, null, 'Ethio Net Supply', 'Other spending'),
  ('credit', 'other', 9000, 0, 90000, null, 'Other income'),
  ('credit', 'other', 750.25, 0, null, null, 'Other income'),
  ('debit', 'transfer', 500, 0, null, null, 'Transfers out'),
  ('debit', 'transfer', 1600, 0, null, null, 'Transfers out'),
  ('credit', 'transfer', 500, 0, 4527.69, 'አበበ ከበደ', 'Money received'),
  ('debit', 'transfer', 300, 0, 4227.69, 'ሀና ግርማ', 'Transfers out'),
  ('credit', 'loan', 1000, 0, 5227.69, 'Endekise', 'Loan received'),
  ('debit', 'loan', 5300, 0, 4434.91, null, 'Loan repayment'),
  ('debit', 'withdrawal', 5000, 0, 434.91, null, 'Cash withdrawal'),
  ('debit', 'bill', 1500, 0, 3727.69, 'Ethiopian Electric Utility', 'Bills & utilities'),
  ('debit', 'payment', 3000, 0, 727.69, 'Addis Ababa Water and Sewerage Authority', 'Bills & utilities'),
  ('debit', 'transfer', 750, 0, 5250, 'Abebe Kebede', 'Transfers out'),
  ('credit', 'transfer', 1250, 0, 8600, 'Samuel Tadesse', 'Money received'),
  ('debit', 'withdrawal', 3000, 0, 7000, null, 'Cash withdrawal'),
  ('credit', 'transfer', 4500, 0, 9500, 'Dashen Bank', 'Money received'),
  ('debit', 'payment', 1230, 0, 8270, 'Safeway Supermarket', 'Food & groceries'),
  ('debit', 'transfer', 2000, 0, 3000, 'Mekdes Alemu', 'Transfers out'),
  ('credit', 'transfer', 750, 0, 2850, 'Tigist Haile', 'Money received'),
  ('credit', 'transfer', 18000, 0, 20000, 'Abc Trading PLC', 'Salary'),
  ('debit', 'payment', 650, 0, 3350, 'Kaldis Coffee', 'Food & groceries'),
  ('debit', 'payment', 120, 0, 380, 'Shoa Shopping Center', 'Food & groceries'),
  ('debit', 'airtime', 50, 0, 950, null, 'Airtime & internet'),
  ('credit', 'transfer', 5000, 0, 5950, 'Solomon Asefa', 'Money received'),
  ('debit', 'airtime', 20, 0, 1280, null, 'Airtime & internet'),
  ('credit', 'other', 500, 0, 935.91, null, 'Other income'),
  ('debit', 'transfer', 1000, 0, 2000, 'telebirr', 'Transfers out'),
  ('debit', 'airtime', 300, 0, 635.91, null, 'Airtime & internet'),
];

void main() {
  final cats = [
    for (var i = 0; i < builtinCategories.length; i++)
      Category(id: i + 1, name: builtinCategories[i].$1, icon: '', color: 0, isIncome: builtinCategories[i].$5),
  ];
  final cz = Categorizer(rules: const [], categories: cats);

  test('every format reads with its name, amount and category', () {
    expect(expected.length, corpus.length);
    final wrong = <String>[];
    for (var i = 0; i < corpus.length; i++) {
      final (prov, body) = corpus[i];
      final p = parseBody(prov, body);
      if (p == null) {
        wrong.add('#${i + 1} $prov: not read');
        continue;
      }
      final got = cz.categorize(counterparty: p.counterparty, text: body, direction: p.direction, kind: p.kind);
      final read = (
        p.direction.name,
        p.kind.name,
        p.amount,
        double.parse((p.fee + p.vat).toStringAsFixed(2)),
        p.balance,
        p.counterparty,
        got == null ? null : cats[got - 1].name,
      );
      if (read != expected[i]) wrong.add('#${i + 1} $prov: got $read, want ${expected[i]}');
    }
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  });

  test('messages that move no money are left out', () {
    for (final (prov, body) in const [
      ('boa', 'Dear PINIEL, ETB 2440.00 is Locked From Your Account Number 8*****97.'),
      ('telebirr', 'Your telebirr OTP verification code is 994812. Do not share this code.'),
      ('telebirr', 'Dear customer, your Endekise credit limit is ETB 2,000.00. Dial *127# to borrow.'),
      ('telebirr', 'Dear Customer, your loan of ETB 1,000.00 is due on 20/12/2026. Please repay on time.'),
      ('cbe', 'Dear Customer, your transfer of ETB 300.00 failed due to insufficient balance.'),
      ('telebirr', 'Dear Solomon, your monthly outstanding amount is ETB 1,052.00. Please pay before 30/12/2026.'),
      // Real Apollo (BoA) adverts a user received, 2026-12-18: they name 100,000 birr and words like
      // "deposit" and "transfer", but tell you what to do; nothing moved.
      (
        'boa',
        'ውድ ደንበኛችን! \n\nወደ 100,000 ብር ብድር የሚያደርስዎትን ጉዞ በ3 ቀላል ደረጃዎች ይጀምሩ፦\n\n\n1. ገንዘብ ገቢ ያድርጉ: ከTelebirr ወይም ከሌላ ባንክ ወደ Bank of Abyssinia የስልክ ቁጥርዎን እንደ አካውንት ተጠቅመው ያስተላልፉ (ወይም በአቢሲንያ ባንክ ቅርንጫፍ በጥሬ ገንዘብ ያስገቡ)።\n2. ግብይት ይፈጽሙ: በአፖሎ መተግበሪያ ክፍያዎችን እና ዝውውሮችን ያካሂዱ።\n3. ዕድልዎን ይክፈቱ: የሂሳብ እንቅስቃሴዎን በማሳደግ የብድር ተጠቃሚ ይሁኑ!\nአፖሎ መተግበሪያውን ከከፕሌይስቶር ወይም ከአፕ ስቶር ያውርዱ ወይም ከታች ያለውን ሊንክ በመጫን ያውርዱ https://onelink.to/apollo\nለበለጠ መረጃ 8397/3',
      ),
      (
        'boa',
        'እስከ 100,000 ብር ለመበደር ሚስጥሩ ቀላል ነው!  \n\nብዙዎች የአፖሎ ሂሳብ ከከፈቱ በኋላ  ወዲያው 100,000 ብር መበደር እንደሚችሉ ያስባሉ። እውነታው ግን ይሄ ሳይሆን መደበኛ የወጪና ገቢ እንቅስቃሴ ያሳዩ፣ እንዲሁም የመጀመሪያ ዙር ብድርዎን ከቀኑ በፊት ይክፈሉ። ይህን ካደረጉ እስከ 100,000 ብር ብድር ማግኘት ቀላል ነው! ዕድሉ በእጅዎ ነው!\nመተግበሪያውን ያውርዱና የአገልግሎቱ ተጠቃሚ ይሁኑ።   \nhttps://onelink.to/pf962z',
      ),
    ]) {
      expect(parseBody(prov, body), isNull, reason: body);
    }
  });

  test('names lose phone numbers and shouting, keep acronyms', () {
    expect(tidyName('ABEBE KEBEDE 251711223344'), 'Abebe Kebede');
    expect(tidyName('Biniam Daniel(2519****2966)'), 'Biniam Daniel');
    expect(tidyName('CBE BOLE BRANCH'), 'CBE Bole Branch');
    expect(tidyName('Selam  Awoke '), 'Selam Awoke');
  });

  test('every name rule has its quick check', () => expect(counterpartyKeysAligned, isTrue));
}
