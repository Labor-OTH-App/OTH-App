import 'dart:async';

import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:sembast/sembast.dart';

class SubjectStore {
  factory SubjectStore() => _singleton;

  SubjectStore._();

  static SubjectStore get instance => _singleton;
  static final _singleton = SubjectStore._();

  static const name = 'subject_store';

  final _subjectStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(List<Subject> subjects) async {
    for (final subject in subjects) {
      await _subjectStore.add(await _db, subject.toMap());
    }
  }

  Future<void> update(List<Subject> subjects) async {
    final db = await _db;
    await db.transaction((txn) async {
      await _subjectStore.delete(txn);

      for (final subject in subjects) {
        await _subjectStore.add(txn, subject.toMap());
      }
    });
  }

  Future<void> delete(Subject subject) async {
    final finder = Finder(filter: Filter.matches('id', subject.id));
    await _subjectStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _subjectStore.delete(await _db);
  }

  Future<List<Subject>> getAll() async {
    final recordSnapshots = await _subjectStore.find(await _db);

    return recordSnapshots
        .map((snapshot) => Subject.fromJson(snapshot.value))
        .toList();
  }

  /// Retrieves subjects by faculty
  Future<List<Subject>> getSubjectsByFaculty(String faculty) async {
    final snapshots = await _subjectStore.find(
      await _db,
      finder: Finder(
        filter: Filter.matches('faculty', faculty),
      ),
    );

    return snapshots.map((e) => Subject.fromJson(e.value)).toList();
  }

  /// Retrieves subject by id
  Future<Subject> getSubjectById(String id) async {
    final snapshots = await _subjectStore.find(
      await _db,
      finder: Finder(
        filter: Filter.matches('id', id),
      ),
    );

    if (snapshots.length != 1) {
      return Subject();
    }

    return snapshots.map((e) => Subject.fromJson(e.value)).first;
  }
}
