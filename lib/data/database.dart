/// Encrypted SQLite database (SQLite3MultipleCiphers, ChaCha20-Poly1305).
library;

import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

const schemaVersion = 9;

/// Columns of every table. Backups are restored through this whitelist only.
const tableColumns = <String, List<String>>{
  'accounts': ['id', 'provider', 'label', 'number_hint', 'balance', 'balance_at', 'is_hidden', 'in_total', 'whose'],
  'categories': ['id', 'name', 'name_am', 'icon', 'color', 'is_income', 'is_builtin'],
  'transactions': [
    'id', 'account_id', 'sms_id', 'provider', 'direction', 'kind', 'amount', 'fee', 'vat',
    'balance_after', 'counterparty', 'reference', 'occurred_at', 'category_id', 'note', 'raw',
    'is_manual', 'is_excluded', 'deleted_at', 'splits', 'review', 'filed',
  ],
  'rules': ['id', 'pattern', 'category_id', 'priority'],
  'budgets': ['id', 'category_id', 'monthly_limit', 'rollover'],
  'goals': ['id', 'name', 'target', 'saved', 'deadline', 'kind', 'account_ids'],
  'recurring': ['id', 'name', 'amount', 'interval_days', 'anchor', 'status', 'is_manual'],
  'unparsed': ['sms_id', 'provider', 'body', 'received_at'],
  'loans': ['id', 'person', 'side', 'amount', 'repaid', 'started', 'due', 'note'],
  'circles': ['id', 'name', 'kind', 'amount', 'interval_days', 'anchor', 'members', 'my_turn', 'paid', 'received'],
  'settings': ['key', 'value'],
};

/// Values for columns added after schema 1, used when restoring an older backup.
const columnDefaults = <String, Object?>{'kind': 'manual', 'account_ids': '', 'rollover': 0, 'in_total': 1, 'deleted_at': null, 'splits': null, 'review': 0, 'filed': 0, 'whose': 'mine'};

const _schema = '''
CREATE TABLE IF NOT EXISTS accounts(
  id INTEGER PRIMARY KEY, provider TEXT NOT NULL, label TEXT NOT NULL, number_hint TEXT NOT NULL DEFAULT '',
  balance REAL, balance_at INTEGER, is_hidden INTEGER NOT NULL DEFAULT 0, in_total INTEGER NOT NULL DEFAULT 1,
  whose TEXT NOT NULL DEFAULT 'mine', UNIQUE(provider, number_hint));
CREATE TABLE IF NOT EXISTS categories(
  id INTEGER PRIMARY KEY, name TEXT NOT NULL, name_am TEXT NOT NULL DEFAULT '', icon TEXT NOT NULL,
  color INTEGER NOT NULL, is_income INTEGER NOT NULL DEFAULT 0, is_builtin INTEGER NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS transactions(
  id INTEGER PRIMARY KEY, account_id INTEGER REFERENCES accounts(id) ON DELETE SET NULL,
  sms_id INTEGER UNIQUE, provider TEXT NOT NULL, direction TEXT NOT NULL, kind TEXT NOT NULL,
  amount REAL NOT NULL, fee REAL NOT NULL DEFAULT 0, vat REAL NOT NULL DEFAULT 0, balance_after REAL,
  counterparty TEXT, reference TEXT, occurred_at INTEGER NOT NULL,
  category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL, note TEXT, raw TEXT,
  is_manual INTEGER NOT NULL DEFAULT 0, is_excluded INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER, splits TEXT, review INTEGER NOT NULL DEFAULT 0,
  filed INTEGER NOT NULL DEFAULT 0,
  UNIQUE(provider, reference));
CREATE INDEX IF NOT EXISTS tx_time ON transactions(occurred_at DESC);
CREATE TABLE IF NOT EXISTS rules(
  id INTEGER PRIMARY KEY, pattern TEXT NOT NULL,
  category_id INTEGER NOT NULL REFERENCES categories(id) ON DELETE CASCADE, priority INTEGER NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS budgets(
  id INTEGER PRIMARY KEY, category_id INTEGER NOT NULL UNIQUE REFERENCES categories(id) ON DELETE CASCADE,
  monthly_limit REAL NOT NULL, rollover INTEGER NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS goals(
  id INTEGER PRIMARY KEY, name TEXT NOT NULL, target REAL NOT NULL, saved REAL NOT NULL DEFAULT 0,
  deadline INTEGER, kind TEXT NOT NULL DEFAULT 'manual', account_ids TEXT NOT NULL DEFAULT '');
CREATE TABLE IF NOT EXISTS recurring(
  id INTEGER PRIMARY KEY, name TEXT NOT NULL, amount REAL NOT NULL, interval_days INTEGER NOT NULL,
  anchor INTEGER NOT NULL, status TEXT NOT NULL DEFAULT 'active', is_manual INTEGER NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS unparsed(
  sms_id INTEGER PRIMARY KEY, provider TEXT NOT NULL, body TEXT NOT NULL, received_at INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS settings(key TEXT PRIMARY KEY, value TEXT NOT NULL);
$_v3Tables''';

/// Tables added in schema 3: money lent or borrowed, and Equb / Idir groups.
const _v3Tables = '''
CREATE TABLE IF NOT EXISTS loans(
  id INTEGER PRIMARY KEY, person TEXT NOT NULL, side TEXT NOT NULL, amount REAL NOT NULL,
  repaid REAL NOT NULL DEFAULT 0, started INTEGER NOT NULL, due INTEGER, note TEXT);
CREATE TABLE IF NOT EXISTS circles(
  id INTEGER PRIMARY KEY, name TEXT NOT NULL, kind TEXT NOT NULL, amount REAL NOT NULL,
  interval_days INTEGER NOT NULL, anchor INTEGER NOT NULL, members INTEGER NOT NULL DEFAULT 1,
  my_turn INTEGER, paid INTEGER NOT NULL DEFAULT 0, received INTEGER NOT NULL DEFAULT 0);
''';

