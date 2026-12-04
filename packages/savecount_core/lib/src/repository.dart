import 'subscription.dart';

/// Storage contract. The DartNative app implements it on
/// dartnative_sqlite, the Flutter app on sqflite, with the same table
/// ([Subscription.createTableSql]).
abstract interface class SubscriptionRepository {
  Future<List<Subscription>> all();
  Future<Subscription?> get(String id);
  Future<void> upsert(Subscription s);
  Future<void> upsertAll(List<Subscription> subs);
  Future<void> delete(String id);
  Future<void> clear();
}

/// For tests and for running the UI without a database.
final class InMemoryRepository implements SubscriptionRepository {
  final Map<String, Subscription> _rows = {};

  @override
  Future<List<Subscription>> all() async => _rows.values.toList();

  @override
  Future<Subscription?> get(String id) async => _rows[id];

  @override
  Future<void> upsert(Subscription s) async => _rows[s.id] = s;

  @override
  Future<void> upsertAll(List<Subscription> subs) async {
    for (final s in subs) {
      _rows[s.id] = s;
    }
  }

  @override
  Future<void> delete(String id) async => _rows.remove(id);

  @override
  Future<void> clear() async => _rows.clear();
}
