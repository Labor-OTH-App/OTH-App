import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/timetable/lecture.dart';
import 'package:sembast/sembast.dart';

class LectureStore {
  factory LectureStore() => _singleton;

  LectureStore._();

  static final instance = LectureStore._();
  static final _singleton = LectureStore._();

  static const name = 'lecture_store';

  final _lectureStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(List<Lecture> lectures) async {
    for (final lecture in lectures) {
      await _lectureStore.add(await _db, lecture.toMap());
    }
  }

  Future<void> update(List<Lecture> lectures) async {
    final db = await _db;
    await db.transaction((txn) async {
      await _lectureStore.delete(txn);

      for (final lecture in lectures) {
        await _lectureStore.add(txn, lecture.toMap());
      }
    });
  }

  Future<void> delete(Lecture lecture) async {
    final finder = Finder(filter: Filter.matches('name', lecture.name));
    await _lectureStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _lectureStore.delete(await _db);
  }

  Future<List<Lecture>> getAll() async {
    final recordSnapshots = await _lectureStore.find(await _db);

    return recordSnapshots
        .map((snapshot) => Lecture.fromJson(snapshot.value))
        .toList();
  }

  Future<Lecture> get(String lectureName) async {
    final finder = Finder(filter: Filter.matches('name', lectureName));
    final recordSnapshot = await _lectureStore.find(await _db, finder: finder);

    return (recordSnapshot.isNotEmpty)
        ? Lecture.fromJson(recordSnapshot.first.value)
        : null;
  }
}
