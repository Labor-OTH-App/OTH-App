import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:sembast/sembast.dart';

class RoomFinderStore {
  static const NAME = "rooms_store";

  static final instance = RoomFinderStore._();
  RoomFinderStore._();

  final _roomFinderStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  factory RoomFinderStore() => _singleton;
  static final _singleton = RoomFinderStore._();


  Future insert(List<Room> rooms) async {
    for (Room room in rooms) {
      await _roomFinderStore.add(await _db, room.toMap());
    }
  }

  Future update(List<Room> rooms) async {
    Database db = await _db;
    await db.transaction((txn) async {
      await _roomFinderStore.delete(txn);

      for (Room room in rooms){
        await _roomFinderStore.add(txn, room.toMap());
      }
    });
  }

  Future delete(Room room) async {
    final finder = Finder(filter: Filter.matches('roomName', room.roomName));
    await _roomFinderStore.delete(
        await _db,
        finder: finder
    );
  }

  Future deleteAll() async {
    await _roomFinderStore.delete(await _db);
  }

  Future<List<Room>> getAll() async {
    final recordSnapshots = await _roomFinderStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final room = Room.fromJson(snapshot.value);
      return room;
    }).toList();
  }
}