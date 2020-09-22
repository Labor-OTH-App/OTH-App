import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:sembast/sembast.dart';

class JobMarketJobFilterStore {
  static const NAME = "job_market_job_filter_store";

  static final instance = JobMarketJobFilterStore._();
  JobMarketJobFilterStore._();

  final _jobFilterStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  factory JobMarketJobFilterStore() => _singleton;
  static final _singleton = JobMarketJobFilterStore._();


  Future insert(JobFilter jobFilter) async {
     await _jobFilterStore.add(await _db, jobFilter.toJson());
  }

  Future update(JobFilter jobFilter) async {
    Database db = await _db;
    await db.transaction((txn) async {
      await _jobFilterStore.delete(txn);

      await _jobFilterStore.add(txn, jobFilter.toJson());
    });
  }

  Future delete(JobFilter jobFilter) async {
    await _jobFilterStore.delete(await _db);
  }

  Future deleteAll() async {
    await _jobFilterStore.delete(await _db);
  }

  Future<List<JobFilter>> getAll() async {
    final recordSnapshots = await _jobFilterStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final jobFilter = JobFilter.fromJson(snapshot.value);
      return jobFilter;
    }).toList();
  }
}