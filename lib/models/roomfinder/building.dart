import 'package:oth_app/models/roomfinder/plan.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class Building {
  String letter;
  List<String> faculties;
  List<Room> rooms;
  List<Plan> plans;

  Building(this.faculties, this.letter, this.rooms, this.plans);

  Building.fromJson(Map<String, dynamic> data) {
    // TODO(unknown): Check the faculties-json entry and than set the
    //  faculty-attribute
    // faculties == null || List.from(data['categories']).length == 0)
    // ? ['Sonstiges']
    // : List.from(data['categories']);
    faculties = List.from(data['faculties']);
    letter = data['letter'];
    rooms = List<dynamic>.of(data['rooms'])
        .map<Room>((room) => Room.fromJson(room))
        .toList();
    plans = List<dynamic>.of(data['plans'])
        .map<Plan>((plan) => Plan.fromJson(plan))
        .toList();
  }

  Map<String, dynamic> toMap() => {
        'faculties': faculties,
        'letter': letter,
        'plans': plans.map((plan) => plan.toMap()).toList(),
        'rooms': rooms.map((room) => room.toMap()).toList(),
      };
}
