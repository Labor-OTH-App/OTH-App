import 'package:oth_app/models/roomfinder/plan.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class Building {
  Building(
    this._faculties,
    this._letter,
    this._rooms,
    this._plans,
    this._latitude,
    this._longitude,
  );

  Building.fromJson(Map<String, dynamic> data) {
    _faculties = List<String>.from(data['faculties']);
    _letter = data['letter'];
    _rooms = List<dynamic>.of(data['rooms'])
        .map<Room>((room) => Room.fromJson(room))
        .toList();
    _plans = List<dynamic>.of(data['plans'])
        .map<Plan>((plan) => Plan.fromJson(plan))
        .toList();
    _latitude = data['latitude'];
    _longitude = data['longitude'];
  }

  String get letter => _letter;
  String _letter;

  List<String> get faculties => _faculties;
  List<String> _faculties;

  List<Room> get rooms => _rooms;
  List<Room> _rooms;

  List<Plan> get plans => _plans;
  List<Plan> _plans;

  double get latitude => _latitude;
  double _latitude;

  double get longitude => _longitude;
  double _longitude;

  Map<String, dynamic> toMap() => {
        'faculties': _faculties,
        'letter': _letter,
        'plans': _plans.map((plan) => plan.toMap()).toList(),
        'rooms': _rooms.map((room) => room.toMap()).toList(),
        'latitude': _latitude,
        'longitude': _longitude
      };

  // returns all floors of building, e.g. [-1, 0, 1]
  List<int> getFloors() {
    final numFloors = <int>[];
    for (final plan in plans) {
      numFloors.add(plan.floor);
    }
    numFloors.sort();
    return numFloors;
  }

  // returns all rooms of a selected floor
  List<Room> getRoomsOfFloor(int floor){
    final rooms = <Room>[];
    for(final room in _rooms){
      if(floor == room.floor){
        rooms.add(room);
      }
    }
    return rooms;
  }
}
