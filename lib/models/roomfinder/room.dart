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

  String get name => _name;
  String _name;

  String get longName => _longName;
  String _longName;

  String get type => _type;
  String _type;

  List<int> get equipmentIds => _equipmentIds;
  List<int> _equipmentIds;

  List<RoomTime> get times => _times;
  List<RoomTime> _times;

  int get floor => _floor;
  int _floor;

  double get latitude => _latitude;
  double _latitude;

  double get longitude => _longitude;
  double _longitude;

  String get urWalkingName => _urWalkingName;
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
