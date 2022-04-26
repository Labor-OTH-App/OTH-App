import 'dart:math';

import 'package:oth_app/models/roomfinder/plan.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class Building {
  String _letter;
  List<String> _faculties;
  List<Room> _rooms;
  List<Plan> _plans;
  //latitude[0]: lower end; latitude[1]: higher end
  List<double> _latitude;
  List<double> _longitude;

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

  List<double> get latitude {
    return _latitude;
  }

  List<double> get longitude {
    return _longitude;
  }

  List<Room> getNearestRooms(
      double latitude, double longitude, double altitude) {
    List<Room> nearestRooms = [];
    List<double> scores = [];
    int numRooms = 2;

    // get distance score of each room
    for (int i = 0; i < _rooms.length; i++) {
      scores.add(_getDistanceScore(latitude, longitude, altitude,
          _rooms[i].latitude, _rooms[i].longitude, _rooms[i].altitude));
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
      // set score of this room to max value to not get same room as min room again
      scores[index] = pow(2, 53) - 1;
    }

    return nearestRooms;
  }

  double _getDistanceScore(double latLocation, double longLocation,
      double altLocation, double latRoom, double longRoom, double altRoom) {
    double score = 0;
    score += (latLocation - latRoom).abs();
    score += (longLocation - longRoom).abs();
    // alt weights most -> prefer to get rooms on same floor
    score += (altLocation - altRoom).abs();
    return score;
  }
}
