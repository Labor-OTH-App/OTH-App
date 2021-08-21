import 'package:oth_app/models/roomfinder/plan.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class Building {
  String letter;
  List<String> faculties;
  List<Room> rooms;
  List<Plan> plans;

  Building(this.faculties, this.letter, this.rooms, this.plans);

  Building.fromJson(Map<String, dynamic> data) {
    this.faculties = List.from(data[
        "faculties"]); // todo == null || List.from(data['categories']).length == 0) ? ['Sonstiges'] : List.from(data['categories']);
    this.letter = data["letter"];
    this.rooms =
        data["rooms"].map<Room>((room) => Room.fromJson(room)).toList();
    this.plans =
        data["plans"].map<Plan>((plan) => Plan.fromJson(plan)).toList();
  }

  Map<String, dynamic> toMap() => {
        "faculties": faculties,
        "letter": letter,
        "plans": plans.map((plan) => plan.toMap()).toList(),
        "rooms": rooms.map((room) => room.toMap()).toList(),
      };
}
