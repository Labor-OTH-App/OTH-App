import 'package:oth_app/data/nearestroomfinder_store.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/services/nearest_roomfinder_service.dart';

class NearestRoomFinderRepository {
  NearestRoomFinderStore _nearestRoomFinderStore;
  NearestRoomFinderService _nearestRoomFinderService;

  NearestRoomFinderRepository._() {
    _nearestRoomFinderStore = NearestRoomFinderStore.instance;
    _nearestRoomFinderService = NearestRoomFinderService();
  }

  static final NearestRoomFinderRepository instance =
      NearestRoomFinderRepository._();

  Future<Building> getNearestFreeRooms(
      double latitude, double longitude, int floor, int numRooms) async {
    Building nearestFreeRooms =
        await NearestRoomFinderService().getNearestFreeRooms(
            //date: date,
            //roomTime: roomTime,
            //buildingLetter: buildingLetter,
            //equipment: equipment,
            //roomTypes: roomTypes
            latitude: latitude,
            longitude: longitude,
            numberOfRooms: numRooms,
            floor: floor);
    return nearestFreeRooms;
  }
}
