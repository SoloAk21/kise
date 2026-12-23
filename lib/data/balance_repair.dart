/// The database side of the balance check (`core/analytics/balance_check.dart`): books what the
/// person says a gap was, and takes it back when the real message turns up later.
library;

import '../core/analytics/balance_check.dart';
import '../core/model/models.dart';
import 'database.dart';
import 'repository.dart';

const _filled = 'gap_fill_', _known = 'gap_ok_';

extension BalanceRepair on Repository {
  /// Everything that moved [acct], oldest first. [without]: leave this transaction out.
  List<BalanceEvent> balanceEvents(int acct, {int? without, bool onlyMessages = false}) => [
    for (final r in db.select(
      'SELECT id, direction, amount, fee, vat, balance_after, occurred_at FROM transactions '
      'WHERE account_id = ? AND deleted_at IS NULL ${onlyMessages ? 'AND is_manual = 0 ' : ''}'
      'ORDER BY occurred_at, id',
      [acct],
    ))
      if (r['id'] != without) _event(r),
  ];

  static BalanceEvent _event(Map<String, dynamic> r) {
    final amount = (r['amount'] as num).toDouble();
    final charges = (r['fee'] as num).toDouble() + (r['vat'] as num).toDouble();
    return BalanceEvent(
      r['id'] as int,
      DateTime.fromMillisecondsSinceEpoch(r['occurred_at'] as int),
      r['direction'] == Direction.credit.name ? amount : -amount - charges,
      (r['balance_after'] as num?)?.toDouble(),
      charges: charges,
    );
  }

  /// Books [gap] as a transaction inside its window, which closes it. Returns its id.
  int fillGap(BalanceGap gap, {required TxKind kind, int? categoryId, bool ownTransfer = false}) =>
      inTransaction(db, () {
        final provider = db.select('SELECT provider FROM accounts WHERE id = ?', [gap.accountId]).first['provider'];
        // Just before the message that showed the gap: the latest moment it can have happened.
        final at = gap.to.millisecondsSinceEpoch - 1;
        db.execute(
          'INSERT INTO transactions(account_id, provider, direction, kind, amount, occurred_at, category_id, '
          'is_manual, is_excluded) VALUES (?,?,?,?,?,?,?,1,?)',
          [
            gap.accountId,
            provider,
            (gap.amount < 0 ? Direction.debit : Direction.credit).name,
            kind.name,
            gap.amount.abs(),
            at,
            categoryId,
            ownTransfer ? 1 : 0,
          ],
        );
        final id = db.lastInsertRowId;
        // The other side is a move between the person's own accounts too.
        if (ownTransfer && gap.related != null) {
          db.execute('UPDATE transactions SET is_excluded = 1 WHERE id = ?', [gap.related]);
        }
        setSetting('$_filled$id', '${gap.accountId}');
        return id;
      });

  /// The person knows about this gap and wants it left as it is.
  void leaveGap(BalanceGap gap) => setSetting('$_known${gap.afterId}', gap.amount.toStringAsFixed(2));

  bool gapLeft(BalanceGap gap) => getSetting('$_known${gap.afterId}') == gap.amount.toStringAsFixed(2);

  /// Whether transaction [id] was booked from a gap rather than read or typed.
  bool isGapFill(int id) => getSetting('$_filled$id') != null;

  /// After new messages for [acct]: an entry booked from a gap goes when the real message has come
  /// (or shrinks to what is still missing), so nothing is counted twice; and a transaction Kise was
  /// unsure about is settled when the balances around it prove it.
  void recheckBalances(int acct) {
    final fills = db.select(
      "SELECT key FROM settings WHERE substr(key, 1, ${_filled.length}) = '$_filled' AND value = ?",
      ['$acct'],
    );
    for (final f in fills) {
      final key = f['key'] as String, id = int.parse(key.substring(_filled.length));
      final row = db.select(
        'SELECT direction, amount, occurred_at FROM transactions WHERE id = ? AND deleted_at IS NULL',
        [id],
      );
      if (row.isEmpty) {
        deleteSetting(key); // The person deleted it.
        continue;
      }
      final at = DateTime.fromMillisecondsSinceEpoch(row.first['occurred_at'] as int);
      final health = checkBalances(acct, balanceEvents(acct, without: id));
      // Nothing states a balance after it: there is nothing to tell whether it is still needed.
      if (!health.reliable || health.statedAt == null || health.statedAt!.isBefore(at)) continue;
      final open = health.gaps.where((g) => !at.isBefore(g.from) && !at.isAfter(g.to)).firstOrNull;
      if (open == null) {
        db.execute('DELETE FROM transactions WHERE id = ?', [id]);
        deleteSetting(key);
      } else if (open.amount.abs() != row.first['amount'] &&
          (open.amount < 0) == (row.first['direction'] == Direction.debit.name)) {
        db.execute('UPDATE transactions SET amount = ?, fee = 0, vat = 0 WHERE id = ?', [open.amount.abs(), id]);
      }
    }
    final unsure = db.select(
      'SELECT id FROM transactions WHERE account_id = ? AND review = 1 AND deleted_at IS NULL AND raw IS NOT NULL',
      [acct],
    );
    if (unsure.isEmpty) return;
    final proven = checkBalances(acct, balanceEvents(acct)).proven;
    for (final r in unsure) {
      if (proven.contains(r['id'])) markReviewed(r['id'] as int);
    }
  }
}
