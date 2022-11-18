import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:sembast/sembast.dart';

class NearestRoomFinderStore {
  static const NAME = "nearest_rooms_store";

  static final instance = NearestRoomFinderStore._();

  NearestRoomFinderStore._();

  final _roomFinderStore = intMapStoreFactory.store(NAME);

  Future<Database> get _db async => await AppDatabase.instance.database;

  factory NearestRoomFinderStore() => _singleton;
  static final _singleton = NearestRoomFinderStore._();

  Future insert(Building freeRoomsItem) async {
    await _roomFinderStore.add(await _db, freeRoomsItem.toMap());
  }

  Future update(Building freeRoomsItem) async {
    Database db = await _db;
    await db.transaction((txn) async {
      await _roomFinderStore.delete(txn);
      await _roomFinderStore.add(txn, freeRoomsItem.toMap());
    });
  }

  Future delete(Building freeRooms) async {
    final finder = Finder(filter: Filter.matches('Letter', freeRooms.letter));
    await _roomFinderStore.delete(await _db, finder: finder);
  }

  Future deleteAll() async {
    await _roomFinderStore.delete(await _db);
  }

  Future<Building> getAll() async {
    final recordSnapshots = await _roomFinderStore.find(await _db);
    return recordSnapshots.map((snapshot) {
      final freeRooms = Building.fromJson(snapshot.value);
      return freeRooms;
    }).toList()[0];
  }
}
