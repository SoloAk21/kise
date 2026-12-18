import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';
import 'widgets.dart';

/// An account drawn as the card it stands for: the bank's own colour, its logo, the account number,
/// the holder's name and the balance. Banks get a chip, wallets a phone mark, cash a note.
class BankCard extends StatelessWidget {
  const BankCard({
    super.key,
    required this.account,
    required this.lang,
    this.holder,
    this.fullNumber,
    this.hideNumber = false,
  });

  final Account account;
  final String lang;
  final String? holder;
  final String? fullNumber;

  /// Amounts hidden: the number is masked too.
  final bool hideNumber;

  /// Width / height of a real bank card (ISO/IEC 7810 ID-1).
  static const ratio = 85.6 / 53.98;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final p = providerById(account.providerId) ?? cashProvider;
    final (top, bottom) = cardColors(Color(p.color));
    final isCash = p.id == cashProvider.id;
    final kind = isCash ? l.cardCash : (p.isWallet ? l.cardWallet : l.cardBank);
    const white = Colors.white;
    final soft = white.withValues(alpha: 0.72);
    final number = cardNumber(account.numberHint, hideNumber ? null : fullNumber);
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
              const CustomPaint(painter: RingLines(white, center: Alignment(1.15, 1.3), step: 14, alpha: 0.07)),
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
                                child: CustomPaint(painter: _Chip()),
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

/// "1000 2345 6789 1755" for a typed number, "•••• •••• 1755" when only the last digits are known,
/// and empty when nothing is known.
String cardNumber(String hint, String? full) {
  final digits = (full ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length >= 6) {
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(digits[i]);
    }
    return b.toString();
  }
  final last = hint.replaceAll(RegExp(r'[^0-9]'), '');
  return last.isEmpty ? '' : '•••• •••• $last';
}

/// A payment chip drawn in white lines (no metal: the brand avoids gold and shine on chrome).
class _Chip extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height * 0.2));
    canvas.drawRRect(r, Paint()..color = Colors.white.withValues(alpha: 0.28));
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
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
  bool shouldRepaint(_Chip old) => false;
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
