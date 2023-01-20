import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/building.dart';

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
}
