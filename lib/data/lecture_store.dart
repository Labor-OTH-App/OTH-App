import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/timetable/lecture.dart';
import 'package:sembast/sembast.dart';

class LectureStore {
  static const NAME = "lecture_store";

  static final instance = LectureStore._();
  LectureStore._();

  final _lectureStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  factory LectureStore() => _singleton;
  static final _singleton = LectureStore._();


  Future insert(List<Lecture> lectures) async {
    for (Lecture lecture in lectures) {
      await _lectureStore.add(await _db, lecture.toMap());
    }
  }

  Future update(List<Lecture> lectures) async {
    Database db = await _db;
    await db.transaction((txn) async {
      await _lectureStore.delete(txn);

      for (Lecture lecture in lectures){
        await _lectureStore.add(txn, lecture.toMap());
      }
    });
  }

  Future delete(Lecture lecture) async {
    final finder = Finder(filter: Filter.matches('name', lecture.name));
    await _lectureStore.delete(
        await _db,
        finder: finder
    );
  }

  Future deleteAll() async {
    await _lectureStore.delete(await _db);
  }

  Future<List<Lecture>> getAll() async {
    final recordSnapshots = await _lectureStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final lecture = Lecture.fromJson(snapshot.value);
      return lecture;
    }).toList();
  }

  Future<Lecture> get(String lectureName) async {
    final finder = Finder(filter: Filter.matches('name', lectureName));
    final recordSnapshot = await _lectureStore.find(
        await _db,
        finder: finder
    );

    if(recordSnapshot.length > 0)
      return Lecture.fromJson(recordSnapshot.first.value);
    return null;
  }
}