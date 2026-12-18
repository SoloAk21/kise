import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import 'provider_logos.dart';
import 'theme.dart';
import 'widgets.dart';

/// Card colours for each bank and wallet: the main colour and the second colour of its own logo
/// (sampled from the logo files in assets/providers, since no bank publishes a colour spec).
/// Banks that are missing here use their provider colour and no accent.
const cardBrands = <String, (int, int?)>{
  'cbe': (0xFF5E2A84, 0xFFC79B6D), // purple, gold coin
  'cbebirr': (0xFFA3359C, 0xFFC79B6D),
  'telebirr': (0xFF026DB8, 0xFF85BD3F), // blue, Ethio telecom green
  'boa': (0xFFF0AB2E, 0xFF1A1A1A), // yellow, black
  'apollo': (0xFF580C1F, 0xFFF0AB2E), // maroon, BoA yellow
  'awash': (0xFF212060, 0xFFF7923A), // navy, orange
  'dashen': (0xFF182169, 0xFFE9AA01),
  'mpesa': (0xFF2BB34A, 0xFFE7373E), // Safaricom green, red
  'zemen': (0xFFE3080F, null),
  'wegagen': (0xFFF36B22, null),
  'coop': (0xFF02A4DC, 0xFF1E3A6E),
  'hibret': (0xFF49186B, 0xFF02B0AE), // purple, teal
  'abay': (0xFF004462, 0xFF4BABAF),
  'enat': (0xFFAD1457, 0xFFE47069),
  'nib': (0xFFFCC70A, 0xFF9F6539), // yellow, bee brown
  'berhan': (0xFFE9AA01, null),
  'bunna': (0xFF541818, 0xFFC18E13), // coffee
  'amhara': (0xFF0159A2, 0xFFFBD10C),
  'oromia': (0xFF5962AB, 0xFF95C83F), // indigo, green
  'siinqee': (0xFFF8921E, null),
  'ahadu': (0xFFAA0533, null),
  'hijra': (0xFF0353B5, 0xFF026FF8),
  'tsehay': (0xFFFCC70B, null),
  'global': (0xFFEAAB21, null),
  'gadaa': (0xFFD01F27, null),
  'zamzam': (0xFF057F7E, null),
  'ebirr': (0xFF01853E, null),
  'anbesa': (0xFF9A5143, 0xFFFC9B3B),
  'addis': (0xFF0191D1, 0xFFFDFD09),
  'siket': (0xFFAACD39, null),
  'gohbetoch': (0xFF312E91, 0xFFE1A922),
  'rammis': (0xFF013E7F, null),
  'sidama': (0xFF269529, 0xFF01BDFD),
  'omo': (0xFF00ABEC, 0xFFD0AA65),
  'shabelle': (0xFF2D6D97, null),
  'tsedey': (0xFF65C429, 0xFF29A9AF),
  'halalpay': (0xFF085496, 0xFFC4A038),
  'visionfund': (0xFF104387, 0xFFED6023),
  'dbe': (0xFF059833, 0xFFCB9935),
  'kacha': (0xFFFECC00, 0xFFDB5E00),
  'yaya': (0xFF53529F, null),
  'vitabirr': (0xFF0170AD, 0xFF02A1DB),
  'avfs': (0xFF315DA9, 0xFFFAAF14),
  'binget': (0xFFF6D607, 0xFF239EDD),
  'dire': (0xFFDCA21D, null),
  'debo': (0xFF801137, null),
  'nyala': (0xFFB40C33, null),
  'lucy': (0xFF084D9E, null),
  'tana': (0xFF1E5387, null),
  'wasasa': (0xFF02923D, 0xFF0165AB),
  'yegna': (0xFF115B05, null),
  'sahal': (0xFFE6B881, null),
  'eshet': (0xFF09ACCF, 0xFFB6CF99),
  'gasha': (0xFF02ABEA, null),
  'harar': (0xFF2197DC, 0xFFFC9486),
  'meklit': (0xFFE79D85, null),
  'peace': (0xFFE2B80A, null),
  'rays': (0xFF513782, null),
  'chapa': (0xFF01CD22, null),
  'arifpay': (0xFF7ACF72, null),
  'santimpay': (0xFFCCAC36, null),
  'starpay': (0xFF14545A, null),
  'yagoutpay': (0xFF050451, 0xFF840604),
};

