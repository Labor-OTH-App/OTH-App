import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:sembast/sembast.dart';

class RoomFinderStore {

  factory RoomFinderStore() => _singleton;

  RoomFinderStore._();
  static const name = 'rooms_store';

  static final instance = RoomFinderStore._();

  final _roomFinderStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => await AppDatabase.instance.database;
  static final _singleton = RoomFinderStore._();

  Future insert(List<Building> freeRoomsItems) async {
    for (final Building freeRoom in freeRoomsItems) {
      await _roomFinderStore.add(await _db, freeRoom.toMap());
    }
  }

  Future update(List<Building> freeRoomsItems) async {
    final Database db = await _db;
    await db.transaction((txn) async {
      await _roomFinderStore.delete(txn);

      for (final Building freeRooms in freeRoomsItems) {
        await _roomFinderStore.add(txn, freeRooms.toMap());
      }
    });
  }

  Future delete(Building freeRooms) async {
    final finder = Finder(filter: Filter.matches('Letter', freeRooms.letter));
    await _roomFinderStore.delete(await _db, finder: finder);
  }

  Future deleteAll() async {
    await _roomFinderStore.delete(await _db);
  }

  Future<List<Building>> getAll() async {
    final recordSnapshots = await _roomFinderStore.find(await _db);
    return recordSnapshots.map((snapshot) {
      final freeRooms = Building.fromJson(snapshot.value);
      return freeRooms;
    }).toList();
  }
}
