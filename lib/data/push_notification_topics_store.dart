import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';
import 'package:sembast/sembast.dart';

class PushNotificationTopicsStore {
  PushNotificationTopicsStore._();

  static final instance = PushNotificationTopicsStore._();

  static const name = 'push_notification_topics';

  final _store = stringMapStoreFactory.store(name);

  Future<Database> get _db => AppDatabase.instance.database;

  Future<void> update(PushNotificationTopic topic) async {
    final db = await _db;
    return _store.record(topic.key).put(db, topic.toMap());
  }

  Future<void> updateAll(List<PushNotificationTopic> topics) async {
    final db = await _db;
    return db.transaction((txn) {
      for (final t in topics) {
        _store.record(t.key).put(txn, t.toMap());
      }
    });
  }

  Future<PushNotificationTopic> getByKey(String key) async {
    final db = await _db;
    final finder = Finder(filter: Filter.byKey(key));
    return _store
        .findFirst(db, finder: finder)
        .then((snapshot) => PushNotificationTopic.fromJson(snapshot.value));
  }

  Future<List<PushNotificationTopic>> getAll() async {
    final db = await _db;
    final recordShapshots = await _store.find(db);

    return recordShapshots
        .map((snapshot) => PushNotificationTopic.fromJson(snapshot.value))
        .toList();
  }

  Future<int> delete(PushNotificationTopic topic) async {
    final db = await _db;
    final finder = Finder(filter: Filter.byKey(topic.key));
    return _store.delete(db, finder: finder);
  }

  Future<int> deleteAll() async {
    final db = await _db;
    return _store.delete(db);
  }
}
