import 'package:oth_app/data/nearestroomfinder_store.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/services/nearest_roomfinder_service.dart';

class NearestRoomFinderRepository {
  NearestRoomFinderRepository._() {
    _nearestRoomFinderStore = NearestRoomFinderStore.instance;
    _nearestRoomFinderService = NearestRoomFinderService();
  }

  static final NearestRoomFinderRepository instance =
      NearestRoomFinderRepository._();

  NearestRoomFinderStore _nearestRoomFinderStore;
  NearestRoomFinderService _nearestRoomFinderService;

  Future<Building> getNearestFreeRooms({
    double latitude,
    double longitude,
    int floor,
    int numRooms,
  }) async {
    final nearestFreeRooms =
        await _nearestRoomFinderService.getNearestFreeRooms(
      latitude: latitude,
      longitude: longitude,
      numberOfRooms: numRooms,
      floor: floor,
    );

    await _nearestRoomFinderStore.update(nearestFreeRooms);
    return nearestFreeRooms;
  }
}
