import 'dart:async';

import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/meta/semester.dart';
import 'package:sembast/sembast.dart';

class SemesterStore {
  factory SemesterStore() => _singleton;

  SemesterStore._();

  static SemesterStore get instance => _singleton;
  static final _singleton = SemesterStore._();

  static const name = 'semester_store';

  final _semesterStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(List<Semester> semesters) async {
    for (final semester in semesters) {
      await _semesterStore.add(await _db, semester.toMap());
    }
  }

  Future<void> update(List<Semester> semesters) async {
    final db = await _db;
    await db.transaction((txn) async {
      await _semesterStore.delete(txn);

      for (final semester in semesters) {
        await _semesterStore.add(txn, semester.toMap());
      }
    });
  }

  Future<void> delete(Semester semester) async {
    final finder = Finder(filter: Filter.matches('id', semester.id));
    await _semesterStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _semesterStore.delete(await _db);
  }

  Future<List<Semester>> getAll() async {
    final recordSnapshots = await _semesterStore.find(await _db);

    return recordSnapshots
        .map((snapshot) => Semester.fromJson(snapshot.value))
        .toList();
  }

  /// Retrieves semesters by faculty
  Future<List<Semester>> getSemesterByFaculty(String faculty) async {
    final snapshots = await _semesterStore.find(
      await _db,
      finder: Finder(
        filter: Filter.matches('faculty', faculty),
      ),
    );

    return snapshots.map((e) => Semester.fromJson(e.value)).toList();
  }

  /// Retrieves semester by id
  Future<Semester> getSemesterById(String id) async {
    final snapshots = await _semesterStore.find(
      await _db,
      finder: Finder(
        filter: Filter.matches('id', id),
      ),
    );

    if (snapshots.length != 1) {
      return Semester();
    }

    return snapshots.map((e) => Semester.fromJson(e.value)).first;
  }
}
