import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/university_room/university_room.dart';
import 'package:sembast/sembast.dart';

class RoomStore {
  static const name = 'room_store';

  static final instance = RoomStore._();

  RoomStore._();

  final _roomStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  factory RoomStore() => _singleton;
  static final _singleton = RoomStore._();

  Future<void> insert(List<UniversityRoom> rooms) async {
    for (final UniversityRoom room in rooms) {
      await _roomStore.add(await _db, room.toMap());
    }
  }

  Future<void> update(List<UniversityRoom> rooms) async {
    final Database db = await _db;
    await db.transaction((txn) async {
      await _roomStore.delete(txn);

      for (final UniversityRoom room in rooms) {
        await _roomStore.add(txn, room.toMap());
      }
    });
  }

  Future<void> delete(UniversityRoom room) async {
    final finder = Finder(filter: Filter.matches('id', room.id));
    await _roomStore.delete(await _db, finder: finder);
  }

  Future<void> deleteAll() async {
    await _roomStore.delete(await _db);
  }

  Future<List<UniversityRoom>> getAll() async {
    final recordSnapshots = await _roomStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final room = UniversityRoom.fromJson(snapshot.value);
      return room;
    }).toList();
  }

  Future<UniversityRoom> get(String roomId) async {
    final finder = Finder(filter: Filter.matches('id', roomId));
    final recordSnapshot = await _roomStore.find(await _db, finder: finder);

    if (recordSnapshot.isNotEmpty) {
      return UniversityRoom.fromJson(recordSnapshot.first.value);
    }
    return null;
  }
}
