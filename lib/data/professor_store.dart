import 'dart:async';

import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/meta/professor.dart';
import 'package:sembast/sembast.dart';

class ProfessorStore {
  factory ProfessorStore() => _singleton;

  ProfessorStore._();

  static ProfessorStore get instance => _singleton;
  static final _singleton = ProfessorStore._();

  static const name = 'professor_store';

  final _professorStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(List<Professor> professors) async {
    for (final professor in professors) {
      await _professorStore.add(await _db, professor.toMap());
    }
  }

  Future<void> update(List<Professor> professors) async {
    final db = await _db;
    await db.transaction((txn) async {
      await _professorStore.delete(txn);

      for (final professor in professors) {
        await _professorStore.add(txn, professor.toMap());
      }
    });
  }

  Future<void> delete(Professor professor) async {
    final finder = Finder(filter: Filter.matches('id', professor.id));
    await _professorStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _professorStore.delete(await _db);
  }

  Future<List<Professor>> getAll() async {
    final recordSnapshots = await _professorStore.find(await _db);

    return recordSnapshots
        .map((snapshot) => Professor.fromJson(snapshot.value))
        .toList();
  }

  /// Retrieves professors by faculty
  Future<List<Professor>> getProfessorByFaculty(String faculty) async {
    final snapshots = await _professorStore.find(
      await _db,
      finder: Finder(
        filter: Filter.matches('faculty', faculty),
      ),
    );

    return snapshots.map((e) => Professor.fromJson(e.value)).toList();
  }

  /// Retrieves professor by id
  Future<Professor> getProfessorById(String id) async {
    final snapshots = await _professorStore.find(
      await _db,
      finder: Finder(
        filter: Filter.matches('id', id),
      ),
    );

    if (snapshots.length != 1) {
      return Professor();
    }

    return snapshots
        .map((e) => Professor.fromJson(e.value))
        .first;
  }
}
