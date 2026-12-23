import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../platform/native.dart';
import 'provider_logos.dart';
import 'resume.dart';
import 'theme.dart';

/// Icons a category can use. Const references keep release icon tree-shaking working.
const categoryIcons = <String, IconData>{
  'restaurant': Icons.restaurant_outlined,
  'directions_bus': Icons.directions_bus_outlined,
  'phone_android': Icons.phone_android_outlined,
  'receipt_long': Icons.receipt_long_outlined,
  'home': Icons.home_outlined,
  'local_hospital': Icons.local_hospital_outlined,
  'school': Icons.school_outlined,
  'shopping_bag': Icons.shopping_bag_outlined,
  'favorite': Icons.favorite_border,
  'call_made': Icons.north_east,
  'atm': Icons.local_atm_outlined,
  'account_balance': Icons.account_balance_outlined,
  'work': Icons.work_outline,
  'call_received': Icons.south_west,
  'savings': Icons.savings_outlined,
  'coffee': Icons.coffee_outlined,
  'church': Icons.church_outlined,
  'sports': Icons.sports_soccer_outlined,
  'pets': Icons.pets_outlined,
  'local_gas_station': Icons.local_gas_station_outlined,
  'checkroom': Icons.checkroom_outlined,
  'celebration': Icons.celebration_outlined,
  'label': Icons.label_outline,
  'shield': Icons.shield_outlined,
  'gavel': Icons.gavel_outlined,
  'more_horiz': Icons.more_horiz,
  'credit_score': Icons.credit_score_outlined,
  'request_quote': Icons.request_quote_outlined,
};

/// Pushes [page] with the platform's standard transition.
/// Open pages are remembered so unlocking can bring the person back to the same page.
Future<T?> openPage<T>(BuildContext context, Widget page) async {
  Resume.pages.add(page);
  try {
    return await Navigator.push<T>(context, MaterialPageRoute(builder: (_) => page));
  } finally {
    Resume.pages.remove(page);
  }
}

/// One or two capital letters for a person or payee, e.g. "Almaz Tesfaye" → "AT".
String initialsOf(String name) {
  final w = name.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
  if (w.isEmpty) return '?';
  if (w.length == 1) return w.first.characters.first.toUpperCase();
  return (w[0].characters.first + w[1].characters.first).toUpperCase();
}

IconData categoryIcon(String name) => categoryIcons[name] ?? Icons.label_outline;

/// Round neutral avatar holding either an icon or short text.
class Avatar extends StatelessWidget {
  const Avatar({super.key, this.icon, this.text, this.size = 40});
  final IconData? icon;
  final String? text;
  final double size;
  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      // Inside a filled Group the avatar takes the page colour so it stays visible.
      decoration: BoxDecoration(
        color: _InGroup.of(context) ? Theme.of(context).colorScheme.surface : fillOf(context),
        shape: BoxShape.circle,
      ),
      child: icon != null
          ? Icon(icon, size: size * 0.48, color: fg)
          : Text(
              text ?? '',
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w600,
                fontSize: size * ((text?.length ?? 0) > 2 ? 0.27 : 0.34),
              ),
            ),
    );
  }
}

const _initials = {'cbe': 'CBE', 'telebirr': 'TB', 'mpesa': 'MP', 'boa': 'BoA', 'cbebirr': 'CB', 'coop': 'CO'};
const _filler = {'of', 'the', 'bank', 'and', 's.c.', 'sc'};

String providerInitials(String providerId) {
  final p = providerById(providerId) ?? cashProvider;
  final known = _initials[p.id];
  if (known != null) return known;
  final words = p.name
      .split(RegExp(r'[\s-]'))
      .where((w) => w.isNotEmpty && !_filler.contains(w.toLowerCase()))
      .toList();
  if (words.isEmpty) return p.name.substring(0, math.min(2, p.name.length));
  if (words.length == 1) return words.first.substring(0, math.min(2, words.first.length));
  return words.take(2).map((w) => w[0]).join().toUpperCase();
}

/// An account's name for display. Names Kise made itself ("Bank of Abyssinia ••93") follow the app
/// language; a name the person typed is shown as typed.
String accountLabel(Account a, String lang) {
  final p = providerById(a.providerId);
  if (p == null) return a.label;
  final suffix = a.numberHint.isEmpty ? '' : ' ••${a.numberHint}';
  // Names saved by older versions ("telebirr ••12", "Commercial Bank of Ethiopia ••34") count as automatic too.
  final auto = {p.short, p.name, p.name.toLowerCase(), if (p.id == 'cbe') 'CBE'};
  return auto.any((n) => a.label == '$n$suffix') ? '${providerName(p.id, lang)}$suffix' : a.label;
}

