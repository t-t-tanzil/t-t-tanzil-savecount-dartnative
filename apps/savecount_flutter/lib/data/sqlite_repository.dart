import 'package:path/path.dart' as p;
import 'package:savecount_core/savecount_core.dart';
import 'package:sqflite/sqflite.dart';

import 'store.dart';

/// [SubscriptionRepository] on sqflite, plus a key/value table for the two
/// settings. Same schema as the DartNative app's.
final class SqliteRepository implements SubscriptionRepository, SettingsStore {
  SqliteRepository._(this._db);

  final Database _db;

  static Future<SqliteRepository> open() async {
    final db = await openDatabase(
      p.join(await getDatabasesPath(), 'savecount.db'),
      version: 1,
      onCreate: (db, _) async {
        await db.execute(Subscription.createTableSql);
        await db.execute(
          'CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
      },
    );
    return SqliteRepository._(db);
  }

  @override
  Future<List<Subscription>> all() async {
    final rows = await _db.rawQuery('SELECT * FROM subscriptions');
    return [for (final r in rows) Subscription.fromRow(r)];
  }

  @override
  Future<Subscription?> get(String id) async {
    final rows = await _db.rawQuery('SELECT * FROM subscriptions WHERE id = ?', [id]);
    return rows.isEmpty ? null : Subscription.fromRow(rows.first);
  }

  @override
  Future<void> upsert(Subscription s) =>
      _db.insert('subscriptions', s.toRow(), conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> upsertAll(List<Subscription> subs) async {
    final batch = _db.batch();
    for (final s in subs) {
      batch.insert('subscriptions', s.toRow(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> delete(String id) =>
      _db.rawDelete('DELETE FROM subscriptions WHERE id = ?', [id]);

  @override
  Future<void> clear() => _db.rawDelete('DELETE FROM subscriptions');

  @override
  Future<String?> setting(String key) async {
    final rows = await _db.rawQuery('SELECT value FROM settings WHERE key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  @override
  Future<void> setSetting(String key, String value) => _db.insert(
        'settings',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
}
