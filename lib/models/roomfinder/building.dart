import 'package:oth_app/models/roomfinder/plan.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class Building {
  Building({
    this.faculties,
    this.letter,
    this.rooms,
    this.plans,
    this.latitude,
    this.longitude,
  });

  factory Building.fromJson(Map<String, dynamic> data) => Building(
        faculties: List<String>.from(data['faculties']),
        letter: data['letter'],
        rooms: List<dynamic>.of(data['rooms'])
            .map<Room>((room) => Room.fromJson(room))
            .toList(),
        plans: List<dynamic>.of(data['plans'])
            .map<Plan>((plan) => Plan.fromJson(plan))
            .toList(),
        latitude: data['latitude'],
        longitude: data['longixtude'],
      );

  final String letter;
  final List<String> faculties;
  final List<Room> rooms;
  final List<Plan> plans;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toMap() => {
        'faculties': faculties,
        'letter': letter,
        'plans': plans.map((plan) => plan.toMap()).toList(),
        'rooms': rooms.map((room) => room.toMap()).toList(),
        'latitude': latitude,
        'longitude': longitude
      };

  // returns all floors of building, e.g. [-1, 0, 1]
  List<int> getFloors() {
    final numFloors = <int>[];
    for (final plan in plans) {
      numFloors.add(plan.floor);
    }
    numFloors.sort();
    return numFloors;
  }

  // returns all rooms of a selected floor
  List<Room> getRoomsOfFloor(int floor) {
    final rooms = <Room>[];
    for (final room in rooms) {
      if (floor == room.floor) {
        rooms.add(room);
      }
    }
    return rooms;
  }
}