/// A provider's brand colour, used for its badge and its share of the net worth bar.
Color providerColor(String providerId) => Color((providerById(providerId) ?? cashProvider).color);

/// Black or white, whichever reads better on [bg].
Color onColor(Color bg) => bg.computeLuminance() > 0.45 ? const Color(0xFF16181B) : Colors.white;

/// The bank or wallet's logo when one is bundled (`assets/providers/<id>.webp`), otherwise a monogram
/// in the brand colour.
class ProviderBadge extends StatelessWidget {
  const ProviderBadge(this.providerId, {super.key, this.size = 40});
  final String providerId;
  final double size;
  @override
  Widget build(BuildContext context) {
    final p = providerById(providerId) ?? cashProvider;
    final logo = providerLogos[p.id];
    // Logo files are square and already padded for a circle (see assets/providers/README.md).
    if (logo != null && size >= 16) {
      return Semantics(
        label: p.name,
        excludeSemantics: true,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant, width: 0.5),
          ),
          child: ClipOval(
            child: Image.asset(
              logo,
              fit: BoxFit.cover,
              cacheWidth: (size * 3).round(),
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      );
    }
    final bg = Color(p.color);
    final fg = onColor(bg);
    final text = providerInitials(p.id);
    return Semantics(
      label: p.name,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: size < 24
            ? null // A dot of brand colour; letters would be unreadable.
            : p.id == 'cash'
            ? Icon(Icons.payments_outlined, size: size * 0.5, color: fg)
            : Text(
                text,
                maxLines: 1,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  fontSize: size * (text.length > 2 ? 0.28 : 0.36),
                ),
              ),
      ),
    );
  }
}

class TxTile extends StatelessWidget {
  const TxTile({
    super.key,
    required this.tx,
    required this.category,
    required this.lang,
    this.onTap,
    this.showDate = false,
  });
  final Tx tx;
  final Category? category;
  final String lang;
  final VoidCallback? onTap;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final credit = tx.direction == Direction.credit;
    final title = tx.counterparty?.isNotEmpty == true ? tx.counterparty! : providerName(tx.providerId, lang);
    final payee = credit ? null : payeeFor(tx.counterparty);
    final subtitle = [
      category?.label(lang) ?? (tx.kind == TxKind.loan ? L.of(context).loanPayment : L.of(context).noCategory),
      showDate ? shortDate(tx.occurredAt, lang) : timeOnly(tx.occurredAt, lang),
    ].where((s) => s.isNotEmpty).join(' · ');
    return ListTile(
      onTap: onTap,
      minVerticalPadding: 10,
      // One clean circle per row: the bank's logo (who moved the money). The category is in the
      // subtitle and the direction in the amount's colour and sign. Cash has no logo, so it shows
      // its category icon instead.
      // A payment to an insurer, a public body or a payment service shows who was paid instead.
      leading: payee != null
          ? ProviderBadge(payee.id, size: 44)
          : tx.providerId == cashProvider.id && category != null
          ? Avatar(icon: categoryIcon(category!.icon), size: 44)
          : ProviderBadge(tx.providerId, size: 44),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
          decoration: tx.excluded ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: FitAmount(
        Text(
          money(credit ? tx.amount : -(tx.amount + tx.fee + tx.vat), lang, signed: credit),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: credit ? positiveOf(context) : negativeOf(context),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action});
  final String text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(22, 28, action == null ? 22 : 10, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ),
        ?action,
      ],
    ),
  );
}

/// A soft white card for a group of rows (settings-style).
class Group extends StatelessWidget {
  const Group({super.key, required this.children, this.margin = const EdgeInsets.symmetric(horizontal: 16)});
  final List<Widget> children;
  final EdgeInsets margin;
  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider(indent: 16, endIndent: 16));
      rows.add(children[i]);
    }
    return Padding(
      padding: margin,
      child: Material(
        color: fillOf(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
        clipBehavior: Clip.antiAlias,
        child: _InGroup(
          child: Column(mainAxisSize: MainAxisSize.min, children: rows),
        ),
      ),
    );
  }
}

