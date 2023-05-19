import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/time.dart';

abstract class RoomFinderEvent extends Equatable {
  const RoomFinderEvent();

  @override
  List<Object> get props => [];
}

class InitRoomFinder extends RoomFinderEvent {}

class UpdateRoomFinder extends RoomFinderEvent {
  const UpdateRoomFinder({
    this.buildingLetter,
    this.roomTypes,
    this.equipment,
    this.date,
    this.roomTime,
  });

  final DateTime date;
  final RoomTime roomTime;
  final String buildingLetter;
  final List<Equipment> equipment;
  final List<String> roomTypes;

  @override
  List<Object> get props => [
        date,
        roomTime,
        buildingLetter,
        equipment,
        roomTypes,
      ];
}
