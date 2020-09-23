import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:sembast/sembast.dart';

class JobMarketFavoriteJobsStore {
  static const NAME = "job_market_favorite_job_store";

  static final instance = JobMarketFavoriteJobsStore._();
  JobMarketFavoriteJobsStore._();

  final _favoriteJobStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  factory JobMarketFavoriteJobsStore() => _singleton;
  static final _singleton = JobMarketFavoriteJobsStore._();


  Future insert(List<JobItem> favoriteJobItems) async {
    for (JobItem jobItem in favoriteJobItems) {
      await _favoriteJobStore.add(await _db, jobItem.toMap());
    }
  }

  Future update(List<JobItem> favoriteJobItems) async {
    Database db = await _db;
    await db.transaction((txn) async {
      await _favoriteJobStore.delete(txn);

      for (JobItem jobItem in favoriteJobItems){
        await _favoriteJobStore.add(txn, jobItem.toMap());
      }
    });
  }

  Future delete(JobItem favoriteJobItem) async {
    final finder = Finder(filter: Filter.matches('url', favoriteJobItem.url));
    await _favoriteJobStore.delete(
        await _db,
        finder: finder
    );
  }

  Future deleteAll() async {
    await _favoriteJobStore.delete(await _db);
  }

  Future<List<JobItem>> getAll() async {
    final recordSnapshots = await _favoriteJobStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final jobItem = JobItem.fromJson(snapshot.value);
      return jobItem;
    }).toList();
  }

  Future updateFavoriteJob(JobItem favoriteJobItem) async {
    final finder = Finder(filter: Filter.matches('id', favoriteJobItem.id.toString()));
    await _favoriteJobStore.update(
        await _db,
        favoriteJobItem.toMap(),
        finder: finder
    );
  }
}