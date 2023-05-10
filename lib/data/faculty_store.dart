import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:sembast/sembast.dart';

class FacultyStore {
  factory FacultyStore() => _singleton;

  FacultyStore._();

  static final instance = FacultyStore._();
  static final _singleton = FacultyStore._();

  static const name = 'faculties_store';

  final _facultyStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(List<Faculty> faculties) async {
    for (final faculty in faculties) {
      await _facultyStore.add(await _db, faculty.toMap());
    }
  }

  Future<void> update(List<Faculty> faculties, {bool saveFeedSelection}) async {
    final savedFaculties = await getAll();
    for (final faculty in savedFaculties) {
      final index =
          faculties.indexWhere((fac) => fac.identifier == faculty.identifier);

      if (index > -1) {
        // Update selectedinFeed
        if (saveFeedSelection && faculty.selectedInFeed) {
          faculties[index].selectedInFeed = true;
        }

        // Update professors
        if (faculties[index].professors == null && faculty.professors != null) {
          faculties[index].professors = faculty.professors;
        }

        // Update semesters
        if (faculties[index].semesters == null && faculty.semesters != null) {
          faculties[index].semesters = faculty.semesters;
        }
      }
    }

    final db = await _db;
    await db.transaction((txn) async {
      await _facultyStore.delete(txn);

      for (final faculty in faculties) {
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
    final snapshot = await _facultyStore.find(await _db);

    return snapshot.map((e) => Faculty.fromJson(e.value)).toList();
  }

  /// Retrieves faculty by identifier
  Future<Faculty> getFacultyByIdentifier(String identifier) async {
    final snapshot = await _facultyStore.find(
      await _db,
      finder: Finder(
        filter: Filter.matches('identifier', identifier),
      ),
    );

    if (snapshot.length != 1) {
      return Faculty();
    }

    return snapshot.map((e) => Faculty.fromJson(e.value)).first;
  }
}
