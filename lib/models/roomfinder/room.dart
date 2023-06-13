import 'dart:math';

import 'package:oth_app/models/roomfinder/time.dart';

class Room {
  Room({
    this.name,
    this.longName,
    this.type,
    this.equipmentIds,
    this.times,
    this.floor,
    this.latitude,
    this.longitude,
    this.urWalkingName,
  });

  factory Room.fromJson(Map<String, dynamic> data) => Room(
        name: data['name'],
        longName: data['longName'],
        type: data['type'],
        equipmentIds: List<int>.from(data['equipment']),
        times: List<dynamic>.of(data['times'])
            .map<RoomTime>((times) => RoomTime.fromJson(times))
            .toList(),
        floor: data['floor'],
        latitude: data['latitude'],
        longitude: data['longitude'],
        urWalkingName: data['urwalkingName'],
      );

  final String name;
  final String longName;
  final String type;
  final List<int> equipmentIds;
  final List<RoomTime> times;
  final int floor;
  final double latitude;
  final double longitude;
  final String urWalkingName;

  Map<String, dynamic> toMap() => {
        'name': name,
        'longName': longName,
        'type': type,
        'equipment': equipmentIds,
        'times': times.map((times) => times.toMap()).toList(),
        'floor': floor,
        'latitude': latitude,
        'longitude': longitude,
        'urWalkingName': urWalkingName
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
    if (floorUser != floor || latitude == null || longitude == null) {
      return (pow(2, 53) - 1).toDouble();
    }
    // returns score based on absolute difference of longitude/latitude from user to room
    score += (latitude - latitudeUser).abs();
    score += (longitude - longitudeUser).abs();
    return score;
  }
}