String toHex(List<int> b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

class WrongKeyException implements Exception {}

/// Opens (or creates) the database at [path] with the 256-bit [key].
/// Pass a null key only in tests that need a plain in-memory database.
Database openDatabase(String path, Uint8List? key) {
  final db = path == ':memory:' ? sqlite3.openInMemory() : sqlite3.open(path);
  try {
    if (key != null) {
      if (key.length != 32) throw ArgumentError('key must be 32 bytes');
      // Refuse to run if the encrypting SQLite build did not load (a silent fallback to the
      // system's plain SQLite would store everything unencrypted).
      // Plain SQLite ignores the unknown pragma and returns no row.
      final cipher = db.select("PRAGMA cipher = 'chacha20';");
      if (cipher.isEmpty || '${cipher.first.values.first}'.toLowerCase() != 'chacha20') {
        db.close();
        throw StateError('SQLite3MultipleCiphers is not available; refusing to open unencrypted');
      }
      db.execute("PRAGMA hexkey = '${toHex(key)}';");
    }
    db.select('SELECT count(*) FROM sqlite_master;'); // Fails here when the key is wrong.
  } on SqliteException {
    db.close();
    throw WrongKeyException();
  }
  db.execute('PRAGMA foreign_keys = ON;');
  db.execute('PRAGMA secure_delete = ON;'); // Deleted rows are overwritten, not left in free pages.
  db.execute('PRAGMA journal_mode = WAL;');
  final v = db.select('PRAGMA user_version;').first.values.first as int;
  if (v < schemaVersion) {
    inTransaction(db, () {
      if (v == 0) {
        db.execute(_schema);
      } else {
        _migrate(db, v);
      }
      db.execute('PRAGMA user_version = $schemaVersion;');
    });
  }
  return db;
}

/// Runs [body] as one transaction: either all of its changes are stored or, if it throws, none are.
T inTransaction<T>(Database db, T Function() body) {
  db.execute('BEGIN;');
  try {
    final result = body();
    db.execute('COMMIT;');
    return result;
  } catch (_) {
    db.execute('ROLLBACK;');
    _rollbackHooks[db]?.call();
    rethrow;
  }
}

final _rollbackHooks = Expando<void Function()>('rollback');

/// Calls [hook] whenever a transaction on [db] is rolled back, so in-memory copies can be dropped.
void onRollback(Database db, void Function() hook) => _rollbackHooks[db] = hook;

/// Like [openDatabase], and also repairs databases made by versions up to 1.2.0, which zeroed
/// the key before using it and so encrypted the database with 32 zero bytes. Such a database
/// is opened once with that key and re-encrypted with the real one.
Database openDatabaseRecovering(String path, Uint8List key) {
  try {
    return openDatabase(path, key);
  } on WrongKeyException {
    final db = openDatabase(path, Uint8List(32)); // Still WrongKeyException if not that case.
    db.execute('PRAGMA journal_mode = DELETE;'); // Rekeying is not supported in WAL mode.
    db.execute("PRAGMA hexrekey = '${toHex(key)}';");
    db.execute('PRAGMA journal_mode = WAL;');
    return db;
  }
}

/// Upgrades an existing database step by step. Each step runs inside the caller's transaction.
void _migrate(Database db, int from) {
  if (from < 2) {
    db.execute("ALTER TABLE goals ADD COLUMN kind TEXT NOT NULL DEFAULT 'manual';");
    db.execute("ALTER TABLE goals ADD COLUMN account_ids TEXT NOT NULL DEFAULT '';");
    db.execute('''
CREATE TABLE IF NOT EXISTS recurring(
  id INTEGER PRIMARY KEY, name TEXT NOT NULL, amount REAL NOT NULL, interval_days INTEGER NOT NULL,
  anchor INTEGER NOT NULL, status TEXT NOT NULL DEFAULT 'active', is_manual INTEGER NOT NULL DEFAULT 0);''');
  }
  if (from < 3) {
    db.execute('ALTER TABLE budgets ADD COLUMN rollover INTEGER NOT NULL DEFAULT 0;');
    db.execute(_v3Tables);
  }
  if (from < 4) {
    // An account can stay visible but out of net worth (someone else's SIM, an old account).
    db.execute('ALTER TABLE accounts ADD COLUMN in_total INTEGER NOT NULL DEFAULT 1;');
  }
  if (from < 5) {
    // Deleting moves a transaction to the trash (time of deletion); -1 marks one emptied for good,
    // kept so the message it came from is never imported again.
    db.execute('ALTER TABLE transactions ADD COLUMN deleted_at INTEGER;');
  }
  if (from < 6) {
    // One payment shared between categories: "categoryId:amount;categoryId:amount".
    db.execute('ALTER TABLE transactions ADD COLUMN splits TEXT;');
  }
  if (from < 7) {
    // 1 = the parser was not sure; listed under "Check these" until the user confirms or edits it.
    db.execute('ALTER TABLE transactions ADD COLUMN review INTEGER NOT NULL DEFAULT 0;');
  }
  if (from < 8) {
    // Whose money an account holds: 'mine', 'joint', 'business' or 'other' (someone else's).
    db.execute("ALTER TABLE accounts ADD COLUMN whose TEXT NOT NULL DEFAULT 'mine';");
  }
  if (from < 9) {
    // Who chose the category: 0 Kise, 1 the person for this payee, 2 the person for this one only.
    db.execute('ALTER TABLE transactions ADD COLUMN filed INTEGER NOT NULL DEFAULT 0;');
  }
}
