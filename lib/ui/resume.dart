import 'package:material_ui/material_ui.dart';

/// Where the person was in the app, so unlocking brings them back to the same page (Settings,
/// an account, a report) instead of Home. Kept in memory only: nothing about it is stored.
class Resume {
  Resume._();

  /// Pages open on top of the tabs, oldest first (see openPage).
  static final pages = <Widget>[];
  static int tab = 0;

  /// How long after locking the place is kept.
  static const keepFor = Duration(minutes: 5);

  static ({int tab, List<Widget> pages, DateTime at})? _saved;

  /// Called just before the app locks.
  static void save() => _saved = (tab: tab, pages: List.of(pages), at: DateTime.now());

  /// The place saved at the last lock, once, if it is recent enough.
  static ({int tab, List<Widget> pages, DateTime at})? take() {
    final s = _saved;
    _saved = null;
    if (s == null || DateTime.now().difference(s.at) > keepFor) return null;
    return s;
  }
}
