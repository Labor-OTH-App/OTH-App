import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/time.dart';

abstract class NearestRoomFinderEvent extends Equatable {
  const NearestRoomFinderEvent();

  @override
  List<Object> get props => [];
}

class InitNearestRoomFinder extends NearestRoomFinderEvent {}

class UpdateNearestRoomFinder extends NearestRoomFinderEvent {
  const UpdateNearestRoomFinder({
    this.date,
    this.roomTime,
    this.floor,
    this.latitude,
    this.longitude,
    this.numberOfRooms,
  });

  final DateTime date;
  final RoomTime roomTime;
  final int floor;
  final double latitude;
  final double longitude;
  final int numberOfRooms;

  @override
  List<Object> get props => [
        date,
        roomTime,
        floor,
        latitude,
        longitude,
        numberOfRooms,
      ];
}
