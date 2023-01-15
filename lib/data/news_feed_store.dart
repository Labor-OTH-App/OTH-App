import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:sembast/sembast.dart';

class NewsFeedStore {
  static const name = 'news_feed_store';

  static final instance = NewsFeedStore._();

  NewsFeedStore._();

  final _feedStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  factory NewsFeedStore() => _singleton;
  static final _singleton = NewsFeedStore._();

  Future<void> insert(List<FeedItem> feedItems) async {
    for (final FeedItem feedItem in feedItems) {
      await _feedStore.add(await _db, feedItem.toMap());
    }
  }

  Future<void> update(List<FeedItem> feedItems) async {
    final Database db = await _db;
    await db.transaction((txn) async {
      await _feedStore.delete(txn);

      for (final FeedItem feedItem in feedItems) {
        await _feedStore.add(txn, feedItem.toMap());
      }
    });
  }

  Future<void> delete(FeedItem feedItem) async {
    final finder = Finder(filter: Filter.matches('link', feedItem.link));
    await _feedStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _feedStore.delete(await _db);
  }

  Future<List<FeedItem>> getAll() async {
    final recordSnapshots = await _feedStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final feedItem = FeedItem.fromJson(snapshot.value);
      return feedItem;
    }).toList();
  }
}
