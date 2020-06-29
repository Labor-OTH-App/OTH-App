import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
import 'package:sembast/sembast.dart';

class FacultyStore {
  static const NAME = "faculties_store";

  static final instance = FacultyStore._();
  FacultyStore._();

  final _facultyStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  factory FacultyStore() => _singleton;
  static final _singleton = FacultyStore._();


  Future insert(List<Room> faculties) async {
    for (Room faculty in faculties) {
      await _facultyStore.add(await _db, faculty.toMap());
    }
  }

  Future update(List<Room> faculties, {bool saveFeedSelection}) async {
    if(saveFeedSelection) {
      List<Room> savedFaculties = await getAll();
      for (Room faculty in savedFaculties) {
        if (faculty.selectedInFeed) {
          int index = faculties.indexWhere((f) =>
          f.identifier == faculty.identifier);
          faculties[index].selectedInFeed = true;
        }
      }
    }
    Database db = await _db;
    await db.transaction((txn) async {
      await _facultyStore.delete(txn);

      for (Room faculty in faculties){
        await _facultyStore.add(txn, faculty.toMap());
      }
    });
  }

  Future delete(Room faculty) async {
    final finder = Finder(filter: Filter.matches('identifier', faculty.identifier));
    await _facultyStore.delete(
        await _db,
        finder: finder
    );
  }

  Future deleteAll() async {
    await _facultyStore.delete(await _db);
  }

  Future<List<Room>> getAll() async {
    final recordSnapshots = await _facultyStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final faculty = Room.fromJson(snapshot.value);
      return faculty;
    }).toList();
  }
}