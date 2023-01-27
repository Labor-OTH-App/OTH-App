import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:sembast/sembast.dart';

class RoomFinderStore {
  factory RoomFinderStore() => _singleton;

  RoomFinderStore._();

  static final instance = RoomFinderStore._();
  static final _singleton = RoomFinderStore._();

  static const name = 'rooms_store';

  final _roomFinderStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  Future<void> insert(List<Building> freeRoomsItems) async {
    for (final freeRoom in freeRoomsItems) {
      await _roomFinderStore.add(await _db, freeRoom.toMap());
    }
  }

  Future<void> update(List<Building> freeRoomsItems) async {
    final db = await _db;
    await db.transaction((txn) async {
      await _roomFinderStore.delete(txn);

      for (final freeRooms in freeRoomsItems) {
        await _roomFinderStore.add(txn, freeRooms.toMap());
      }
    });
  }

  Future<void> delete(Building freeRooms) async {
    final finder = Finder(filter: Filter.matches('Letter', freeRooms.letter));
    await _roomFinderStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _roomFinderStore.delete(await _db);
  }

  Future<List<Building>> getAll() async {
    final recordSnapshots = await _roomFinderStore.find(await _db);

    return recordSnapshots
        .map((snapshot) => Building.fromJson(snapshot.value))
        .toList();
  }
}
