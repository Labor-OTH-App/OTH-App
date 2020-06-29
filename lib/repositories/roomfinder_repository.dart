import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/services/roomfinder_service.dart';

class RoomFinderRepository {
  RoomFinderStore _roomFinderStore;
  RoomFinderService _roomFinderService;

  RoomFinderRepository._() {
    _roomFinderStore = RoomFinderStore.instance;
    _roomFinderService = RoomFinderService();
  }

  static final RoomFinderRepository instance = RoomFinderRepository._();

  Future<List<Room>> getAll() async {
    List<Room> networkRooms = await _roomFinderService.getAllRooms();

    await _roomFinderStore.update(networkRooms);
    return networkRooms;
  }

  Future<Room> getRoom(String id) async {
    Room room = await _roomFinderService.getRoomsById(id);
    return room;
  }
}
