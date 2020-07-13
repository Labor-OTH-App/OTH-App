import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/time.dart';

class Room {
  String name;
  String longName;
  String type;
  List<String> equipments;
  DateTime start;
  DateTime end;

  Room(this.name, this.longName, this.type, this.equipments, this.start, this.end);

  Room.fromJson(Map<String, dynamic> data){
    this.name = data["name"];
    this.longName = data["longName"];
    this.type = data["type"];
    this.equipments = data["equipment"].map<Equipment>((equipment)=>Equipment.fromJson(equipment)).toList();
    this.start = Time.fromJson(data["start"]) as DateTime;
    this.end = Time.fromJson(data["end"]) as DateTime;
  }

  Map<String, dynamic> toMap() => {
    "name" : name,
    "longName" : longName,
    "type" : type,
    "equipment" : equipments,
    "start" : start.toIso8601String(),
    "end" : end.toIso8601String(),
  };
}