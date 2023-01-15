import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:sembast/sembast.dart';

class JobMarketSelectedFilterStore {
  static const name = 'job_market_job_filter_store';

  static final instance = JobMarketSelectedFilterStore._();

  JobMarketSelectedFilterStore._();

  final _jobFilterStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  factory JobMarketSelectedFilterStore() => _singleton;
  static final _singleton = JobMarketSelectedFilterStore._();

  Future<void> insert(JobFilter jobFilter) async {
    await _jobFilterStore.add(await _db, jobFilter.toMap());
  }

  Future<void> update(JobFilter jobFilter) async {
    final Database db = await _db;
    await db.transaction((txn) async {
      await _jobFilterStore.delete(txn);

      await _jobFilterStore.add(txn, jobFilter.toMap());
    });
  }

  Future<void> delete(JobFilter jobFilter) async {
    await _jobFilterStore.delete(await _db);
  }

  Future<void> deleteAll() async {
    await _jobFilterStore.delete(await _db);
  }

  Future<List<JobFilter>> getAll() async {
    final recordSnapshots = await _jobFilterStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final jobFilter = JobFilter.fromMap(snapshot.value);
      return jobFilter;
    }).toList();
  }
}
