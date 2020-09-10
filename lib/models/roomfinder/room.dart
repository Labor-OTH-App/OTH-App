import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/time.dart';

class Room {
  String name;
  String longName;
  String type;
  List<Equipment> equipments;
  List<RoomTime> times;
  String plan;

  Room(this.name, this.longName, this.type, this.equipments, this.times, this.plan);

  Room.fromJson(Map<String, dynamic> data){
    this.name = data["name"];
    this.longName = data["longName"];
    this.type = data["type"];
    this.equipments = data["equipment"].map<Equipment>((equipment)=>Equipment.fromJson(equipment)).toList();
    this.times = data["times"].map<RoomTime>((times)=>RoomTime.fromJson(times)).toList();//Time.fromJson() as DateTime;
    this.plan = data["plan"];
  }

  Map<String, dynamic> toMap() => {
    "name" : name,
    "longName" : longName,
    "type" : type,
    "equipment" : equipments.map((equipment) => equipment.toMap()).toList(),
    "times" : times.map((times) => times.toMap()).toList(), //toMap(),//start.toIso8601String(),
    "plan" : plan
  };
}