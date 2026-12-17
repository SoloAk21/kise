import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/sms/telecom.dart';

void main() {
  final t = DateTime(2026, 11, 22, 10);
  const bought = 'Dear Customer  As per your request the new service offer Daily Internet Package 240MB from telebirr '
      'to be expired after 24 Hours is added to your service number 9########. The offer is effective as of '
      'Nov 22, 2026 10:00:08 AM and will be expired on Nov 23, 2026 10:00:08 AM.  Download and use telebirr SuperApp';
  const used = 'Dear customer, You have used 75% of your Internet plan from Daily Internet Package 240MB from telebirr '
      'to be expired after 24 Hours package. It will expire on 2026-11-23 at 10:00:08. Thank you, ethio telecom.';
  const done = 'Dear customer, You have finished internet plan of your Daily Internet Package 240MB from telebirr to be '
      'expired after 24 Hours package. Thank you, ethio telecom.';
  const voice = 'Dear Customer, your remaining amount  from Weekly voice 174 Min  from telebirr with 88Min night package '
      'bonus to be expired after 7 days is 107 minute and 46 second with expiry date on 2026-11-28 at 14:39:07;  Enjoy';

  test('purchase, usage and expiry', () {
    final p = parsePackage(bought, t)!;
    expect(p.name, 'Daily Internet Package 240MB');
    expect(p.kind, PackageKind.data);
    expect(p.expires, DateTime(2026, 11, 23, 10, 0, 8));
    final now = t.add(const Duration(hours: 2));
    final list = activePackages([(bought, t), (used, t.add(const Duration(hours: 1)))], now);
    expect(list.single.usedPct, 75);
    expect(activePackages([(bought, t), (used, t), (done, t.add(const Duration(hours: 1)))], now), isEmpty);
    expect(activePackages([(bought, t)], DateTime(2026, 11, 24)), isEmpty);
  });

  test('remaining minutes, and ads or OTPs are not packages', () {
    final p = parsePackage(voice, t)!;
    expect(p.kind, PackageKind.voice);
    expect(p.left, '107 min');
    expect(p.expires, DateTime(2026, 11, 28, 14, 39, 7));
    expect(parsePackage('Dear customer, Your OTP is 1234. Please do not share it. ethio telecom', t), isNull);
    expect(parsePackage('Don’t miss out! Enjoy daily 30 minutes for just 10 Birr. Dial *999# Today!', t), isNull);
  });
}
