import 'package:oth_app/models/roomfinder/building.dart';

class Campus {
  factory Campus() => _campus;

  Campus._();

  static final _campus = Campus._();

  List<Building> _buildings;

  void initCampus(List<Building> buildings) {
    _buildings = [...buildings];
  }

  void addBuilding(Building building) {
    _buildings.add(building);
  }
}