/// Logo files with their own opaque square background (see assets/providers/README.md).
const _squareLogos = {
  'aarb',
  'abayins',
  'addis',
  'africains',
  'amal',
  'amhara',
  'anbesa',
  'apollo',
  'arifpay',
  'avfs',
  'binget',
  'bunnains',
  'cbebirr',
  'chapa',
  'dashen',
  'debo',
  'dire',
  'dynamic',
  'eic',
  'elig',
  'eshet',
  'esx',
  'ethiopian',
  'ethiopost',
  'ethiotelecom',
  'gasha',
  'globalins',
  'gogiba',
  'gohbetoch',
  'grand',
  'halalpay',
  'harar',
  'lideta',
  'lion',
  'liyu',
  'lucy',
  'meklit',
  'midregeez',
  'mpesa',
  'nbe',
  'neo',
  'nibins',
  'nile',
  'nisir',
  'omo',
  'oromiains',
  'poessa',
  'pssa',
  'rammis',
  'rays',
  'sahal',
  'santimpay',
  'shabelle',
  'sidama',
  'siket',
  'starpay',
  'tana',
  'tirit',
  'tsedey',
  'tsehayins',
  'united',
  'visionfund',
  'wasasa',
  'wegagen',
  'yagoutpay',
  'yaya',
  'yegna',
  'zamzam',
  'zemenins',
};

/// The colours a card is drawn in: the gradient, the ink for text, and the accent band.
class CardPalette {
  const CardPalette(this.top, this.bottom, this.ink, this.soft, this.accent);
  final Color top, bottom, ink, soft;
  final Color? accent;

  /// Light brands (BoA and Nib yellow, Kacha) keep their colour and get dark ink; dark ones get white.
  factory CardPalette.of(String providerId, int fallback) {
    final (main, accent) = cardBrands[providerId] ?? (fallback, null);
    final brand = Color(main);
    if (_contrast(const Color(0xFF151515), brand) >= 7) {
      final hsl = HSLColor.fromColor(brand);
      final bottom = hsl.withLightness((hsl.lightness - 0.07).clamp(0.0, 1.0)).toColor();
      const ink = Color(0xFF151515);
      return CardPalette(brand, bottom, ink, ink.withValues(alpha: 0.66), accent == null ? null : Color(accent));
    }
    final (top, bottom) = cardColors(brand);
    var a = accent == null ? null : Color(accent);
    // An accent as dark as the card itself would not show; leave it out.
    if (a != null && _contrast(a, bottom) < 1.4) a = null;
    return CardPalette(top, bottom, Colors.white, Colors.white.withValues(alpha: 0.72), a);
  }
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// An account drawn as the card it stands for: the bank's own colour, its logo, the account number,
/// the holder's name and the balance. Banks get a chip, wallets a phone mark, cash a note.
class BankCard extends StatelessWidget {
  const BankCard({
    super.key,
    required this.account,
    required this.lang,
    this.holder,
    this.fullNumber,
    this.seenNumber = '',
    this.hideNumber = false,
  });

  final Account account;
  final String lang;
  final String? holder;
  final String? fullNumber;

  /// The fullest masked form the bank's messages showed ("100012**4669").
  final String seenNumber;

  /// Amounts hidden: the number is masked too.
  final bool hideNumber;

  /// Width / height of a real bank card (ISO/IEC 7810 ID-1).
  static const ratio = 85.6 / 53.98;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final p = providerById(account.providerId) ?? cashProvider;
    final pal = CardPalette.of(p.id, p.color);
    final top = pal.top, bottom = pal.bottom;
    final logo = providerLogos[p.id];
    final isCash = p.id == cashProvider.id;
    final kind = isCash ? l.cardCash : (p.isWallet ? l.cardWallet : l.cardBank);
    final white = pal.ink;
    final soft = pal.soft;
    final number = cardNumber(account.numberHint, hideNumber ? null : fullNumber, hideNumber ? '' : seenNumber);
    final label = TextStyle(color: soft, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w500);

