import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

// Made-up people and numbers only.
RawSms sms(int id, String from, String body) =>
    RawSms(id: id, address: from, body: body, date: DateTime(2026, 12, 1, 8).add(Duration(hours: id)));

String teleIn(String name, num amount, num bal, String ref) =>
    'Dear $name You have received ETB ${amount.toStringAsFixed(2)} from Meron Haile (2519****1234) on 02/11/2026 18:20:10. '
    'Your transaction number is $ref. Your current E-Money Account balance is ETB ${bal.toStringAsFixed(2)}.';
String teleAir(String name, num amount, num bal, String ref) =>
    'Dear $name You have recharged ETB ${amount.toStringAsFixed(2)} airtime for 251911223344 on 03/11/2026 09:00:00. '
    'Your transaction number is $ref. Your current E-Money Account balance is ETB ${bal.toStringAsFixed(2)}.';
String cbeIn(String name, String acct, num amount, num bal) =>
    'Dear $name your Account 1*****$acct has been Credited with ETB ${amount.toStringAsFixed(2)} from Abebe Kebede, '
    'on 15/12/2026 at 10:22:11. Your Current Balance is ETB ${bal.toStringAsFixed(2)}. Thank you for Banking with CBE!';
String cbeOut(String name, String acct, num amount, num bal) =>
    'Dear $name your Account 1*****$acct has been debited with ETB ${amount.toStringAsFixed(2)}. '
    'Your Current Balance is ETB ${bal.toStringAsFixed(2)}. Thank you for Banking with CBE!';

