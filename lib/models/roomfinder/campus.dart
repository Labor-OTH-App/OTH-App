import 'dart:math';

import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/room.dart';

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
  List<Room> getNearestRooms(
      double latitude, double longitude, int floor, int numRooms) {
    try {
      return getNearestBuilding(latitude, longitude)
          .getNearestRooms(latitude, longitude, floor, numRooms);
    } catch (e) {
      AppLogger.e('No nearest room could be calculated!');
      return [];
    }
  }

  Building getNearestBuilding(double latitude, double longitude) {
    // max value for int
    double min = (pow(2, 53) - 1).toDouble();
    int index = -1;

    // calculate distance to each building from given location
    for (int i = 0; i < _buildings.length; i++) {
      double _currentDistanceScore =
          _buildings[i].getDistanceScoreToBuilding(latitude, longitude);
      if (_currentDistanceScore < min) {
        min = _currentDistanceScore;
        index = i;
      }
    }

    // happens when no building has all location params set
    if (index == -1) return null;

    return _buildings[index];
  }
}
