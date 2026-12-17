import 'package:material_ui/material_ui.dart';

import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import 'theme.dart';
import 'widgets.dart';

/// Which senders Kise reads, and a way to add a bank it doesn't know: senders on the phone whose
/// messages carry amounts are listed, and the person taps "this is my bank".
class BanksScreen extends StatefulWidget {
  const BanksScreen({super.key});
  @override
  State<BanksScreen> createState() => _BanksScreenState();
}

class _BanksScreenState extends State<BanksScreen> {
  List<SenderHint>? _found;
  bool _all = false;

  @override
  void initState() {
    super.initState();
    _scan();
  }

  Future<void> _scan() async {
    final found = await Native.findSenders(allSenderAliases());
    if (mounted) setState(() => _found = found);
  }

  Future<void> _assign(String sender) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final id = await pickBank(context);
    if (id == null || !mounted) return;
    await s.addCustomSender(sender, id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.senderAdded(sender))));
    _scan();
  }

  Future<void> _addByName() async {
    final l = L.of(context);
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.addSender),
        content: TextField(controller: c, autofocus: true, decoration: InputDecoration(labelText: l.senderHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text(l.save)),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) await _assign(name);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final muted = mutedOf(context);
    final own = s.customSenderList;
    final known = [...providers]..sort((a, b) => providerName(a.id, lang).compareTo(providerName(b.id, lang)));
    final off = s.mutedProviders;
    // Banks this phone uses (or that were turned off) first, so the switch you want is at the top.
    final used = {for (final a in s.accounts) a.providerId, ...off};
    final mine = [...known.where((p) => used.contains(p.id)), ...known.where((p) => !used.contains(p.id))];
    Widget switchFor(Provider p) => SwitchListTile(
          secondary: ProviderBadge(p.id, size: 32),
          title: Text(providerName(p.id, lang)),
          subtitle: off.contains(p.id)
              ? Text(l.notRead)
              : providerFullName(p.id, lang) == providerName(p.id, lang)
                  ? null
                  : Text(providerFullName(p.id, lang), maxLines: 1, overflow: TextOverflow.ellipsis),
          dense: true,
          value: !off.contains(p.id),
          onChanged: (v) => s.setProviderMuted(p.id, !v),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.secBanks)),
      body: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Text(l.banksBody, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
        ),
        SectionTitle(l.foundOnPhone),
        Group(children: [
          if (_found == null)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else if (_found!.isEmpty)
            ListTile(leading: const Icon(Icons.check_circle_outline), title: Text(l.foundNone))
          else ...[
            ListTile(subtitle: Text(l.foundBody)),
            for (final f in _found!)
              ListTile(
                leading: CircleAvatar(child: Text(initialsOf(f.address))),
                title: Text(f.address),
                subtitle: Text('${l.moneyMessages(f.money)}\n${f.sample}', maxLines: 3, overflow: TextOverflow.ellipsis),
                isThreeLine: true,
                trailing: const Icon(Icons.add_circle_outline),
                onTap: () => _assign(f.address),
              ),
          ],
        ]),
        if (own.isNotEmpty) ...[
          SectionTitle(l.yourSenders),
          Group(children: [
            for (final (sender, id) in own)
              ListTile(
                leading: ProviderBadge(id),
                title: Text(providerName(id, lang)),
                subtitle: Text(sender),
                trailing: IconButton(
                  tooltip: l.removeSender,
                  icon: const Icon(Icons.close),
                  onPressed: () => s.removeCustomSender(sender),
                ),
              ),
          ]),
        ],
        const SizedBox(height: 12),
        Group(children: [
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(l.addSender),
            onTap: _addByName,
          ),
        ]),
        SectionTitle(l.supportedBanks(known.length)),
        Group(children: [
          ListTile(subtitle: Text(l.stopReadingBody)),
          for (final p in _all ? mine.where((p) => used.contains(p.id)) : mine.take(used.length > 6 ? used.length : 6))
            switchFor(p),
          if (!_all)
            ListTile(
              title: Text(l.seeAll, style: TextStyle(color: theme.colorScheme.primary)),
              onTap: () => setState(() => _all = true),
            ),
        ]),
        if (_all)
          for (final kind in [ProviderKind.bank, ProviderKind.microfinance, ProviderKind.wallet]) ...[
            SectionTitle('${kindLabel(l, kind)} (${known.where((p) => p.kind == kind).length})'),
            Group(children: [
              for (final p in known.where((p) => p.kind == kind && !used.contains(p.id))) switchFor(p),
            ]),
          ],
        SectionTitle(l.knownPayees),
        Group(children: [
          ListTile(subtitle: Text(l.knownPayeesBody)),
          for (final kind in [ProviderKind.insurance, ProviderKind.government, ProviderKind.gateway])
            ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text(kindLabel(l, kind)),
              subtitle: Text('${payees.where((p) => p.kind == kind).length}'),
              children: [
                for (final p in [...payees.where((p) => p.kind == kind)]
                  ..sort((a, b) => providerName(a.id, lang).compareTo(providerName(b.id, lang))))
                  ListTile(
                    dense: true,
                    leading: ProviderBadge(p.id, size: 32),
                    title: Text(providerName(p.id, lang)),
                    subtitle: providerFullName(p.id, lang) == providerName(p.id, lang)
                        ? null
                        : Text(providerFullName(p.id, lang), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
              ],
            ),
        ]),
      ]),
    );
  }
}

/// Asks which bank a sender belongs to: one of the banks Kise knows, or another one by name.
Future<String?> pickBank(BuildContext context) {
  final l = L.of(context);
  final lang = langOf(context);
  final known = [...providers]..sort((a, b) => providerName(a.id, lang).compareTo(providerName(b.id, lang)));
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      builder: (ctx, scroll) => ListView(controller: scroll, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Text(l.whichBank, style: Theme.of(ctx).textTheme.titleLarge),
        ),
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.edit_outlined)),
          title: Text(l.otherBank),
          onTap: () async {
            final c = TextEditingController();
            final name = await showDialog<String>(
              context: ctx,
              builder: (d) => AlertDialog(
                title: Text(l.otherBank),
                content: TextField(controller: c, autofocus: true, decoration: InputDecoration(labelText: l.bankName)),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(d), child: Text(l.cancel)),
                  FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: Text(l.save)),
                ],
              ),
            );
            if (name != null && name.isNotEmpty && ctx.mounted) Navigator.pop(ctx, 'custom:$name');
          },
        ),
        for (final p in known)
          ListTile(
            leading: ProviderBadge(p.id),
            title: Text(providerName(p.id, lang)),
            onTap: () => Navigator.pop(ctx, p.id),
          ),
      ]),
    ),
  );
}

String kindLabel(L l, ProviderKind k) => switch (k) {
      ProviderKind.bank => l.kindBank,
      ProviderKind.microfinance => l.kindMicrofinance,
      ProviderKind.wallet => l.kindWallet,
      ProviderKind.insurance => l.kindInsurance,
      ProviderKind.government => l.kindGovernment,
      ProviderKind.gateway => l.kindGateway,
    };
