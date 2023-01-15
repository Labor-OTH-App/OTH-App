import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:sembast/sembast.dart';

class JobMarketFavoriteJobsStore {
  static const name = 'job_market_favorite_job_store';

  static final instance = JobMarketFavoriteJobsStore._();

  JobMarketFavoriteJobsStore._();

  final _favoriteJobStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  factory JobMarketFavoriteJobsStore() => _singleton;
  static final _singleton = JobMarketFavoriteJobsStore._();

  Future<void> insert(List<JobItem> favoriteJobItems) async {
    for (final JobItem jobItem in favoriteJobItems) {
      await _favoriteJobStore.add(await _db, jobItem.toMap());
    }
  }

  Future<void> update(List<JobItem> favoriteJobItems) async {
    final Database db = await _db;
    await db.transaction((txn) async {
      await _favoriteJobStore.delete(txn);

      for (final JobItem jobItem in favoriteJobItems) {
        await _favoriteJobStore.add(txn, jobItem.toMap());
      }
    });
  }

  Future<void> delete(JobItem favoriteJobItem) async {
    final finder = Finder(filter: Filter.matches('url', favoriteJobItem.url));
    await _favoriteJobStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _favoriteJobStore.delete(await _db);
  }

  Future<List<JobItem>> getAll() async {
    final recordSnapshots = await _favoriteJobStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final jobItem = JobItem.fromJson(snapshot.value);
      return jobItem;
    }).toList();
  }

  Future<void> updateFavoriteJob(JobItem favoriteJobItem) async {
    final finder =
        Finder(filter: Filter.matches('id', favoriteJobItem.id.toString()));
    await _favoriteJobStore.update(
      await _db,
      favoriteJobItem.toMap(),
      finder: finder,
    );
  }
}
