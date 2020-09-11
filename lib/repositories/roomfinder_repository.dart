import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/models/roomfinder/building.dart';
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

  Future<List<Building>> getBuildings({DateTime date, String start : '', String end: '', String buildingLetter: '',  List<String> equipment, List<String> roomType}) async {
    List<Building> networkFreeRooms = await _roomFinderService.getAllBuildings(date: date, start: start, end: end, buildingLetter: buildingLetter, equipment: equipment, roomType: roomType);

    await _roomFinderStore.update(networkFreeRooms);
    return networkFreeRooms;
  }


  Future<Room> getRoom(String id) async {
    Room room = await _roomFinderService.getRoomsById(id);
    return room;
  }
}
