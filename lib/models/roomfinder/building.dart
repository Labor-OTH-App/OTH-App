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
    return numFloors;
  }

  double get latitude {
    return _latitude;
  }

  double get longitude {
    return _longitude;
  }

  List<Room> getNearestRooms(
      double latitude, double longitude, int floor, int numRooms) {
    List<Room> nearestRooms = [];
    List<double> scores = [];

    // get distance score of each room
    for (int i = 0; i < _rooms.length; i++) {
      scores.add(_rooms[i].getDistanceScoreToRoom(latitude, longitude, floor));
    }

    // get best i rooms
    for (int i = 0; i < numRooms; i++) {
      // max value for int
      double min = (pow(2, 53) - 1).toDouble();
      int index = -1;
      // get min score of all scores
      for (int j = 0; j < scores.length; j++) {
        if (scores[j] < min) {
          min = scores[j];
          index = j;
        }
      }
      // insert lowest room
      nearestRooms.add(_rooms[index]);
      AppLogger.d('Room ' +
          nearestRooms.length.toString() +
          ': ' +
          _rooms[index].name +
          '; Score: $min');
      // set score of this room to max value to not get same room as min room again
      scores[index] = (pow(2, 53) - 1).toDouble();
    }

    return nearestRooms;
  }

  // calculates score to building based on location
  double getDistanceScoreToBuilding(double latitudeUser, double longitudeUser) {
    double score = 0;

    if (_latitude == null || _longitude == null) {
      AppLogger.d('Building: ' +
          _letter +
          ' is missing some location values. No proper score could be calculated!');
      return (pow(2, 53) - 1).toDouble();
    }
    score += (_latitude - latitudeUser).abs();
    score += (_longitude - longitudeUser).abs();

    return score;
  }
}