class _InGroup extends InheritedWidget {
  const _InGroup({required super.child});
  static bool of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<_InGroup>() != null;
  @override
  bool updateShouldNotify(_InGroup old) => false;
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.body, this.icon = Icons.inbox_outlined});
  final String title;
  final String body;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // A small drawing instead of a bare icon: the icon on a coin, with the same fine rings
          // as the balance card spreading out behind it.
          SizedBox(
            width: 160,
            height: 120,
            child: CustomPaint(
              painter: RingLines(green, center: const Alignment(0, 0), step: 11, alpha: 0.16),
              child: Center(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: fillOf(context),
                    shape: BoxShape.circle,
                    border: Border.all(color: green.withValues(alpha: 0.35), width: 1.5),
                  ),
                  child: Icon(icon, size: 30, color: green),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          if (body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: mutedOf(context), height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

/// Fine concentric rings, the Kise pattern (balance card, empty pages, status cards). They fade
/// out towards the edge so they read as texture, never as a frame.
class RingLines extends CustomPainter {
  const RingLines(this.color, {this.center = Alignment.bottomRight, this.step = 13, this.alpha = 0.08});
  final Color color;
  final Alignment center;
  final double step;
  final double alpha;
  @override
  void paint(Canvas canvas, Size size) {
    final c = center.alongSize(size);
    final far = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((p) => (p - c).distance).reduce(math.max);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var r = step * 2; r < far; r += step) {
      paint.color = color.withValues(alpha: alpha * (1 - r / far).clamp(0.0, 1.0));
      canvas.drawCircle(c, r, paint);
    }
  }

  @override
  bool shouldRepaint(RingLines old) => old.color != color || old.center != center;
}

/// Thin progress bar; turns red when over 100 %.
class Meter extends StatelessWidget {
  const Meter(this.ratio, {super.key, this.color});
  final double ratio;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: LinearProgressIndicator(
        value: ratio.clamp(0, 1).toDouble(),
        minHeight: 4,
        backgroundColor: theme.colorScheme.outlineVariant,
        color: ratio > 1 ? negativeOf(context) : color ?? theme.colorScheme.onSurface,
      ),
    );
  }
}

/// Paired in/out monthly bars drawn by hand (no chart dependency).
class InOutBars extends StatelessWidget {
  const InOutBars({super.key, required this.labels, required this.income, required this.expense});
  final List<String> labels;
  final List<double> income;
  final List<double> expense;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: L.of(context).inOutChart,
      child: SizedBox(
        height: 168,
        child: CustomPaint(
          painter: _BarsPainter(
            labels,
            income,
            expense,
            theme.textTheme.labelSmall!.copyWith(color: mutedOf(context)),
            theme.colorScheme.outlineVariant,
            positiveOf(context),
            negativeOf(context),
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.labels, this.income, this.expense, this.style, this.grid, this.inColor, this.outColor);
  final List<String> labels;
  final List<double> income, expense;
  final TextStyle style;
  final Color grid, inColor, outColor;

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = [...income, ...expense, 1.0].reduce(math.max);
    const labelH = 20.0;
    final chartH = size.height - labelH;
    final n = labels.length;
    final slot = size.width / n;
    final barW = math.min(10.0, slot * 0.22);
    canvas.drawLine(Offset(0, chartH), Offset(size.width, chartH), Paint()..color = grid);
    for (var i = 0; i < n; i++) {
      final cx = slot * i + slot / 2;
      void bar(double v, double dx, Color c) {
        if (v <= 0) return;
        final h = math.max(2.0, v / maxV * (chartH - 8));
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(cx + dx, chartH - h, barW, h),
            topLeft: const Radius.circular(2),
            topRight: const Radius.circular(2),
          ),
          Paint()..color = c,
        );
      }

      bar(income[i], -barW - 2, inColor);
      bar(expense[i], 2, outColor);
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: style),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: slot);
      tp.paint(canvas, Offset(cx - tp.width / 2, chartH + 6));
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) =>
      old.income != income || old.expense != expense || old.outColor != outColor;
}

class Legend extends StatelessWidget {
  const Legend(this.items, {super.key});
  final List<(Color, String)> items;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 20,
    children: [
      for (final (c, t) in items)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(t, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
    ],
  );
}

/// The logo's pocket on its 108-unit grid. [dip] lets the mouth hang open (launch animation only).
Path kisePocket({double dip = 0}) => Path()
  ..moveTo(36, 38)
  ..quadraticBezierTo(54, 38 + dip, 72, 38)
  ..lineTo(72, 60)
  ..cubicTo(72, 69, 63, 75, 54, 79)
  ..cubicTo(45, 75, 36, 69, 36, 60)
  ..close();

