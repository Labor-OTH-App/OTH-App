import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
import 'package:sembast/sembast.dart';

class RoomStore {
  static const NAME = "rooms_store";

  static final instance = RoomStore._();
  RoomStore._();

  final _roomStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  factory RoomStore() => _singleton;
  static final _singleton = RoomStore._();


  Future insert(List<Room> rooms) async {
    for (Room room in rooms) {
      await _roomStore.add(await _db, room.toMap());
    }
  }

  Future update(List<Room> rooms) async {
    Database db = await _db;
    await db.transaction((txn) async {
      await _roomStore.delete(txn);

      for (Room room in rooms){
        await _roomStore.add(txn, room.toMap());
      }
    });
  }

  Future delete(Room room) async {
    final finder = Finder(filter: Filter.matches('identifier', room.identifier));
    await _roomStore.delete(
        await _db,
        finder: finder
    );
  }

  Future deleteAll() async {
    await _roomStore.delete(await _db);
  }

  Future<List<Room>> getAll() async {
    final recordSnapshots = await _roomStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final room = Room.fromJson(snapshot.value);
      return room;
    }).toList();
  }
}