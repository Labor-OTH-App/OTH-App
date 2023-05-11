import 'dart:async';
import 'package:collection/collection.dart';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:sembast/sembast.dart';

class NearestRoomFinderStore {
  factory NearestRoomFinderStore() => _singleton;

  NearestRoomFinderStore._();

  static final instance = NearestRoomFinderStore._();
  static final _singleton = NearestRoomFinderStore._();

  static const name = 'nearest_rooms_store';

  final _roomFinderStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(Building freeRoomsItem) async {
    await _roomFinderStore.add(await _db, freeRoomsItem.toMap());
  }

  Future<void> update(Building freeRoomsItem) async {
    final db = await _db;
    await db.transaction((txn) async {
      await _roomFinderStore.delete(txn);
      await _roomFinderStore.add(txn, freeRoomsItem.toMap());
    });
  }

  Future<void> delete(Building freeRooms) async {
    final finder = Finder(filter: Filter.matches('Letter', freeRooms.letter));
    await _roomFinderStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _roomFinderStore.delete(await _db);
  }

  Future<Building> getAll() async {
    final recordSnapshots = (await _roomFinderStore.find(await _db))
        .map((e) => Building.fromJson(e.value))
        .toList();

    return recordSnapshots.firstOrNull;
  }
}
