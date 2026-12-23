import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../platform/native.dart';
import 'theme.dart';
import 'widgets.dart';

const kIssuesUrl = 'https://github.com/SoloAk21/kise/issues';
const kGuideUrl = 'https://github.com/SoloAk21/kise/blob/main/docs/guide/Kise-guide.pdf';

/// Answers to the questions people ask most, in every app language.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final faqs = [
      // What people ask before they trust a money app comes first.
      (l.faqCodesQ, l.faqCodesA),
      (l.faqWhoQ, l.faqWhoA),
      (l.faqFakeQ, l.faqFakeA),
      (l.faqLostQ, l.faqLostA),
      (l.faqInstallQ, l.faqInstallA),
      (l.faqCostQ, l.faqCostA),
      (l.faqNoSmsQ, l.faqNoSmsA),
      (l.faqWipeQ, l.faqWipeA),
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
                leading: Icon(Icons.help_outline, color: theme.colorScheme.primary, size: 22),
                textColor: theme.colorScheme.onSurface,
                collapsedTextColor: theme.colorScheme.onSurface,
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                title: Text(q, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                childrenPadding: const EdgeInsets.fromLTRB(60, 0, 20, 16),
                expandedAlignment: Alignment.centerLeft,
                children: [Text(a, style: theme.textTheme.bodyMedium?.copyWith(color: mutedOf(context), height: 1.45))],
              ),
            ),
        ]),
        const SizedBox(height: 12),
        Group(children: [
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(l.fullGuide),
            subtitle: Text(l.fullGuideBody),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: () => Native.openUrl(kGuideUrl),
          ),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(l.reportProblem),
            subtitle: Text(l.reportProblemBody),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: () => Native.openUrl(kIssuesUrl),
          ),
        ]),
      ]),
    );
  }
}
