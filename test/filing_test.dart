// One answer files a payee's past and future payments, never the ones filed by hand; the reason
// someone typed decides; the same sum every month is asked about first.
import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/analytics/analytics.dart';
import 'package:kise/core/analytics/unfiled.dart';
import 'package:kise/core/categorize/categorizer.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/receipt.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/filing.dart';
import 'package:kise/data/repository.dart';

void main() {
  late Repository r;
  late Map<String, int> cat;
  final now = DateTime.now();
  var bal = 90000.0;

  RawSms sent(int id, String name, double amount, int daysAgo, {String extra = ''}) {
    bal -= amount;
    return RawSms(
      id: id,
      address: 'CBE',
      body:
          'Dear Selam, You have transfered ETB ${amount.toStringAsFixed(2)} to $name on 03/11/2026 at 10:22:33 from '
          'your account 1*****1234.$extra Your Current Balance is ETB ${bal.toStringAsFixed(2)}.',
      date: now.subtract(Duration(days: daysAgo)),
    );
  }

  Tx tx(int sms) => r.transactions().firstWhere((t) => t.smsId == sms);
  String? name(int sms) => r.categories().where((c) => c.id == tx(sms).categoryId).firstOrNull?.name;

  setUp(() {
    bal = 90000;
    r = Repository(openDatabase(':memory:', null))
      ..seedIfEmpty()
      ..reconcile();
    cat = {for (final c in r.categories()) c.name: c.id};
  });
  tearDown(() => r.close());

  test('one answer files the payee before and after, but not what was filed by hand', () {
    r.importSms([
      sent(1, 'Almaz Tola', 500, 30),
      sent(2, 'Almaz Tola', 700, 20),
      sent(3, 'ALMAZ TOLA', 90, 10),
      sent(4, 'Almaz Tolasa', 90, 9),
    ]);
    expect(name(1), 'Transfers out');
    r.fileTx(tx(2), cat['Health'], once: true);
    expect(r.fileTx(tx(3), cat['Rent & home']), hasLength(1));
    expect(
      [
        for (final i in [1, 2, 3, 4]) name(i),
      ],
      ['Rent & home', 'Health', 'Rent & home', 'Transfers out'],
    );
    r.importSms([sent(5, 'Almaz Tola', 500, 1)]);
    expect(name(5), 'Rent & home');
    // Changing one's mind: the newest answer speaks for the rest.
    r.fileTx(tx(5), cat['Education']);
    expect(
      [
        for (final i in [1, 2, 3, 5]) name(i),
      ],
      ['Education', 'Health', 'Rent & home', 'Education'],
    );
    expect(r.filedPayees(), hasLength(1));
    r.importSms([sent(6, 'Almaz Tola', 5, 0)]);
    expect(name(6), 'Education');
  });

  test('"only this one" puts the others back and is not learned for the payee', () {
    r.importSms([sent(1, 'Almaz Tola', 500, 30), sent(2, 'Almaz Tola', 700, 20), sent(3, 'Almaz Tola', 90, 10)]);
    final others = r.fileTx(tx(3), cat['Shopping']);
    r.onlyThisOne(tx(3).id, others);
    expect(
      [
        for (final i in [1, 2, 3]) name(i),
      ],
      ['Transfers out', 'Transfers out', 'Shopping'],
    );
    r.importSms([sent(4, 'Almaz Tola', 5, 0)]);
    expect(name(4), 'Transfers out');
  });

  test('a parser update never changes what the person filed', () {
    r.importSms([sent(1, 'Almaz Tola', 500, 30), sent(2, 'Almaz Tola', 700, 20)]);
    r.fileTx(tx(1), cat['Shopping'], once: true);
    r.setSetting('parser_version', '1');
    r.reconcile();
    expect([name(1), name(2), tx(1).filedByPerson, tx(2).filedByPerson], ['Shopping', 'Transfers out', true, false]);
  });

  test('categories picked before Kise kept who chose them are recognised', () {
    r.importSms([
      for (var i = 1; i < 5; i++) sent(i, 'Almaz Tola', 500.0 + i, 30 - i),
      sent(5, 'Hana Desta', 9, 3, extra: ' Reason: yebet kiray.'),
    ]);
    r.db.execute('UPDATE transactions SET category_id = ? WHERE sms_id = 5', [cat['Transfers out']]);
    r.db.execute('UPDATE transactions SET category_id = ? WHERE sms_id = 2', [cat['Health']]);
    r.deleteSetting('filed_v1');
    r.reconcile();
    expect([for (var i = 1; i < 6; i++) tx(i).filedByPerson], [false, true, false, false, false]);
    expect(name(5), 'Rent & home', reason: 'reasons are read since the same build');
  });

  test('the reason in the message decides, in any of the languages', () {
    r.importSms([
      sent(1, 'Almaz Tola', 500, 30, extra: ' Reason: yebet kiray.'),
      sent(2, 'Almaz Tola', 700, 20, extra: ' Reason: taxi fare.'),
      sent(3, 'Almaz Tola', 90, 10, extra: ' ምክንያት፡ የትምህርት ክፍያ።'),
      sent(4, 'Almaz Tola', 91, 9, extra: ' Reason: hi.'),
      sent(5, 'Almaz Tola', 92, 8, extra: ' Remark- Buna.'),
    ]);
    expect(
      [for (var i = 1; i < 6; i++) name(i)],
      ['Rent & home', 'Transport', 'Education', 'Transfers out', 'Food & groceries'],
    );
    expect(reasonOf('Reason: POS Purchase at Selam Shop.'), isNull);
    expect(reasonOf('There is no reason to worry. Balance: 5'), isNull);
  });

  test('the reason on a receipt decides too, unless the person chose', () {
    r.importSms([sent(1, 'Almaz Tola', 500, 30), sent(2, 'Hana Desta', 700, 20)]);
    r.fileTx(tx(2), cat['Shopping']);
    expect(r.applyReceipt(tx(1), const Receipt(reason: 'House rent')), containsAll(['note', 'category']));
    r.applyReceipt(tx(2), const Receipt(reason: 'House rent'));
    expect([name(1), name(2)], ['Rent & home', 'Shopping']);
  });

  test('cash taken out at a shop is not filed with what is bought there', () {
    expect(
      payeeKey(Direction.debit, TxKind.withdrawal, 'Abel Shop') == payeeKey(Direction.debit, TxKind.other, 'Abel Shop'),
      isFalse,
    );
    expect(
      payeeKey(Direction.debit, TxKind.transfer, ' abel shop') == payeeKey(Direction.debit, TxKind.bill, 'Abel Shop'),
      isTrue,
    );
  });

  test('what is left to file: monthly first, one entry per payee, nothing twice', () {
    r.importSms([
      for (var m = 0; m < 4; m++) sent(10 + m, 'Girma Landlord', 8000, 95 - 30 * m),
      sent(1, 'Almaz Tola', 20000, 12),
      sent(2, 'Almaz Tola', 5000, 11),
      sent(3, 'Hana Desta', 100, 10),
      sent(4, 'Old Friend', 100, 80),
    ]);
    List<Unfiled> left() {
      final txs = r.transactions();
      return unfiled(
        txs,
        categories: r.categories(),
        recurring: detectRecurring(txs),
        now: now,
        answered: r.chosenCategories().keys.toSet(),
      );
    }

    expect(
      [for (final u in left()) (u.name, u.txs.length)],
      [('Girma Landlord', 2), ('Almaz Tola', 2), ('Hana Desta', 1)],
    );
    expect(left().first.monthly, 8000);
    expect(guessesFor(left().first, categories: r.categories(), usual: const []).first.name, 'Rent & home');
    r.fileTx(left().first.txs.first, cat['Rent & home']);
    // Left as it is: not asked again, for this payment or the next one.
    r.fileTx(left().first.txs.first, cat['Transfers out']);
    r.importSms([sent(5, 'Almaz Tola', 5, 0)]);
    expect([for (final u in left()) u.name], ['Hana Desta']);
    expect(r.usualCategories(), contains(cat['Rent & home']));
  });
}
