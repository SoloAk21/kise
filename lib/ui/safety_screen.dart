import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../platform/native.dart';
import 'theme.dart';
import 'widgets.dart';

/// "Is Kise safe?": what Kise can and cannot do on this phone. The internet answer is read from
/// Android at that moment, and the last rows show how to check it without trusting Kise.
class SafetyScreen extends StatefulWidget {
  const SafetyScreen({super.key});
  @override
  State<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends State<SafetyScreen> {
  bool? _offline;
  String _signer = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final perms = await Native.permissions();
    final signer = await Native.signer();
    if (!mounted) return;
    setState(() {
      _offline = perms.isEmpty ? null : !perms.contains('android.permission.INTERNET');
      _signer = signer;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final green = positiveOf(context);
    Widget row(IconData icon, String title, String body) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Icon(icon, color: green),
          title: Text(title),
          subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(body)),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.safetyTitle)),
      body: ListView(padding: const EdgeInsets.fromLTRB(0, 8, 0, 32), children: [
        if (_offline == false)
          StatusCard(icon: Icons.warning_amber, title: l.safeNetBad, body: l.safeNetBadBody, color: negativeOf(context))
        else if (_offline == true)
          StatusCard(icon: Icons.wifi_off_outlined, title: l.safeNet, body: l.safeNetBody, color: green),
        const SizedBox(height: 12),
        Group(children: [
          row(Icons.password_outlined, l.safeCodes, l.safeCodesBody),
          row(Icons.forum_outlined, l.safePeople, l.safePeopleBody),
          row(Icons.pin_outlined, l.safePin, l.safePinBody),
          row(Icons.lock_outline, l.safeStore, l.safeStoreBody),
          row(Icons.account_balance_outlined, l.safeNotBank, l.safeNotBankBody),
        ]),
        SectionTitle(l.safeCheck),
        Group(children: [
          ListTile(
            leading: const Icon(Icons.verified_user_outlined),
            title: Text(l.safePerms),
            subtitle: Text(l.safePermsBody),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: Native.openAppInfo,
          ),
          if (_signer.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.fingerprint),
              title: Text(l.safeSigner),
              subtitle: Text('${l.safeSignerBody}\n\n$_signer'),
              trailing: const Icon(Icons.copy, size: 20),
              onTap: () => Clipboard.setData(ClipboardData(text: _signer)),
            ),
        ]),
      ]),
    );
  }
}
