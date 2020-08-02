import 'package:oth_app/models/roomfinder/filter.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class FreeRooms {
  List<String> faculties;
  String letter;
  Future<List<Room>> rooms;
  String location;
  Filter filter;

  FreeRooms(this.faculties, this.letter, this.rooms, this.location, this.filter);

  FreeRooms.fromJson(Map<String, dynamic> data){
    this.faculties = data["faculties"];
    this.letter = data["letter"];
  }

  Map<String, dynamic> toMap() => {
    "faculties" : faculties,
    "letter" : letter,
  };
}