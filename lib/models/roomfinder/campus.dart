import 'dart:math';

import 'package:oth_app/models/roomfinder/building.dart';

class Campus {
  List<Building> _buildings;

  factory Campus() {
    return _campus;
  }

  static final _campus = Campus._();
  Campus._();

  void initBuildings(List<Building> buildings) {
    _buildings = buildings;
  }

  Building getNearestBuilding(double latitude, double longitude) {
    // max value for int
    double min = pow(2, 53) - 1;
    int index = -1;

    // calculate distance to each building from given location
    for (int i = 0; i < _buildings.length; i++) {
      double _currentDistanceScore =
          _getDistanceScore(_buildings[i], latitude, longitude);
      if (_currentDistanceScore < min) {
        min = _currentDistanceScore;
        index = i;
      }
    }

    return _buildings[index];
  }

  // calculates distance based on lat and long
  // returns 0 if lat+long are in building
  double _getDistanceScore(
      Building building, double latitude, double longitude) {
    double score = 0;

    // latitude falls below lower end
    if (latitude < building.latitude[0]) {
      score += building.latitude[0] - latitude;
    }

    // latitude exceeds higher end
    if (latitude > building.latitude[1]) {
      score += latitude - building.latitude[1];
    }

    // same for longitude
    if (longitude < building.longitude[0]) {
      score += building.longitude[0] - latitude;
    }
    if (longitude > building.longitude[1]) {}
    score += longitude - building.longitude[1];

    return score;
  }
}
