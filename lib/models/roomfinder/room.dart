import 'package:oth_app/models/roomfinder/time.dart';

class Room {
  Room(
    this.name,
    this.longName,
    this.type,
    this.equipmentIds,
    this.times,
    this.floor,
  );

  Room.fromJson(Map<String, dynamic> data) {
    name = data['name'];
    longName = data['longName'];
    type = data['type'];
    equipmentIds = List<int>.from(data['equipment']);
    times = List<dynamic>.of(data['times'])
        .map<RoomTime>((times) => RoomTime.fromJson(times))
        .toList();
    floor = data['floor'];
  }

  String name;
  String longName;
  String type;
  List<int> equipmentIds;
  List<RoomTime> times;
  int floor;

  Map<String, dynamic> toMap() => {
        'name': name,
        'longName': longName,
        'type': type,
        'equipment': equipmentIds,
        'times': times.map((times) => times.toMap()).toList(),
        'floor': floor,
      };
}
