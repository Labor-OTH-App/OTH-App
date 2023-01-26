import 'dart:math';

import 'package:oth_app/models/roomfinder/time.dart';

class Room {
  Room(
    this._name,
    this._longName,
    this._type,
    this._equipmentIds,
    this._times,
    this._floor,
    this._latitude,
    this._longitude,
    this._urWalkingName,
  );

  Room.fromJson(Map<String, dynamic> data) {
    _name = data['name'];
    _longName = data['longName'];
    _type = data['type'];
    _equipmentIds = List<int>.from(data['equipment']);
    _times = List<dynamic>.of(data['times'])
        .map<RoomTime>((times) => RoomTime.fromJson(times))
        .toList();
    _floor = data['floor'];
    _latitude = data['latitude'];
    _longitude = data['longitude'];
    _urWalkingName = data['urwalkingName'];
  }
  String _name;
  String _longName;
  String _type;
  List<int> _equipmentIds;
  List<RoomTime> _times;
  int _floor;
  double _latitude;
  double _longitude;
  String _urWalkingName;

  Map<String, dynamic> toMap() => {
        'name': _name,
        'longName': _longName,
        'type': _type,
        'equipment': _equipmentIds,
        'times': _times.map((times) => times.toMap()).toList(),
        'floor': _floor,
        'latitude': _latitude,
        'longitude': _longitude,
        'urWalkingName': _urWalkingName
      };

  String get name {
    return _name;
  }

  String get longName {
    return _longName;
  }

  String get type {
    return _type;
  }

  List<int> get equipmentIds {
    return _equipmentIds;
  }

  List<RoomTime> get times {
    return _times;
  }

  int get floor {
    return _floor;
  }

  double get latitude {
    return _latitude;
  }

  double get longitude {
    return _longitude;
  }

  String get urWalkingName {
    return _urWalkingName;
  }

  // calculates score to room based on given location
  double getDistanceScoreToRoom(
    double latitudeUser,
    double longitudeUser,
    int floorUser,
  ) {
    var score = 0.0;
    // returns smallest possible value if room is not on same floor
    // or coordinates are missing
    if (floorUser != _floor || _latitude == null || _longitude == null) {
      return (pow(2, 53) - 1).toDouble();
    }
    // returns score based on absolute difference of longitude/latitude from user to room
    score += (_latitude - latitudeUser).abs();
    score += (_longitude - longitudeUser).abs();
    return score;
  }
}
