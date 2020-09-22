import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/data/job_market/job_market_favorite_jobs_store.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:sembast/sembast.dart';

class JobMarketStore {
  static const NAME = "job_market_store";

  static final instance = JobMarketStore._();

  JobMarketStore._();

  final _jobStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  factory JobMarketStore() => _singleton;
  static final _singleton = JobMarketStore._();


  Future insert(List<JobItem> jobItems) async {
    for (JobItem jobItem in jobItems) {
      await _jobStore.add(await _db, jobItem.toMap());
    }
  }

  Future update(List<JobItem> jobItems) async {
    Database db = await _db;
    await db.transaction((txn) async {
      await _jobStore.delete(txn);

      for (JobItem jobItem in jobItems){
        await _jobStore.add(txn, jobItem.toMap());
      }
    });
  }

  Future delete(JobItem jobItem) async {
    final finder = Finder(filter: Filter.matches('url', jobItem.url));
    await _jobStore.delete(
        await _db,
        finder: finder
    );
  }

  Future deleteAll() async {
    await _jobStore.delete(await _db);
  }

  Future<List<JobItem>> getAll() async {
    final recordSnapshots = await _jobStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final jobItem = JobItem.fromJson(snapshot.value);
      return jobItem;
    }).toList();
  }
}