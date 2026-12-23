Provider logos

One 192x192 WebP per provider id (see lib/core/sms/providers.dart). Kise draws it in a white circle:
logos with their own square background fill the whole square; transparent logos sit in the middle
72 % so they don't touch the edge. A provider without a file gets a monogram in its brand colour.

The large faint logo on an account's card is a separate one-colour shape without the background,
assets/marks/<id>.webp. After adding or replacing a logo here, run `python tool/make_marks.py <id>`
and look at the result (a test fails while a logo has no mark).

Sources (downloaded 2026-12-15 from each provider's own website or its official Google Play listing):
official sites: abay, ahadu, awash, berhan, boa, bunna, coop, enat, global, hibret, nib, oromia, siinqee,
amhara, zamzam, zemen, ebirr. Google Play app icons published by the provider: cbe, telebirr, cbebirr,
dashen, mpesa, wegagen, hijra, tsehay, gadaa, apollo.

Added 2026-12-17, each from the institution's own website (its site icon or the logo on its home
page): dbe, kacha, yaya, vitabirr, neo, peace, wasasa (banks, microfinance, wallets); abayins,
africains, awashins, bunnains, elig, nyala, tsehayins (insurers); mor, customs, ics, eeu, aawsa,
poessa, ethiopian (public bodies); arifpay, santimpay, addispay, yagoutpay, ethswitch (payment
services). Sites that didn't answer or had no usable logo keep the monogram for now.

Added later on 2026-12-17 (build 37), each checked by eye against the institution's name:
- from the institution's own website: anbesa, gohbetoch, rammis, sidama, omo, siket, tsedey,
  shabelle (banks); visionfund, avfs, debo, dire, amal, binget, eshet, gasha, gogiba, grand, harar,
  lideta, liyu, meklit, midregeez, nisir, rays, sahal, tana, tirit, yegna, dynamic (microfinance);
  eic, lion, nile, oromiains, zemenins, globalins, united, lucy, nibins (insurers); aarb, pssa,
  esx (public bodies); chapa (payments). nbe is the National Bank's logo as shown on a licensed
  institution's site; ethiotelecom from its own site.
- Wikipedia's infobox logo: addis (Addis International Bank), ethiopost.
- App Store icon published by the provider: halalpay (Hijra Bank), starpay (StarPay Financial
  Service S.C).
Still a monogram, because no website or published logo could be found: small regional
microfinance institutions (adaday, afar, aggar, akufada, awraamba, bgmfi, bilale, buusaa, digaf,
elsabi, gambella, harbu, kebronhill, kefita, kendil, kershi, lefayeda, marchiwa, mefthe,
metemamen, onemfi, rama, semien, sheger, tesfa, torban, yemsirach, yeshewabirhan, dedebit),
berhanins, nice, tolopay and traffic.

The logos are trademarks of their owners and are used only to identify the institution a
transaction came from or went to. Remove or replace a file if an owner asks.
