import 'dart:math';

import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/plan.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class Building {
  String _letter;
  List<String> _faculties;
  List<Room> _rooms;
  List<Plan> _plans;
  double _latitude;
  double _longitude;

  Building(this._faculties, this._letter, this._rooms, this._plans,
      this._latitude, this._longitude);

  Building.fromJson(Map<String, dynamic> data) {
    _faculties = List.from(data[
        "faculties"]); // todo == null || List.from(data['categories']).length == 0) ? ['Sonstiges'] : List.from(data['categories']);
    _letter = data["letter"];
    _rooms = data["rooms"].map<Room>((room) => Room.fromJson(room)).toList();
    _plans = data["plans"].map<Plan>((plan) => Plan.fromJson(plan)).toList();
    _latitude = data["latitude"];
    _longitude = data["longitude"];
  }

  Map<String, dynamic> toMap() => {
        "faculties": _faculties,
        "letter": _letter,
        "plans": _plans.map((plan) => plan.toMap()).toList(),
        "rooms": _rooms.map((room) => room.toMap()).toList(),
        "latitude": _latitude,
        "longitude": _longitude
      };

  String get letter {
    return _letter;
  }

  List<String> get faculties {
    return _faculties;
  }

  List<Room> get rooms {
    return _rooms;
  }

  List<Plan> get plans {
    return _plans;
  }

  // returns all floors of building, e.g. [-1, 0, 1]
  List<int> getFloors() {
    List<int> numFloors = [];
    for (Plan plan in plans) {
      numFloors.add(plan.floor);
    }
    numFloors.sort();
    return numFloors;
  }

  double get latitude {
    return _latitude;
  }

  double get longitude {
    return _longitude;
  }
}