    return AspectRatio(
      aspectRatio: ratio,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [top, bottom]),
          // The one place with depth: a card lying on the page.
          boxShadow: [BoxShadow(color: bottom.withValues(alpha: 0.35), blurRadius: 22, offset: const Offset(0, 12))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The bank's second colour as a sweep across the corner, as printed cards carry it.
              if (pal.accent != null) CustomPaint(painter: _Sweep(pal.accent!)),
              CustomPaint(painter: RingLines(white, center: const Alignment(1.15, 1.3), step: 14, alpha: 0.07)),
              // Logos drawn on their own square background can't be stamped; their initials are.
              if (logo == null || _squareLogos.contains(p.id))
                Positioned(
                  right: -6,
                  bottom: -18,
                  child: ExcludeSemantics(
                    child: Text(
                      isCash ? 'ብር' : providerInitials(p.id),
                      style: TextStyle(
                        color: white.withValues(alpha: 0.07),
                        fontSize: 120,
                        fontWeight: FontWeight.w800,
                        height: 1,
                        letterSpacing: -4,
                      ),
                    ),
                  ),
                ),
              // The bank's own mark, large and faint, the way it is embossed on a real card.
              if (logo != null && !_squareLogos.contains(p.id))
                Positioned(
                  right: -28,
                  top: 18,
                  bottom: 18,
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: 0.10,
                      child: ClipOval(
                        child: ColorFiltered(
                          colorFilter: ColorFilter.mode(white, BlendMode.srcIn),
                          child: Image.asset(logo, fit: BoxFit.contain, cacheWidth: 360),
                        ),
                      ),
                    ),
                  ),
                ),
              // Light falling across the plastic.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -1),
                    end: const Alignment(1, 1),
                    stops: const [0, 0.42, 0.5, 1],
                    colors: [
                      white.withValues(alpha: 0.10),
                      white.withValues(alpha: 0.02),
                      white.withValues(alpha: 0.0),
                      Colors.black.withValues(alpha: 0.10),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final big = box.maxWidth > 300;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            ProviderBadge(p.id, size: big ? 36 : 30),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    providerFullName(p.id, lang),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: white,
                                      fontSize: big ? 15 : 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    kind,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: soft, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isCash
                                  ? Icons.payments_outlined
                                  : (p.isWallet ? Icons.phone_iphone : Icons.contactless_outlined),
                              color: soft,
                              size: big ? 24 : 20,
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            if (!isCash && !p.isWallet) ...[
                              SizedBox(
                                width: big ? 40 : 34,
                                height: big ? 30 : 26,
                                child: CustomPaint(painter: _Chip(white)),
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  isCash ? '' : (number.isEmpty ? l.cardAddNumber : number),
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: number.isEmpty ? soft : white,
                                    fontSize: number.isEmpty ? (big ? 14 : 12) : (big ? 19 : 16),
                                    letterSpacing: number.isEmpty ? 0.5 : 2,
                                    fontWeight: FontWeight.w500,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l.cardHolder.toUpperCase(),
                                    style: label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    (holder ?? '—').toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: white,
                                      fontSize: big ? 14 : 12,
                                      letterSpacing: 1,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.55),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(l.cardBalance.toUpperCase(), style: label, maxLines: 1),
                                  const SizedBox(height: 2),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      account.balance == null ? '—' : money(account.balance!, lang),
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: white,
                                        fontSize: big ? 20 : 17,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The card's two gradient stops from the bank's colour, dark enough that white text always reads
/// (a yellow or light-blue brand colour is taken down further).
(Color, Color) cardColors(Color brand) {
  final hsl = HSLColor.fromColor(brand);
  var light = math.min(hsl.lightness, 0.46);
  // Down in small steps until white on it passes WCAG AA (4.5:1) with room to spare.
  while (light > 0.12 && 1.05 / (hsl.withLightness(light).toColor().computeLuminance() + 0.05) < 4.8) {
    light -= 0.02;
  }
  final top = hsl.withLightness(light).toColor();
  final bottom = hsl.withLightness(math.max(0.08, light - 0.14)).toColor();
  return (top, bottom);
}

/// "1000 2345 6789 1755" for a typed number (or one a bank printed in full), "1000 12•• 4669" for
/// the fullest mask the messages showed, "•••• •••• 1755" when only the last digits are known, and
/// empty when nothing is known.
String cardNumber(String hint, String? full, [String seen = '']) {
  final digits = (full ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length >= 6) {
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(digits[i]);
    }
    return b.toString();
  }
  // What the bank's messages showed: "1000 •••• 4669", "1 •••• 5678", "1000 •• 23 4669".
  if (seen.length >= 6 && RegExp(r'\d').hasMatch(seen.substring(0, seen.length - 4))) {
    final runs = RegExp(r'\d+|\*+').allMatches(seen).map((m) => m.group(0)!).toList();
    final parts = <String>[];
    for (var i = 0; i < runs.length; i++) {
      final r = runs[i];
      if (r.startsWith('*')) {
        parts.add('•' * math.min(r.length, 4));
      } else if (i == runs.length - 1) {
        // The ending in fours from the right, so the last four digits stay together.
        final g = <String>[];
        for (var end = r.length; end > 0; end -= 4) {
          g.insert(0, r.substring(math.max(0, end - 4), end));
        }
        parts.addAll(g);
      } else {
        for (var k = 0; k < r.length; k += 4) {
          parts.add(r.substring(k, math.min(r.length, k + 4)));
        }
      }
    }
    return parts.join(' ');
  }
  final last = hint.replaceAll(RegExp(r'[^0-9]'), '');
  return last.isEmpty ? '' : '•••• •••• $last';
}

/// A payment chip drawn in white lines (no metal: the brand avoids gold and shine on chrome).
class _Chip extends CustomPainter {
  _Chip(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height * 0.2));
    canvas.drawRRect(r, Paint()..color = ink.withValues(alpha: 0.28));
    final line = Paint()
      ..color = ink.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(r, line);
    final w = size.width, h = size.height;
    canvas.drawLine(Offset(0, h * 0.35), Offset(w * 0.32, h * 0.35), line);
    canvas.drawLine(Offset(0, h * 0.65), Offset(w * 0.32, h * 0.65), line);
    canvas.drawLine(Offset(w * 0.68, h * 0.35), Offset(w, h * 0.35), line);
    canvas.drawLine(Offset(w * 0.68, h * 0.65), Offset(w, h * 0.65), line);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.32, h * 0.2, w * 0.36, h * 0.6), Radius.circular(h * 0.1)),
      line,
    );
  }

  @override
  bool shouldRepaint(_Chip old) => old.ink != ink;
}

