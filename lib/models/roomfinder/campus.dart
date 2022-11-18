import 'dart:math';

import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/services/nearest_roomfinder_service.dart';

class Campus {
  List<Building> _buildings;

  factory Campus() {
    return _campus;
  }

  static final _campus = Campus._();
  Campus._();

  void initCampus(List<Building> buildings) {
    _buildings = buildings;
  }

  void addBuilding(Building building) {
    _buildings.add(building);
  }

  // returns n nearest rooms in nearest building
  // only return rooms in same building
  Future<Building> getNearestFreeRooms(
      double latitude, double longitude, int floor, int numRooms) async {
    try {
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
    } catch (e) {
      AppLogger.e('No nearest room could be calculated!');
      return null;
    }
  }
}
