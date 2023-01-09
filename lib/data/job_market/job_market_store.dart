import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:sembast/sembast.dart';

class JobMarketStore {

  factory JobMarketStore() => _singleton;

  JobMarketStore._();
  static const name = 'job_market_store';

  static final instance = JobMarketStore._();

  final _jobStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => await AppDatabase.instance.database;
  static final _singleton = JobMarketStore._();

  Future insert(List<JobItem> jobItems) async {
    for (final JobItem jobItem in jobItems) {
      await _jobStore.add(await _db, jobItem.toMap());
    }
  }

  Future update(List<JobItem> jobItems) async {
    final Database db = await _db;
    await db.transaction((txn) async {
      await _jobStore.delete(txn);

      for (final JobItem jobItem in jobItems) {
        await _jobStore.add(txn, jobItem.toMap());
      }
    });
  }

  Future delete(JobItem jobItem) async {
    final finder = Finder(filter: Filter.matches('url', jobItem.url));
    await _jobStore.delete(await _db, finder: finder);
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