void main() {
  late Directory dir;
  late Repository r;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('kise_foreign');
    r = Repository(openDatabase('${dir.path}/t.db', Uint8List(32)..fillRange(0, 32, 5)))..seedIfEmpty();
  });
  tearDown(() {
    r.close();
    dir.deleteSync(recursive: true);
  });

  List<Account> accts(String provider) => r.accounts().where((a) => a.providerId == provider).toList();
  double netWorth() => r.accounts().fold(0.0, (t, a) => t + (a.inTotal && !a.apart ? a.balance ?? 0 : 0));

  test("a friend's SIM on a wallet: their messages get their own account, out of the totals", () {
    r.importSms([
      sms(1, '127', teleIn('Abebe', 500, 500, 'AA11BB22C1')),
      sms(2, '127', teleAir('Abebe', 50, 450, 'AA11BB22C2')),
      sms(3, '127', teleIn('Abebe', 100, 550, 'AA11BB22C3')),
      sms(4, '127', teleIn('Yohannes', 2000, 2000, 'AA11BB22C4')), // the friend's SIM
    ]);
    expect(r.splitForeign('Abebe'), isTrue);
    final list = accts('telebirr');
    expect(list, hasLength(2));
    final mine = list.singleWhere((a) => a.whose == Whose.mine);
    final his = list.singleWhere((a) => a.whose == Whose.other);
    expect(mine.balance, 550);
    expect(his.balance, 2000);
    expect(his.inTotal, isFalse);
    expect(his.numberHint, isEmpty); // nothing like "@yohannes" on screen
    expect(r.getSetting('acct_holder_${his.id}'), 'Yohannes');
    expect(r.getSetting('whose_auto_${his.id}'), '1');
    expect(netWorth(), 550);
    expect(r.splitForeign('Abebe'), isFalse); // nothing left to do
  });

  test('new messages after the split land in the right account', () {
    r.importSms([
      sms(1, '127', teleIn('Abebe', 500, 500, 'AB11BB22C1')),
      sms(2, '127', teleIn('Abebe', 100, 600, 'AB11BB22C2')),
      sms(3, '127', teleIn('Yohannes', 2000, 2000, 'AB11BB22C3')),
    ]);
    r.splitForeign('Abebe');
    r.importSms([
      sms(4, '127', teleIn('Abebe', 10, 610, 'AB11BB22C4')),
      sms(5, '127', teleAir('Yohannes', 100, 1900, 'AB11BB22C5')),
    ]);
    r.splitForeign('Abebe');
    final mine = accts('telebirr').singleWhere((a) => a.whose == Whose.mine);
    final his = accts('telebirr').singleWhere((a) => a.whose == Whose.other);
    expect(mine.balance, 610);
    expect(his.balance, 1900);
    expect(r.transactions().where((t) => t.accountId == his.id), hasLength(2));
  });

  test("a friend's bank account (its own number) becomes someone else's as it is", () {
    r.importSms([
      sms(1, 'CBE', cbeIn('Abebe', '1234', 1000, 5000)),
      sms(2, 'CBE', cbeOut('Abebe', '1234', 200, 4800)),
      sms(3, 'CBE', cbeIn('Yohannes', '7777', 3000, 3000)),
    ]);
    r.splitForeign('Abebe');
    final his = accts('cbe').singleWhere((a) => a.numberHint == '7777');
    expect(his.whose, Whose.other);
    expect(his.inTotal, isFalse);
    expect(r.getSetting('acct_holder_${his.id}'), 'Yohannes');
    expect(accts('cbe').singleWhere((a) => a.numberHint == '1234').whose, Whose.mine);
    expect(netWorth(), 4800);
  });

  test('one account greeting the person and someone else is joint, and off by default', () {
    r.importSms([
      sms(1, 'CBE', cbeIn('Abebe', '1234', 1000, 5000)),
      sms(2, 'CBE', cbeOut('Abebe', '1234', 100, 4900)),
      sms(3, 'CBE', cbeOut('Hana', '1234', 100, 4800)),
    ]);
    r.splitForeign('Abebe');
    final a = accts('cbe').single;
    expect(a.whose, Whose.joint);
    expect(a.inTotal, isFalse);
    expect(r.transactions().where((t) => t.accountId == a.id), hasLength(3)); // nothing moved out
  });

  test('a joint account the person sets by hand is off by default too, and can be switched on', () {
    r.importSms([sms(1, 'CBE', cbeIn('Abebe', '1234', 1000, 5000))]);
    final id = accts('cbe').single.id;
    r.updateAccount(id, whose: Whose.joint);
    expect(accts('cbe').single.inTotal, isFalse);
    r.updateAccount(id, inTotal: true);
    expect(accts('cbe').single.inTotal, isTrue);
  });

  test('a nickname the bank uses more than the name is not moved out', () {
    r.importSms([
      for (var i = 1; i <= 4; i++) sms(i, '127', teleIn('Abi', 10, 10.0 * i, 'NN11BB22C$i')),
      sms(5, '127', teleIn('Abebe', 10, 50, 'NN11BB22C5')),
    ]);
    expect(r.splitForeign('Abebe'), isFalse);
    expect(accts('telebirr'), hasLength(1));
  });

  test('Dear Customer, a short name, a spelling slip and a title all count as the person', () {
    r.importSms([
      sms(1, '127', teleIn('Abebe', 100, 100, 'SS11BB22C1')),
      sms(2, '127', teleIn('Customer', 100, 200, 'SS11BB22C2')),
      sms(3, '127', teleIn('Abe', 100, 300, 'SS11BB22C3')),
      sms(4, '127', teleIn('Abeebe', 100, 400, 'SS11BB22C4')),
      sms(5, '127', teleIn('Mr. Abebe', 100, 500, 'SS11BB22C5')),
    ]);
    expect(r.splitForeign('Abebe'), isFalse);
    expect(accts('telebirr').single.balance, 500);
  });

  test('an account whose owner the person chose is left alone', () {
    r.importSms([
      sms(1, 'CBE', cbeIn('Abebe', '1234', 1000, 5000)),
      sms(2, 'CBE', cbeIn('Abebe', '1234', 1000, 6000)),
      sms(3, 'CBE', cbeIn('Yohannes', '7777', 3000, 3000)),
    ]);
    final his = accts('cbe').singleWhere((a) => a.numberHint == '7777');
    r.setSetting('whose_by_user_${his.id}', '1');
    r.splitForeign('Abebe');
    expect(accts('cbe').singleWhere((a) => a.numberHint == '7777').whose, Whose.mine);
  });

  test('a business greeting is not treated as a person', () {
    r.importSms([
      sms(1, 'CBE', cbeIn('Abebe', '1234', 1000, 5000)),
      sms(2, 'CBE', cbeIn('Abebe', '1234', 1000, 6000)),
      sms(3, 'CBE', cbeIn('ABC TRADING PLC', '8888', 3000, 3000)),
    ]);
    r.splitForeign('Abebe');
    expect(accts('cbe').singleWhere((a) => a.numberHint == '8888').whose, Whose.mine); // autoWhose's job
  });

  test("money sent to the friend's account on this phone is spending again, not a move between own accounts", () {
    r.importSms([
      sms(1, 'CBE', cbeIn('Abebe', '1234', 1000, 5000)),
      sms(2, 'CBE', cbeIn('Abebe', '1234', 1000, 6000)),
      sms(3, '127', teleIn('Abebe', 100, 100, 'TT11BB22C1')),
      sms(4, '127', teleIn('Abebe', 100, 200, 'TT11BB22C2')),
      sms(5, 'CBE',
          'Dear Abebe You have successfully transferred ETB2,000.00 from account 1**1234 to telebirr 2519****9999 '
          '(Yohannes Tadesse). Your current balance is ETB4,000.00. Thanks for Banking with CBE.'),
      RawSms(id: 6, address: '127', date: DateTime(2026, 12, 1, 13, 2), body:
          'Dear Yohannes You have received ETB 2,000.00 from Commercial Bank of Ethiopia on 02/12/2026 13:00:10. '
          'Your transaction number is TT11BB22C3. Your current E-Money Account balance is ETB 2,000.00.'),
    ]);
    Tx sentTx() => r.transactions().where((t) => t.amount == 2000 && t.direction == Direction.debit).single;
    expect(sentTx().excluded, isTrue); // paired as a move between own accounts while it sat in Abebe's telebirr
    r.splitForeign('Abebe');
    final sent = r.transactions().where((t) => t.amount == 2000 && t.direction == Direction.debit).single;
    expect(sent.excluded, isFalse);
    expect(accts('telebirr').singleWhere((a) => a.whose == Whose.mine).balance, 200);
  });
}
