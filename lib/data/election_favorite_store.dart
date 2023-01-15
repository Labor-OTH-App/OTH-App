import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:sembast/sembast.dart';

class ElectionFavoriteStore {
  static final instance = ElectionFavoriteStore._();

  static const name = 'election_favorite_store';

  ElectionFavoriteStore._();

  final _favoriteCandidateStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  factory ElectionFavoriteStore() => _singleton;
  static final _singleton = ElectionFavoriteStore._();

  Future<void> insert(List<Candidate> favoriteCandidates) async {
    for (final Candidate candidate in favoriteCandidates) {
      await _favoriteCandidateStore.add(await _db, candidate.toMap());
    }
  }

  Future<void> update(List<Candidate> favoriteCandidates) async {
    final Database db = await _db;
    await db.transaction((txn) async {
      await _favoriteCandidateStore.delete(txn);

      for (final Candidate candidate in favoriteCandidates) {
        await _favoriteCandidateStore.add(txn, candidate.toMap());
      }
    });
  }

  Future<void> delete(Candidate favoriteCandidate) async {
    final finder =
        Finder(filter: Filter.matches('id', favoriteCandidate.id.toString()));
    await _favoriteCandidateStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _favoriteCandidateStore.delete(await _db);
  }

  Future<List<Candidate>> getAll() async {
    final recordSnapshots = await _favoriteCandidateStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final candidate = Candidate.fromJson(snapshot.value);
      return candidate;
    }).toList();
  }

  Future<void> updateFavoriteCandidate(Candidate favoriteCandidate) async {
    final finder =
        Finder(filter: Filter.matches('id', favoriteCandidate.id.toString()));
    await _favoriteCandidateStore.update(
      await _db,
      favoriteCandidate.toMap(),
      finder: finder,
    );
  }
}
