import 'package:oth_app/models/roomfinder/filter.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class FreeRooms {
  List<String> faculties;
  String letter;
  List<Room> rooms;
  String location;
  Filter filter;

  FreeRooms(this.faculties, this.letter, this.rooms, this.location, this.filter);

  FreeRooms.fromJson(Map<String, dynamic> data){
    this.faculties = data["faculties"];
    this.letter = data["letter"];
    //todo
    this.rooms = data["rooms"].map<Room>((room)=>Room.fromJson(room)).toList();
  }

  Map<String, dynamic> toMap() => {
    "faculties" : faculties,
    "letter" : letter,
    "rooms" : rooms.map((room) => room.toMap()).toList(),
  };
}