/// The Kise mark, drawn like the launcher icon: a white pocket on the brand-green circle.
class KiseLogo extends StatelessWidget {
  const KiseLogo({super.key, this.size = 32});
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Kise',
    image: true,
    child: CustomPaint(size: Size.square(size), painter: const _KiseLogoPainter()),
  );
}

class _KiseLogoPainter extends CustomPainter {
  const _KiseLogoPainter();
  @override
  void paint(Canvas canvas, Size size) {
    // Same geometry as res/drawable/ic_launcher_foreground.xml (a 108-unit adaptive icon).
    canvas.scale(size.width / 108);
    canvas.drawCircle(const Offset(54, 54), 54, Paint()..color = Kc.accent);
    canvas.drawPath(
      kisePocket(),
      Paint()
        ..color = Colors.white
        ..isAntiAlias = true,
    );
    canvas.drawLine(
      const Offset(40, 47),
      const Offset(68, 47),
      Paint()
        ..color = Kc.accent
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A compact switch: Material's own is 52 x 32, which looks heavy in a list of settings.
class Toggle extends StatelessWidget {
  const Toggle({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 40,
    height: 24,
    child: FittedBox(
      child: Switch(value: value, onChanged: onChanged, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
    ),
  );
}

/// A settings row with a [Toggle]; tapping anywhere on the row flips it.
class SwitchTile extends StatelessWidget {
  const SwitchTile({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.secondary,
    this.contentPadding,
    this.dense,
  });
  final bool? dense;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? title, subtitle, secondary;
  final EdgeInsetsGeometry? contentPadding;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ListTile(
      leading: secondary,
      title: title,
      subtitle: subtitle,
      contentPadding: contentPadding,
      dense: dense,
      enabled: onChanged != null,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      trailing: Toggle(value: value, onChanged: onChanged),
    ),
  );
}

/// A tinted card that says how something stands (backup on, alerts off…), with a short
/// explanation. Text wraps freely, so long translations never clip.
class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.icon, required this.title, required this.body, required this.color});
  final IconData icon;
  final String title, body;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(kRadius)),
        child: CustomPaint(
          painter: RingLines(color, alpha: 0.14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.16), shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(body, style: t.bodyMedium?.copyWith(color: mutedOf(context), height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A row that opens to numbered steps, for how-tos that most people need only once.
class StepsTile extends StatelessWidget {
  const StepsTile({super.key, required this.icon, required this.title, required this.steps});
  final IconData icon;
  final String title;
  final List<String> steps;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final green = theme.colorScheme.primary;
    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: Icon(icon),
        title: Text(title),
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 20),
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        children: [
          for (final (i, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: green.withValues(alpha: 0.14), shape: BoxShape.circle),
                    child: Text(
                      '${i + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(color: green, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(step, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// An amount at the end of a row: never wider than 45 % of the screen, so a name stays readable
/// next to even a billion-birr payment. Long amounts shrink a little instead of pushing the row.
class FitAmount extends StatelessWidget {
  const FitAmount(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.45),
    child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: child),
  );
}

/// A big amount on one line: shrinks to fit the screen instead of wrapping or clipping.
class FitLine extends StatelessWidget {
  const FitLine(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: child);
}

/// Asks for access to messages, always after saying what Kise reads and why: Google Play requires that
/// explanation, with a clear yes or no, before every request for SMS. True when access is given.
Future<bool> askSmsAccess(BuildContext context) async {
  if (await Native.hasSmsPermission()) return true;
  if (!context.mounted) return false;
  final l = L.of(context);
  final go = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: Text(l.smsTitle),
      content: Text('${l.smsDisclosure}\n\n${l.smsBody}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.notNow)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.smsAgree)),
      ],
    ),
  );
  return go == true && await Native.requestSmsPermission();
}

/// Turns the pop-up card on. When Android still has to allow it, says first what to do there:
/// since Android 11 its page is a list of every app, not Kise's own switch. False when the person
/// chose "Not now"; true once it is switched on (Android's own permission may follow).
Future<bool> turnOnPopup(BuildContext context) async {
  if (!await Native.popupAllowed()) {
    if (!context.mounted) return false;
    final l = L.of(context);
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.popupCard),
        content: Text(l.popupHowTo),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.notNow)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.turnOn)),
        ],
      ),
    );
    if (go != true) return false;
  }
  await Native.setPopup(true);
  return true;
}
