import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/time.dart';

class Filter {
  String name;
  String longName;
  String type;
  List<Equipment> equipments;
  RoomTime times;
  DateTime date;

  Filter(this.name, this.longName, this.type, this.equipments, this.times, this.date);
}