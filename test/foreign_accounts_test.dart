import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/app_state.dart';
import 'package:kise/core/crypto/crypto.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';
import 'package:kise/security/key_manager.dart';

import 'key_manager_test.dart' show FakeWrapper;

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
  TestWidgetsFlutterBinding.ensureInitialized();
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

  group('filed without asking', () {
    late AppState s;
    void open() {
      s = AppState()
        ..keys = KeyManager(FakeWrapper(), File('${dir.path}/keys.json'), kdf: KdfParams.testing)
        ..useRepository(r);
      s.autoWhose();
    }

    Account at(String hint) => s.accounts.singleWhere((a) => a.numberHint == hint);

    setUp(() => r.importSms([
      for (var i = 1; i <= 5; i++) sms(i, 'CBE', cbeIn('Abebe', '1234', 100, 1000.0 * i)),
    ]));

    test('a clear stranger is filed silently, a single greeting is filed and marked', () {
      r.importSms([
        for (var i = 10; i <= 13; i++) sms(i, 'CBE', cbeIn('Yohannes', '7777', 100, 100.0 * i)),
        sms(20, 'CBE', cbeIn('Meron', '5555', 100, 900)),
      ]);
      open();
      expect(at('7777').whose, Whose.other);
      expect(at('5555').whose, Whose.other);
      expect(s.netWorth, 5000);
      expect(s.whoseQuestions.map((q) => (q.$1.numberHint, q.$2)), [('5555', 'Meron')]);
      s.confirmWhose(at('5555').id);
      s.autoWhose();
      expect(s.whoseQuestions, isEmpty);
      expect(at('5555').whose, Whose.other);
    });

    test('another person with the same first name is filed and marked; a correction stays', () {
      r.setSetting('profile_name', 'Abebe Kebede');
      r.importSms([
        for (var i = 10; i <= 13; i++) sms(i, 'CBE', cbeIn('ABEBE TESFAYE', '7777', 100, 100.0 * i)),
      ]);
      open();
      expect(at('7777').whose, Whose.other);
      expect(s.whoseQuestions.single.$1.numberHint, '7777');
      s.setWhose(at('7777').id, Whose.mine);
      s.autoWhose();
      expect(at('7777').whose, Whose.mine);
      expect(s.whoseQuestions, isEmpty);
    });

    test('comes back by itself when the name Kise had was wrong', () {
      r.setSetting('profile_name', 'Abebe Kebede');
      r.importSms([
        for (var i = 10; i <= 13; i++) sms(i, 'CBE', cbeIn('ABEBE TESFAYE', '7777', 100, 100.0 * i)),
      ]);
      open();
      expect(at('7777').apart, isTrue);
      s.setProfileName('Abebe');
      s.autoWhose();
      expect(at('7777').whose, Whose.mine);
      expect(at('7777').inTotal, isTrue);
    });

    test('two names on one greeting: joint, off, counted by the share once switched on', () {
      r.importSms([
        for (var i = 10; i <= 12; i++) sms(i, 'CBE', cbeIn('ABEBE AND SARA', '7777', 100, 2000)),
      ]);
      open();
      final id = at('7777').id;
      expect(at('7777').whose, Whose.joint);
      expect(at('7777').apart, isTrue);
      expect(s.whoseQuestions, isEmpty);
      expect(s.netWorth, 5000);
      s.mutate((r) => r.updateAccount(id, inTotal: true));
      expect(s.netWorth, 7000);
      s.setShare(id, 50);
      expect(s.netWorth, 6000);
    });

    test('accounts that name nobody count, and are marked once', () {
      r.importSms([sms(10, 'CBE', cbeIn('Customer', '7777', 100, 300))]);
      open();
      expect(s.netWorth, 5300);
      expect(s.unnamedAccounts.single.numberHint, '7777');
      s.confirmMine(s.unnamedAccounts);
      s.autoWhose();
      expect(s.unnamedAccounts, isEmpty);
    });
  });

  test("a removed account leaves nothing behind, isn't read again, and can be brought back", () {
    final all = [
      sms(1, 'CBE', cbeIn('Abebe', '1234', 1000, 5000)),
      sms(2, 'CBE', cbeIn('Abebe', '1234', 1000, 6000)),
      sms(3, 'CBE', cbeIn('Yohannes', '7777', 3000, 3000)),
      sms(4, '127', teleIn('Abebe', 500, 500, 'DR11BB22C1')),
      sms(5, '127', teleIn('Abebe', 100, 600, 'DR11BB22C2')),
      sms(6, '127', teleIn('Yohannes', 2000, 2000, 'DR11BB22C3')),
    ];
    r.importSms(all);
    r.splitForeign('Abebe');
    final his = r.accounts().where((a) => a.whose == Whose.other).toList();
    expect(his, hasLength(2));
    for (final a in his) {
      expect(r.canDrop(a.id), isTrue);
      r.dropAccount(a.id);
    }
    expect(r.droppedAccounts, unorderedEquals([('cbe', '7777'), ('telebirr', '@yohannes')]));
    expect(r.transactions().where((t) => t.raw!.contains('Yohannes')), isEmpty);
    r.importSms([...all, sms(7, 'CBE', cbeIn('Yohannes', '7777', 10, 3010)), sms(8, '127', teleIn('Abebe', 5, 605, 'DR11BB22C4'))]);
    r.splitForeign('Abebe');
    expect(r.accounts(), hasLength(2));
    expect(netWorth(), 6605);
    r.readDroppedAgain('cbe', '7777');
    r.importSms(all);
    r.splitForeign('Abebe');
    expect(accts('cbe').singleWhere((a) => a.numberHint == '7777').whose, Whose.other);
    expect(accts('telebirr'), hasLength(1));
  });

  test('money moved between an own and a joint account is neither income nor spending', () {
    r.importSms([
      sms(1, 'CBE',
          'Dear Abebe You have successfully transferred ETB400.00 from account 1**1234 to account 1**7318 '
          '(Almaz Tesfaye). Your current balance is ETB4,600.00. Thanks for Banking with CBE.'),
      RawSms(id: 2, address: '127', date: DateTime(2026, 12, 1, 9, 2), body: teleIn('Abebe', 400, 400, 'JJ11BB22C1')),
    ]);
    r.updateAccount(accts('telebirr').single.id, whose: Whose.joint);
    expect(r.transactions().every((t) => t.excluded), isTrue);
  });
}
