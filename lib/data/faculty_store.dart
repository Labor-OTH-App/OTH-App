import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:sembast/sembast.dart';

class FacultyStore {
  static const name = 'faculties_store';

  static final instance = FacultyStore._();

  FacultyStore._();

  final _facultyStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  factory FacultyStore() => _singleton;
  static final _singleton = FacultyStore._();

  Future<void> insert(List<Faculty> faculties) async {
    for (final Faculty faculty in faculties) {
      await _facultyStore.add(await _db, faculty.toMap());
    }
  }

  Future<void> update(List<Faculty> faculties, {bool saveFeedSelection}) async {
    if (saveFeedSelection) {
      final List<Faculty> savedFaculties = await getAll();
      for (final Faculty faculty in savedFaculties) {
        final int index =
            faculties.indexWhere((f) => f.identifier == faculty.identifier);
        if (faculty.selectedInFeed) {
          faculties[index].selectedInFeed = true;
        }
        if (faculties[index].professors == null && faculty.professors != null) {
          faculties[index].professors = faculty.professors;
        }
        if (faculties[index].semesters == null && faculty.semesters != null) {
          faculties[index].semesters = faculty.semesters;
        }
      }
    }
    final Database db = await _db;
    await db.transaction((txn) async {
      await _facultyStore.delete(txn);

      for (final Faculty faculty in faculties) {
        await _facultyStore.add(txn, faculty.toMap());
      }
    });
  }

  Future<void> delete(Faculty faculty) async {
    final finder =
        Finder(filter: Filter.matches('identifier', faculty.identifier));
    await _facultyStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _facultyStore.delete(await _db);
  }

  Future<List<Faculty>> getAll() async {
    final recordSnapshots = await _facultyStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final faculty = Faculty.fromJson(snapshot.value);
      return faculty;
    }).toList();
  }
}
