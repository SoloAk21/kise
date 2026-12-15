/// Assigns a category to a transaction: user rules first, then built-in hints.
library;

import '../model/models.dart';

/// Built-in category definitions, inserted on first run.
/// (name, Amharic name, icon name, color, isIncome)
const builtinCategories = <(String, String, String, int, bool)>[
  ('Food & groceries', 'ምግብና ሸቀጥ', 'restaurant', 0xFF2F6B4F, false),
  ('Transport', 'ትራንስፖርት', 'directions_bus', 0xFF1F6FB2, false),
  ('Airtime & internet', 'የአየር ሰዓትና ኢንተርኔት', 'phone_android', 0xFF0D8ABC, false),
  ('Bills & utilities', 'ክፍያዎችና አገልግሎቶች', 'receipt_long', 0xFFE2A832, false),
  ('Rent & home', 'ኪራይና ቤት', 'home', 0xFF6D4C41, false),
  ('Health', 'ጤና', 'local_hospital', 0xFFC0392B, false),
  ('Education', 'ትምህርት', 'school', 0xFF5E35B1, false),
  ('Shopping', 'ግብይት', 'shopping_bag', 0xFFAD1457, false),
  ('Family & gifts', 'ቤተሰብና ስጦታ', 'favorite', 0xFFEF6C00, false),
  ('Transfers out', 'የተላከ ገንዘብ', 'call_made', 0xFF546E7A, false),
  ('Cash withdrawal', 'ጥሬ ገንዘብ ማውጫ', 'atm', 0xFF37474F, false),
  ('Bank fees', 'የባንክ ክፍያዎች', 'account_balance', 0xFF8D6E63, false),
  ('Salary', 'ደመወዝ', 'work', 0xFF2E7D32, true),
  ('Money received', 'የተቀበሉት ገንዘብ', 'call_received', 0xFF00897B, true),
  ('Other income', 'ሌላ ገቢ', 'savings', 0xFF558B2F, true),
];

/// Keyword hints mapped to built-in category names. Matched case-insensitively
/// against the counterparty and the message text.
const _hints = <String, List<String>>{
  'Airtime & internet': ['ethio telecom', 'ethiotelecom', 'safaricom', 'airtime', 'data package', 'recharg'],
  'Transport': ['ride', 'feres', 'zayride', 'taxi', 'fuel', 'total energies', 'noc ', 'yango'],
  'Bills & utilities': ['electric', 'eelpa', 'eeu', 'water', 'aawsa', 'dstv', 'canal+', 'pay bill'],
  'Food & groceries': ['supermarket', 'shoa', 'queens', 'restaurant', 'cafe', 'bakery', 'kaldis', 'tomoca'],
  'Health': ['pharmacy', 'hospital', 'clinic'],
  'Education': ['school', 'university', 'college', 'tuition'],
  'Salary': ['salary', 'payroll', 'ደመወዝ'],
};

class Categorizer {
  Categorizer({required List<Rule> rules, required List<Category> categories})
      : _rules = [...rules]..sort((a, b) => b.priority.compareTo(a.priority)),
        _byName = {for (final c in categories) c.name: c.id};

  final List<Rule> _rules;
  final Map<String, int> _byName;

  int? categorize({required String? counterparty, required String text, required Direction direction,
      required TxKind kind}) {
    final hay = '${counterparty ?? ''} $text'.toLowerCase();

    for (final r in _rules) {
      final p = r.pattern.trim().toLowerCase();
      if (p.isNotEmpty && hay.contains(p)) return r.categoryId;
    }

    for (final e in _hints.entries) {
      final id = _byName[e.key];
      if (id == null) continue;
      final cat = e.key == 'Salary';
      if (cat && direction != Direction.credit) continue;
      if (!cat && direction == Direction.credit) continue;
      if (e.value.any(hay.contains)) return id;
    }

    String? byKind;
    if (direction == Direction.credit) {
      byKind = kind == TxKind.transfer ? 'Money received' : 'Other income';
    } else {
      byKind = switch (kind) {
        TxKind.airtime => 'Airtime & internet',
        TxKind.withdrawal => 'Cash withdrawal',
        TxKind.bill => 'Bills & utilities',
        TxKind.transfer => 'Transfers out',
        _ => null,
      };
    }
    return byKind == null ? null : _byName[byKind];
  }
}
