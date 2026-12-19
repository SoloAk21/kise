/// Formats the person taught Kise on their own phone.
///
/// When a bank message can't be read, the person picks "Money in" or "Money out" and taps the
/// amount (and, if it is there, the balance) among the figures in it. Kise keeps the message's
/// shape: its words without the figures, which figure is the amount and which the balance. A later
/// message from the same bank with the same shape is read the same way. Nothing leaves the phone:
/// formats live in the encrypted database and travel only inside the encrypted backup.
library;

import 'dart:convert';

import '../model/models.dart';
import 'parser.dart' show withoutInvisibles;

/// A figure written in a message: "1,250.00", "500", "0.50". Never digits glued to letters
/// (references such as "FT26081847CZ" are not figures).
final _figure = RegExp(
  r'(?<![A-Za-z0-9.,])\d{1,3}(?:,\d{3})+(?:\.\d+)?(?![A-Za-z0-9])|(?<![A-Za-z0-9.,])\d+(?:\.\d+)?(?![A-Za-z0-9])',
);
final _word = RegExp(r'[^\W\d_]{2,}', unicode: true);

/// The figures in [body], in order, as written.
List<String> figuresIn(String body) => [for (final m in _figure.allMatches(withoutInvisibles(body))) m[0]!];

double? figureValue(String raw) => double.tryParse(raw.replaceAll(',', ''));

/// The words of [body] without its figures, lower-cased: the message's shape.
Set<String> shapeOf(String body) => {for (final m in _word.allMatches(withoutInvisibles(body).toLowerCase())) m[0]!};

class LearnedFormat {
  const LearnedFormat({
    required this.provider,
    required this.shape,
    required this.figures,
    required this.amountAt,
    required this.direction,
    this.balanceAt,
  });

  /// Learns from one message the person read for Kise. Null when [amountAt] (or [balanceAt]) is
  /// not one of the message's figures.
  static LearnedFormat? teach({
    required String provider,
    required String body,
    required Direction direction,
    required int amountAt,
    int? balanceAt,
  }) {
    final f = figuresIn(body);
    if (amountAt < 0 || amountAt >= f.length) return null;
    if (balanceAt != null && (balanceAt < 0 || balanceAt >= f.length || balanceAt == amountAt)) return null;
    return LearnedFormat(
      provider: provider,
      shape: shapeOf(body),
      figures: f.length,
      amountAt: amountAt,
      balanceAt: balanceAt,
      direction: direction,
    );
  }

  final String provider;
  final Set<String> shape;

  /// How many figures the message has; a message with a different count is another shape.
  final int figures;
  final int amountAt;
  final int? balanceAt;
  final Direction direction;

  /// How alike two shapes must be: most words the same, a name or a date word may differ.
  static const minSimilarity = 0.8;

  double similarity(Set<String> other) {
    if (shape.isEmpty || other.isEmpty) return 0;
    final common = shape.intersection(other).length;
    return common / (shape.length + other.length - common);
  }

  /// Reads [body] the way the person taught, or null when it is not this shape. The result is
  /// always marked for a look (medium confidence), so a wrong guess is easy to catch.
  ParsedSms? read(String providerId, String body) {
    if (providerId != provider) return null;
    final f = figuresIn(body);
    if (f.length != figures) return null;
    if (similarity(shapeOf(body)) < minSimilarity) return null;
    final amount = figureValue(f[amountAt]);
    if (amount == null || amount <= 0) return null;
    return ParsedSms(
      providerId: providerId,
      direction: direction,
      kind: TxKind.other,
      amount: amount,
      balance: balanceAt == null ? null : figureValue(f[balanceAt!]),
      confidence: Confidence.medium,
    );
  }

  Map<String, Object?> toJson() => {
    'p': provider,
    's': shape.toList()..sort(),
    'n': figures,
    'a': amountAt,
    'b': balanceAt,
    'd': direction.name,
  };

  static LearnedFormat? fromJson(Object? j) {
    if (j is! Map) return null;
    try {
      return LearnedFormat(
        provider: j['p'] as String,
        shape: {...(j['s'] as List).cast<String>()},
        figures: j['n'] as int,
        amountAt: j['a'] as int,
        balanceAt: j['b'] as int?,
        direction: Direction.values.byName(j['d'] as String),
      );
    } catch (_) {
      return null;
    }
  }

  static String encodeAll(List<LearnedFormat> l) => jsonEncode([for (final f in l) f.toJson()]);

  static List<LearnedFormat> decodeAll(String? s) {
    if (s == null || s.isEmpty) return const [];
    try {
      return [for (final j in jsonDecode(s) as List) ?LearnedFormat.fromJson(j)];
    } catch (_) {
      return const [];
    }
  }
}

/// The first taught format that reads [body], if any.
ParsedSms? readLearned(List<LearnedFormat> formats, String providerId, String body) {
  if (formats.isEmpty || body.length > 2000) return null;
  for (final f in formats) {
    final p = f.read(providerId, body);
    if (p != null) return p;
  }
  return null;
}
