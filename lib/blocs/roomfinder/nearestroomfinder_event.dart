import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/time.dart';

abstract class NearestRoomFinderEvent extends Equatable {
  const NearestRoomFinderEvent();

  @override
  List<Object> get props => [];
}

class InitNearestRoomFinder extends NearestRoomFinderEvent {}

class UpdateNearestRoomFinder extends NearestRoomFinderEvent {
  final DateTime date;
  final RoomTime roomTime;
  //final String buildingLetter;
  //final List<Equipment> equipment;
  //final List<String> roomTypes;
  final int floor;
  final double latitude;
  final double longitude;
  final int numberOfRooms;

  const UpdateNearestRoomFinder(
      {
      //this.buildingLetter,
      //this.roomTypes,
      //this.equipment,
      this.date,
      this.roomTime,
      this.floor,
      this.latitude,
      this.longitude,
      this.numberOfRooms});
}
