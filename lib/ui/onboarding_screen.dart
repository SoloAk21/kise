import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import 'theme.dart';
import 'widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  bool _appLock = true;
  bool _working = false;
  bool? _smsGranted;
  bool _asking = false;
  bool _canLock = true;
  bool? _alerts; // null: not asked yet
  bool _popup = false;
  bool _cloud = true; // Google backup is on unless the person turns it off.
  bool _autoOk = false;
  bool _battery = true; // Google's phone backup is end-to-end encrypted here: no passphrase needed.
  // Back from Android's "display over other apps" page: show whether it was allowed.
  late final _life = AppLifecycleListener(
    onResume: () {
      Native.popupState().then((v) => mounted ? setState(() => _popup = v) : null);
      Native.batteryOk().then((v) => mounted ? setState(() => _battery = v) : null);
      Native.autoBackupOk().then((v) => mounted ? setState(() => _autoOk = v) : null);
    },
  );

  @override
  void initState() {
    super.initState();
    _life;
    Native.canAuthenticate().then((v) => mounted ? setState(() => _canLock = v) : null);
    Native.autoBackupOk().then((v) => mounted ? setState(() => _autoOk = v) : null);
    Native.batteryOk().then((v) => mounted ? setState(() => _battery = v) : null);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  /// Android's notification dialog. The pop-up card is offered after, as its own row: opening Android's
  /// "display over other apps" list unasked surprised people.
  Future<void> _askAlerts() async {
    setState(() => _asking = true);
    // Alerts need the messages: someone who skipped that step gets the explanation again first.
    final sms = await askSmsAccess(context);
    final ok = sms && await Native.requestAlertPermissions();
    if (!mounted) return;
    setState(() {
      _asking = false;
      _alerts = ok;
      if (sms) _smsGranted = true;
    });
  }

  Future<void> _askSms() async {
    setState(() => _asking = true);
    final ok = await Native.requestSmsPermission();
    if (!mounted) return;
    setState(() {
      _asking = false;
      _smsGranted = ok;
    });
  }

  Future<void> _finish() async {
    setState(() => _working = true);
    try {
      await AppScope.read(
        context,
      ).finishOnboarding(appLock: _appLock && _canLock, alerts: _alerts, autoBackup: _cloud && _autoOk);
    } catch (e) {
      if (!mounted) return;
      setState(() => _working = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(L.of(context).error(e.runtimeType.toString()))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final theme = Theme.of(context);
    final (body, action, enabled) = switch (_step) {
      0 => (_welcome(l, theme), l.getStarted, true),
      1 => (_sms(l, theme), _smsGranted == null ? l.smsAgree : l.next, !_asking),
      2 => (_alertsStep(l, theme), _alerts == null ? l.turnOn : l.next, !_asking),
      3 => (_protect(l, theme), l.next, true),
      _ => (_backupStep(l, theme), l.getStarted, true),
    };
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: _step > 0 && !_working
            ? IconButton(icon: const Icon(Icons.arrow_back), tooltip: l.back, onPressed: () => setState(() => _step--))
            : null,
        title: _StepDots(step: _step, count: 5),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), child: body),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: _working
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                          const SizedBox(width: 12),
                          Text(l.settingUp),
                        ],
                      )
                    : FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                        onPressed: !enabled
                            ? null
                            : () {
                                if (_step == 1 && _smsGranted == null) {
                                  _askSms();
                                } else if (_step == 2 && _alerts == null) {
                                  _askAlerts();
                                } else if (_step < 4) {
                                  setState(() => _step++);
                                } else {
                                  _finish();
                                }
                              },
                        child: Text(action),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcome(L l, ThemeData theme) {
    final state = AppScope.of(context);
    final lang = langOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: PopupMenuButton<String>(
            tooltip: '',
            initialValue: lang,
            onSelected: (c) => state.setOnboardingLocale(Locale(c)),
            itemBuilder: (_) => [for (final (c, n) in kLanguages) PopupMenuItem(value: c, child: Text(n))],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: fillOf(context), borderRadius: BorderRadius.circular(20)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.translate, size: 18),
                  const SizedBox(width: 8),
                  Text(languageName(lang)),
                  const Icon(Icons.arrow_drop_down, size: 20),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            const KiseLogo(size: 56),
            const SizedBox(width: 14),
            Text(l.appName, style: theme.textTheme.displaySmall?.copyWith(color: theme.colorScheme.primary)),
          ],
        ),
        const SizedBox(height: 12),
        Text(l.welcomeTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(l.welcomeBody, style: theme.textTheme.bodyLarge?.copyWith(color: mutedOf(context))),
        const SizedBox(height: 32),
        for (final (icon, text) in [
          (Icons.wifi_off_outlined, l.promiseNoInternet),
          (Icons.person_off_outlined, l.promiseNoAccount),
          (Icons.lock_outline, l.promiseEncrypted),
          (Icons.cloud_off_outlined, l.promiseBackups),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 22, color: theme.colorScheme.onSurface),
                const SizedBox(width: 16),
                Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _sms(L l, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Avatar(icon: Icons.sms_outlined, size: 56),
        const SizedBox(height: 24),
        Text(l.smsTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(l.smsDisclosure, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 12),
        Text(l.smsBody, style: theme.textTheme.bodyLarge?.copyWith(color: mutedOf(context))),
        const SizedBox(height: 32),
        if (_smsGranted == true)
          Row(
            children: [
              Icon(Icons.check_circle, color: positiveOf(context)),
              const SizedBox(width: 10),
              Text(l.allowed, style: theme.textTheme.bodyLarge),
            ],
          )
        else if (_smsGranted == false)
          Text(l.smsDenied, style: theme.textTheme.bodyMedium?.copyWith(color: mutedOf(context)))
        else
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => setState(() => _smsGranted = false),
              child: Text(l.skipSms),
            ),
          ),
      ],
    );
  }

  Widget _alertsStep(L l, ThemeData theme) {
    Widget done(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: positiveOf(context)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
    Widget todo(String text, Future<void> Function() onTap) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(Icons.radio_button_unchecked, color: mutedOf(context)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
          TextButton(onPressed: onTap, child: Text(l.turnOn)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Avatar(icon: Icons.notifications_active_outlined, size: 56),
        const SizedBox(height: 24),
        Text(l.alertsStepTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(l.alertsStepBody, style: theme.textTheme.bodyLarge?.copyWith(color: mutedOf(context))),
        const SizedBox(height: 32),
        if (_alerts == true) ...[
          done(l.alerts),
          // Every recommended setting in one place: a tick when done, a button when not.
          if (_popup)
            done(l.popupCard)
          else
            todo(l.popupCard, () async {
              final on = await turnOnPopup(context);
              if (mounted) setState(() => _popup = on);
            }),
          if (_battery) done(l.batteryTitle) else todo(l.batteryTitle, Native.openBatterySettings),
        ] else if (_alerts == null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () async {
                await Native.setPopup(false);
                setState(() => _alerts = false);
              },
              child: Text(l.notNow),
            ),
          ),
      ],
    );
  }

  Widget _backupStep(L l, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const Align(
          alignment: Alignment.centerLeft,
          child: Avatar(icon: Icons.cloud_done_outlined, size: 56),
        ),
        const SizedBox(height: 24),
        Text(l.backupStepTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(l.backupStepBody, style: theme.textTheme.bodyLarge?.copyWith(color: mutedOf(context))),
        const SizedBox(height: 20),
        SwitchTile(
          contentPadding: EdgeInsets.zero,
          value: _cloud,
          onChanged: _working ? null : (v) => setState(() => _cloud = v),
          title: Text(l.googleBackup),
        ),
        // No passphrase to remember: Google's phone backup locks it with the phone's screen lock.
        if (_cloud && _autoOk) Text(l.autoBackupNote, style: theme.textTheme.bodyMedium),
        if (_cloud && !_autoOk) ...[
          Text(l.backupNeedsLock, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.lock_outline),
              label: Text(l.setScreenLock),
              onPressed: () async {
                await Native.openLockSettings();
              },
            ),
          ),
        ],
      ],
    );
  }

  // No passphrase at setup: the key is kept by the phone's secure hardware, so there is nothing to
  // remember or lose. (People who chose a passphrase in older versions keep it; see Settings.)
  Widget _protect(L l, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const Align(
          alignment: Alignment.centerLeft,
          child: Avatar(icon: Icons.lock_outline, size: 56),
        ),
        const SizedBox(height: 24),
        Text(l.protectStepTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(l.modeDeviceBody, style: theme.textTheme.bodyLarge?.copyWith(color: mutedOf(context))),
        const SizedBox(height: 20),
        SwitchTile(
          contentPadding: EdgeInsets.zero,
          value: _appLock && _canLock,
          onChanged: _canLock ? (v) => setState(() => _appLock = v) : null,
          title: Text(l.useAppLock),
          subtitle: _canLock ? null : Text(l.appLockNeedsScreenLock),
        ),
      ],
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step, required this.count});
  final int step;
  final int count;
  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onSurface;
    final off = Theme.of(context).colorScheme.outlineVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == step ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(color: i <= step ? on : off, borderRadius: BorderRadius.circular(3)),
          ),
      ],
    );
  }
}
