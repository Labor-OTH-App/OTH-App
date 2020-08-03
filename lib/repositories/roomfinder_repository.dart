import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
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

  Future<List<FreeRooms>> getAll() async {
    List<FreeRooms> networkFreeRooms = await _roomFinderService.getAllFreeRooms();

    await _roomFinderStore.update(networkFreeRooms);
    return networkFreeRooms;
  }


  Future<Room> getRoom(String id) async {
    Room room = await _roomFinderService.getRoomsById(id);
    return room;
  }
}
