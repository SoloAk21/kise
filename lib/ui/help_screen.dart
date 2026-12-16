import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../platform/native.dart';
import 'widgets.dart';

const kIssuesUrl = 'https://github.com/SoloAk21/kise/issues';

/// Answers to the questions people ask most, in every app language.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final faqs = [
      (l.faq1Q, l.faq1A),
      (l.faq2Q, l.faq2A),
      (l.faq3Q, l.faq3A),
      (l.faq4Q, l.faq4A),
      (l.faq5Q, l.faq5A),
      (l.faq6Q, l.faq6A),
      (l.faq7Q, l.faq7A),
      (l.faq8Q, l.faq8A),
    ];
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.help)),
      body: ListView(padding: const EdgeInsets.fromLTRB(0, 8, 0, 32), children: [
        Group(children: [
          for (final (q, a) in faqs)
            Theme(
              // No divider lines from ExpansionTile: the Group already separates rows.
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                textColor: theme.colorScheme.onSurface,
                collapsedTextColor: theme.colorScheme.onSurface,
                title: Text(q, style: theme.textTheme.titleSmall),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedAlignment: Alignment.centerLeft,
                children: [Text(a, style: theme.textTheme.bodyMedium)],
              ),
            ),
        ]),
        const SizedBox(height: 12),
        Group(children: [
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(l.reportProblem),
            subtitle: Text(l.reportProblemBody),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => Native.openUrl(kIssuesUrl),
          ),
        ]),
      ]),
    );
  }
}
