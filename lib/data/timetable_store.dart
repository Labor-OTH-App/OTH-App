import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:sembast/sembast.dart';

class TimetableStore {
  static const name = 'timetable_store';

  static final instance = TimetableStore._();

  TimetableStore._();

  final _timetableStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  factory TimetableStore() => _singleton;
  static final _singleton = TimetableStore._();

  Future<void> insert(List<Subject> subjects) async {
    for (final Subject subject in subjects) {
      await _timetableStore.add(await _db, subject.toMap());
    }
  }

  Future<void> update(Subject subject) async {
    final List<Subject> storedSubjects = await getAll();
    if (storedSubjects.any((element) => element.id == subject.id)) {
      final int index =
          storedSubjects.indexWhere((element) => element.id == subject.id);
      storedSubjects[index] = subject;
    } else {
      storedSubjects.add(subject);
    }
    final Database db = await _db;
    await db.transaction((txn) async {
      await _timetableStore.delete(txn);

      for (final Subject s in storedSubjects) {
        await _timetableStore.add(txn, s.toMap());
      }
    });
  }

  Future<void> delete(Subject subject) async {
    final finder = Finder(filter: Filter.matches('id', subject.id));
    await _timetableStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _timetableStore.delete(await _db);
  }

  Future<List<Subject>> getAll() async {
    final recordSnapshots = await _timetableStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final subject = Subject.fromJson(snapshot.value);
      return subject;
    }).toList();
  }

  Future<Subject> get(String subjectId) async {
    final finder = Finder(filter: Filter.matches('id', subjectId));
    final recordSnapshot =
        await _timetableStore.find(await _db, finder: finder);

    if (recordSnapshot.isNotEmpty) {
      return Subject.fromJson(recordSnapshot.first.value);
    }
    return null;
  }
}
