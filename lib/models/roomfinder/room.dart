import 'package:oth_app/models/roomfinder/plan.dart';
import 'package:oth_app/models/roomfinder/time.dart';

class Room {
  String name;
  String longName;
  String type;
  List<int> equipmentIds;
  List<RoomTime> times;
  int floor;

  Room(this.name, this.longName, this.type, this.equipmentIds, this.times, this.floor);

  Room.fromJson(Map<String, dynamic> data){
    this.name = data["name"];
    this.longName = data["longName"];
    this.type = data["type"];
    this.equipmentIds = data["equipment"].toList().cast<int>();
    this.times = data["times"].map<RoomTime>((times) => RoomTime.fromJson(times)).toList();
    this.floor = data["floor"];
  }

  Map<String, dynamic> toMap() => {
    "name" : name,
    "longName" : longName,
    "type" : type,
    "equipment" : equipmentIds,
    "times" : times.map((times) => times.toMap()).toList(),
    "floor" : floor,
  };
}