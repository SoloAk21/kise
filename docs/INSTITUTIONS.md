# Ethiopian financial institutions for Kise

The plan and the source lists for adding every financial institution, with its official logo,
not only banks. The lists were read from the National Bank of Ethiopia directory on 2026-12-17:
nbe.gov.et/financial-institutions/{banks,insurers,microfinance-institute}/ and
nbe.gov.et/payment-instrument-issuers-system-operators/.

## How each type is used in Kise
| Type | Holds money? | In Kise |
|---|---|---|
| Banks, microfinance, mobile-money wallets | Yes | Provider: SMS read, accounts, balances (as today) |
| Payment gateways (Chapa, ArifPay, SantimPay...) | No | Known sender, never an account (would double-count the bank's own SMS); logo when it is the payee |
| Insurance companies | No | Known payee: logo, category Insurance, official sender (no scam warning) |
| Government (tax, utilities, fees) | No | Known payee: logo, category Taxes and fees / Bills, official sender |

Plan: add `ProviderKind { bank, microfinance, wallet, gateway, insurance, government }`; only the first
three hold money. Banks and wallets screen groups by kind. A payee that matches a known organisation
(longest name wins: "Awash Insurance" over "Awash") shows that organisation's logo on its transactions.
Logos: 192x192 WebP from each institution's own website or its official app listing (see
assets/providers/README.md); no official logo found online means a monogram.

## Banks (32 licensed; Kise has 31)
Missing in Kise: **Development Bank of Ethiopia** (dbe.com.et, SWIFT DEETETAA).
All others are in `lib/core/sms/providers.dart`: CBE, Awash, Dashen, BoA, Wegagen, Hibret, Nib, Coopbank,
Anbesa (Lion), Oromia, Zemen, Bunna, Berhan, Abay, Addis, Enat, Global, ZamZam, Shabelle, Goh Betoch,
Hijra, Ahadu, Siinqee, Tsedey, Tsehay, Amhara, Gadaa, Omo, Sidama, Rammis, Siket.

## Insurance (18 licensed)
Ethiopian Insurance Corporation; National Insurance Company of Ethiopia (NICE); Awash; Africa; Nyala;
Nile; Global; United; Nib; Lion; Ethio-Life & General; Oromia; Abay; Berhan; Tsehay; Lucy; Bunna; Zemen.

## Microfinance (55 in the NBE directory)
Adaday, Afar, Africa Village Financial Services, Aggar, Akufada, Amal, Awra Amba, Benishangul-Gumuz,
Bilale, Binget, Buusaa Gonofaa, Debo, Dedebit (DECSI), Digaf, Dire, Dynamic, Eshet, Elsabi, Gogiba,
Gambella, Gasha, Grand, Harar, Harbu, KAAFI (runs e-Birr, already mapped to Ebirr), KebronHill, Kendil,
Kershi, Lefayeda, Lideta, Liyu, Marchiwa, Mefthe, Meklit, Metemamen, Midre-Geez, Neo, Nisir, ONE, Peace,
Rama, Rays, Sahal, Semien, Sheger, Tana, Tesfa, Tirit, Torban, VisionFund (already in Kise), Wasasa,
Yegna, Yemsirach, Kefita, Yeshewabirhan.

## Mobile money (payment instrument issuers)
telebirr and M-PESA (in Kise); **Kacha**, **YaYa Wallet**, **Vitabirr** (pilot), **ToloPay** (pilot).
Bank wallets already in Kise: CBE Birr, Ebirr, Apollo, HalalPay. To check: Amole (Dashen), HelloCash, Awash Birr, M-Birr.

## Payment gateways and switches (operators)
EthSwitch, Premier Switch Solutions, ArifPay, Chapa, SantimPay, AddisPay, YagoutPay, FenanPay, PawaPay,
Cashflow, LakiPay, StarPay, BirrLink, KisPay, Timeless Pay, AfroPay, Beqelal, EPay, FinPay, AdmasPay.

## Government and public bodies that take payments
Ministry of Revenue, Ethiopian Customs Commission, Ethiopian Electric Utility, Addis Ababa Water and
Sewerage Authority, Immigration and Citizenship Service (passports), traffic fines, public and private
pension agencies (PSSSA, POESSA), Ethiopian Postal Service, Ethiopian Securities Exchange, Ethiopian
Capital Market Authority. Sender IDs still to be collected from real messages.
