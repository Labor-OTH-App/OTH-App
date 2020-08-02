import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
import 'package:sembast/sembast.dart';

class RoomFinderStore {
  static const NAME = "rooms_store";

  static final instance = RoomFinderStore._();
  RoomFinderStore._();

  final _roomFinderStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  factory RoomFinderStore() => _singleton;
  static final _singleton = RoomFinderStore._();


  Future insert(List<FreeRooms> freeRoomsItems) async {
    for (FreeRooms freeRoom in freeRoomsItems) {
      await _roomFinderStore.add(await _db, freeRoom.toMap());
    }
  }

  Future update(List<FreeRooms> freeRoomsItems) async {
    Database db = await _db;
    await db.transaction((txn) async {
      await _roomFinderStore.delete(txn);

      for (FreeRooms freeRooms in freeRoomsItems){
        await _roomFinderStore.add(txn, freeRooms.toMap());
      }
    });
  }

  Future delete(FreeRooms freeRooms) async {
    final finder = Finder(filter: Filter.matches('Letter', freeRooms.letter));
    await _roomFinderStore.delete(
        await _db,
        finder: finder
    );
  }

  Future deleteAll() async {
    await _roomFinderStore.delete(await _db);
  }

  Future<List<FreeRooms>> getAll() async {
    final recordSnapshots = await _roomFinderStore.find(await _db);
    return recordSnapshots.map((snapshot) {
      final freeRooms = FreeRooms.fromJson(snapshot.value);
      return freeRooms;
    }).toList();
  }
}