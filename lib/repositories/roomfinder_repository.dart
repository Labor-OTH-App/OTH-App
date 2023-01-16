import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/roomfinder_data.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/services/base_service.dart';
import 'package:oth_app/services/roomfinder_service.dart';

class RoomFinderRepository {
  RoomFinderStore _roomFinderStore;
  RoomFinderService _roomFinderService;
  final BaseService _baseService = BaseService();

  RoomFinderRepository._() {
    _roomFinderStore = RoomFinderStore.instance;
    _roomFinderService = RoomFinderService();
  }

  static final RoomFinderRepository instance = RoomFinderRepository._();

  Future<List<Building>> getBuildings({
    DateTime date,
    RoomTime roomTime,
    String buildingLetter,
    List<Equipment> equipment,
    List<String> roomTypes,
  }) async {
    final List<Building> networkFreeRooms =
        await _roomFinderService.getAllBuildings(
      date: date,
      roomTime: roomTime,
      buildingLetter: buildingLetter,
      equipment: equipment,
      roomTypes: roomTypes,
    );

    await _roomFinderStore.update(networkFreeRooms);
    return networkFreeRooms;
  }

  Future<RoomfinderData> getRoomFinderMetaData() async {
    final response = await _baseService.get(APIConfig.universityPath);
    return RoomfinderData.fromJSON(response.data);
  }
}
