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
}
