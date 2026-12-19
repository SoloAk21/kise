import 'package:material_ui/material_ui.dart';

import '../core/calendar/calendar.dart';
import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

enum FeePeriod { week, month, year }

/// Start and end (exclusive) of the [period] containing [now], shifted [offset] periods back.
(DateTime, DateTime) feePeriodRange(FeePeriod period, DateTime now, int offset) {
  switch (period) {
    case FeePeriod.week:
      final s = weekStart(now).subtract(Duration(days: 7 * offset));
      return (s, s.add(const Duration(days: 7)));
    case FeePeriod.month:
      final s = addMonths(now, -offset);
      return (s, monthEndIn(s));
    case FeePeriod.year:
      if (activeCalendar == CalendarKind.ethiopian) {
        final y = EthDate.fromGregorian(now).year - offset;
        return (EthDate(y, 1, 1).toGregorian(), EthDate(y + 1, 1, 1).toGregorian());
      }
      return (DateTime(now.year - offset), DateTime(now.year - offset + 1));
  }
}

/// Totals of everything charged on top of the money moved: service charges, levies and VAT.
class FeeTotals {
  FeeTotals(Iterable<Tx> txs, DateTime from, DateTime to) {
    for (final t in txs) {
      if (t.excluded || t.apart || t.occurredAt.isBefore(from) || !t.occurredAt.isBefore(to)) continue;
      if (t.fee + t.vat <= 0) continue;
      fees += t.fee;
      vat += t.vat;
      items.add(t);
      byProvider[t.providerId] = (byProvider[t.providerId] ?? 0) + t.fee + t.vat;
    }
    items.sort((a, b) => (b.fee + b.vat).compareTo(a.fee + a.vat));
  }
  double fees = 0, vat = 0;
  final items = <Tx>[];
  final byProvider = <String, double>{};
  double get total => fees + vat;
}

/// How much bank and wallet charges cost, per week, month or year.
class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});
  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  FeePeriod _period = FeePeriod.month;
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final (from, to) = feePeriodRange(_period, now, _offset);
    final (pFrom, pTo) = feePeriodRange(_period, now, _offset + 1);
    final cur = FeeTotals(s.txs, from, to);
    final prev = FeeTotals(s.txs, pFrom, pTo);
    final change = prev.total > 0 ? (cur.total - prev.total) / prev.total : null;
    final banks = cur.byProvider.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final label = switch (_period) {
      FeePeriod.week => '${shortDate(from, lang)} – ${shortDate(to.subtract(const Duration(days: 1)), lang)}',
      FeePeriod.month => monthName(from, lang),
      FeePeriod.year => activeCalendar == CalendarKind.ethiopian
          ? '${EthDate.fromGregorian(from).year}'
          : '${from.year}',
    };
    final red = negativeOf(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.feesTitle)),
      body: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SegmentedButton<FeePeriod>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: FeePeriod.week, label: Text(l.feesWeek)),
              ButtonSegment(value: FeePeriod.month, label: Text(l.feesMonth)),
              ButtonSegment(value: FeePeriod.year, label: Text(l.feesYear)),
            ],
            selected: {_period},
            onSelectionChanged: (v) => setState(() {
              _period = v.first;
              _offset = 0;
            }),
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
            tooltip: l.previous,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _offset++),
          ),
          Text(label, style: theme.textTheme.titleMedium),
          IconButton(
            tooltip: l.next,
            icon: const Icon(Icons.chevron_right),
            onPressed: _offset == 0 ? null : () => setState(() => _offset--),
          ),
        ]),
        Group(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.feesPaid, style: theme.textTheme.labelLarge?.copyWith(color: mutedOf(context))),
              const SizedBox(height: 4),
              FitLine(Text(money(cur.total, lang), maxLines: 1, style: theme.textTheme.headlineMedium?.copyWith(color: red))),
              const SizedBox(height: 6),
              Text(l.feesCount(cur.items.length), style: theme.textTheme.bodyMedium?.copyWith(color: mutedOf(context))),
              if (change != null && change.abs() >= 0.01) ...[
                const SizedBox(height: 4),
                Text(
                  change > 0 ? l.feesUp('${(change * 100).round()}') : l.feesDown('${(-change * 100).round()}'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: change > 0 ? red : positiveOf(context)),
                ),
              ],
            ]),
          ),
          ListTile(
            dense: true,
            title: Text(l.feesService),
            trailing: Text(money(cur.fees, lang), style: theme.textTheme.bodyLarge),
          ),
          ListTile(
            dense: true,
            title: Text(l.feesVat),
            trailing: Text(money(cur.vat, lang), style: theme.textTheme.bodyLarge),
          ),
        ]),
        if (cur.items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l.feesNone, textAlign: TextAlign.center, style: TextStyle(color: mutedOf(context))),
          )
        else ...[
          SectionTitle(l.feesByBank),
          Group(children: [
            for (final e in banks)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 20, 10),
                child: Row(children: [
                  ProviderBadge(e.key, size: 36),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(providerName(e.key, lang)),
                      const SizedBox(height: 6),
                      Meter(cur.total == 0 ? 0 : e.value / cur.total),
                    ]),
                  ),
                  const SizedBox(width: 14),
                  Text(money(e.value, lang), style: theme.textTheme.bodyLarge?.copyWith(color: red)),
                ]),
              ),
          ]),
          SectionTitle(l.feesBiggest),
          Group(children: [
            for (final t in cur.items.take(10))
              ListTile(
                leading: ProviderBadge(t.providerId, size: 36),
                title: Text(t.counterparty ?? providerName(t.providerId, lang), maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${shortDate(t.occurredAt, lang)} · ${money(t.amount, lang)}'),
                trailing: Text(money(t.fee + t.vat, lang), style: theme.textTheme.bodyLarge?.copyWith(color: red)),
                onTap: () => openTx(context, t.id),
              ),
          ]),
        ],
      ]),
    );
  }
}
