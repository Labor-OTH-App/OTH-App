import 'package:oth_app/models/roomfinder/filter.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class Building {
  List<String> faculties;
  String letter;
  List<Room> rooms;
  String plan;
  Filter filter;

  Building(this.faculties, this.letter, this.rooms, this.plan, this.filter);

  Building.fromJson(Map<String, dynamic> data){
    this.faculties = List.from(data["faculties"]);// todo == null || List.from(data['categories']).length == 0) ? ['Sonstiges'] : List.from(data['categories']);
    this.letter = data["letter"];
    this.plan = data["plan"];
    //todo
    this.rooms = data["rooms"].map<Room>((room)=>Room.fromJson(room)).toList();
  }

  Map<String, dynamic> toMap() => {
    "faculties" : faculties,
    "letter" : letter,
    "plan" : plan,
    "rooms" : rooms.map((room) => room.toMap()).toList(),
  };
}