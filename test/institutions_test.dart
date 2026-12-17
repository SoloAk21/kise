import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/sms/providers.dart';

void main() {
  test('ids are unique across accounts and payees', () {
    final ids = [...providers, ...payees].map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('only banks, microfinance and wallets hold money', () {
    expect(providers.every((p) => p.holdsMoney), isTrue);
    expect(payees.any((p) => p.holdsMoney), isFalse);
    expect(providerById('dbe')?.kind, ProviderKind.bank);
    expect(providerById('wasasa')?.kind, ProviderKind.microfinance);
    expect(providerById('kacha')?.isWallet, isTrue);
  });

  test('payee names pick the right institution', () {
    expect(payeeFor('NYALA INSURANCE S.C')?.id, 'nyala');
    expect(payeeFor('Awash Insurance Company')?.id, 'awashins');
    expect(payeeFor('Ethiopian Electric Utility')?.id, 'eeu');
    expect(payeeFor('Ministry of Revenues')?.category, 'Taxes & fees');
    expect(payeeFor('Awash Bank'), isNull);
    expect(payeeFor('Abebe Kebede'), isNull);
    expect(payeeFor(null), isNull);
  });

  test('common words are not read as a microfinance sender', () {
    expect(providerForSender('Sheger')?.id, isNot('sheger'));
    expect(providerForSender('Peace'), isNull);
  });
}
