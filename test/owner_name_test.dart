import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/owner_name.dart';

Tx tx(String raw, {String? to, int id = 1}) => Tx(
      id: id,
      accountId: 1,
      providerId: 'cbe',
      direction: Direction.debit,
      kind: TxKind.transfer,
      amount: 10,
      counterparty: to,
      occurredAt: DateTime(2026, 12, 1),
      raw: raw,
    );

void main() {
  test('greetings give the name; Dear Customer does not', () {
    expect(greetingName('Dear Abebe your Account 1*****49 has been debited'), ['Abebe']);
    expect(greetingName('Dear ABEL TESFAYE, You have successfully'), ['Abel', 'Tesfaye']);
    expect(greetingName('Dear Customer, ETB 12,000 has been credited'), isNull);
    expect(greetingName('Dear Valued Customer'), isNull);
  });

  test('most common spelling wins and own transfers give the full name', () {
    final name = ownerName([
      tx('Dear Solomon your Account 1*49 has been debited', id: 1),
      tx('Dear Solomon You have transferred ETB 5 to X', id: 2),
      tx('Dear Solomen You have received ETB 5', id: 3),
      tx('Dear SOLOMON ASEFA, You have successfully transfered', to: 'SOLOMON ASEFA AKALU', id: 4),
      tx('Dear Solomon You have transferred', to: 'Solomon Asefa Akalu', id: 5),
      tx('Dear Customer, ETB 300 credited', to: 'Abel Tesfaye', id: 6),
    ]);
    expect(name, 'Solomon Asefa Akalu');
  });

  test('a friend with the same first name, paid once, is not the owner', () {
    final name = ownerName([
      tx('Dear Abebe your Account 1*49 has been debited', to: 'Abebe Girma', id: 1),
      tx('Dear Abebe your Account 1*49 has been credited', id: 2),
    ]);
    expect(name, 'Abebe');
  });

  test('no greeting means no name', () {
    expect(ownerName([tx('Dear Customer, ETB 5 debited', to: 'Abel Tesfaye')]), isNull);
  });

  group('whose account from greetings', () {
    const body = ' your Account 1*****4449 has been debited with ETB 500.00. Your Current Balance is ETB 9,000.00.';
    test('a company greeted is a business account', () {
      expect(guessWhose(['Dear ABC TRADING PLC,$body'], 'Abebe'), WhoseGuess.business);
      expect(guessWhose(['Dear Selam Pharmacy$body'], 'Abebe'), WhoseGuess.business);
      expect(guessWhose(['Dear Kebele 05 Iddir$body'], null), WhoseGuess.business);
    });
    test('two people greeted is a joint account', () {
      expect(guessWhose(['Dear ABEBE KEBEDE AND SARA ALI,$body', 'Dear ABEBE KEBEDE AND SARA ALI,$body'], 'Abebe'),
          WhoseGuess.joint);
      expect(guessWhose(['Dear Abebe or Sara$body'], 'Abebe'), WhoseGuess.joint);
      expect(guessWhose(['Dear ABEBE/SARA$body'], 'Abebe'), WhoseGuess.joint);
    });
    test('another person greeted again and again is asked about', () {
      expect(guessWhose(['Dear Meron$body', 'Dear Meron$body', 'Dear Meron$body'], 'Abebe'), WhoseGuess.someoneElse);
      expect(greetedName(['Dear Meron$body']), 'Meron');
    });
    test('the person themselves, a title or "Dear Customer" says nothing', () {
      expect(guessWhose(['Dear Abebe$body', 'Dear Abebe$body'], 'Abebe'), isNull);
      expect(guessWhose(['Dear Mr Abebe$body', 'Dear Miss Abebe$body'], 'Abebe'), isNull);
      expect(guessWhose(['Dear Abeb$body', 'Dear Abebe$body'], 'Abebe'), isNull); // one letter off
      expect(guessWhose(['Dear Customer$body', 'Dear Valued Customer$body'], 'Abebe'), isNull);
      expect(guessWhose(['Dear Meron$body'], 'Abebe'), isNull); // once is not enough
      // Another Abebe: a different father's name. An initial or a spelling slip is not.
      expect(guessWhose(List.filled(3, 'Dear ABEBE TESFAYE,$body'), 'Abebe', 'Kebede'), WhoseGuess.someoneElse);
      expect(guessWhose(List.filled(3, 'Dear Abebe K.$body'), 'Abebe', 'Kebede'), isNull);
      expect(guessWhose(List.filled(3, 'Dear ABEBE KEBEDDE,$body'), 'Abebe', 'Kebede'), isNull);
      expect(guessWhose(List.filled(3, 'Dear Abe$body'), 'Abebe'), isNull);
      expect(guessWhose(['Dear Meron$body', 'Dear Meron$body'], null), isNull); // the person unknown
      expect(guessWhose(['Dear Abebe You have received ETB 150.00 from Sara Ali.'], 'Abebe'), isNull);
    });
  });

  test("a name typed in Ge'ez letters matches the bank's Latin spelling", () {
    for (final (g, l) in const [
      ('ሰለሞን', 'Solomon'), ('አበበ', 'ABEBE'), ('ዮሐንስ', 'Yohannes'), ('ኃይሌ', 'Haile'), ('ተስፋዬ', 'Tesfaye'), //
      ('ፀጋዬ', 'Tsegaye'), ('መሐመድ', 'Mohammed'), ('ኤልያስ', 'Elias'), ('ሙሉጌታ', 'Mulugeta'), ('ትዕግስት', 'Tigist'),
    ]) {
      expect(nameSounds(g), nameSounds(l), reason: '$g / $l');
    }
    expect(nameSounds('ሰለሞን'), isNot(nameSounds('Yohannes')));
    expect(greetedLike('ሰለሞን', ['Dear Meron you paid', 'Dear Meron you paid', 'Dear SOLOMON you paid']), 'Solomon');
    expect(greetedLike('ሰለሞን', ['Dear Meron you paid']), isNull);
  });
}