/// The bank's second colour as a broad sweep over the top-right corner and a thin line beside it.
class _Sweep extends CustomPainter {
  _Sweep(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final band = Path()
      ..moveTo(w * 0.52, 0)
      ..cubicTo(w * 0.70, h * 0.30, w * 0.86, h * 0.44, w, h * 0.50)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(band, Paint()..color = color.withValues(alpha: 0.85));
    final edge = Path()
      ..moveTo(w * 0.44, 0)
      ..cubicTo(w * 0.64, h * 0.36, w * 0.84, h * 0.54, w, h * 0.60);
    canvas.drawPath(
      edge,
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_Sweep old) => old.color != color;
}

/// Cards side by side that turn in depth as they slide, like flipping through a wallet.
class CardCarousel extends StatefulWidget {
  const CardCarousel({
    super.key,
    required this.count,
    required this.builder,
    required this.onChanged,
    this.initial = 0,
  });
  final int count;
  final Widget Function(BuildContext, int) builder;
  final ValueChanged<int> onChanged;
  final int initial;

  @override
  State<CardCarousel> createState() => _CardCarouselState();
}

class _CardCarouselState extends State<CardCarousel> {
  late final _c = PageController(viewportFraction: 0.86, initialPage: widget.initial);
  late int _page = widget.initial;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = width * 0.86 / BankCard.ratio + 36;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            controller: _c,
            itemCount: widget.count,
            onPageChanged: (i) {
              setState(() => _page = i);
              widget.onChanged(i);
            },
            itemBuilder: (context, i) => AnimatedBuilder(
              animation: _c,
              builder: (context, child) {
                final page = _c.hasClients && _c.position.haveDimensions
                    ? (_c.page ?? _page.toDouble())
                    : _page.toDouble();
                final d = (page - i).clamp(-1.0, 1.0);
                final m = Matrix4.identity()..setEntry(3, 2, 0.0012);
                if (!reduce) {
                  m
                    ..rotateY(d * 0.38)
                    ..scaleByDouble(1 - d.abs() * 0.08, 1 - d.abs() * 0.08, 1, 1);
                }
                return Transform(transform: m, alignment: Alignment.center, child: child);
              },
              child: Padding(padding: const EdgeInsets.fromLTRB(6, 6, 6, 30), child: widget.builder(context, i)),
            ),
          ),
        ),
        if (widget.count > 12)
          Text('${_page + 1} / ${widget.count}', style: Theme.of(context).textTheme.labelMedium)
        else if (widget.count > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.count; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _page ? Theme.of(context).colorScheme.primary : mutedOf(context).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
