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
    DateTime date,
    RoomTime roomTime,
    int floor,
    double latitude,
    double longitude,
    int numberOfRooms,
  })  : _date = date,
        _roomTime = roomTime,
        _floor = floor,
        _latitude = latitude,
        _longitude = longitude,
        _numberOfRooms = numberOfRooms;

  final DateTime _date;
  final RoomTime _roomTime;
  final int _floor;
  final double _latitude;
  final double _longitude;
  final int _numberOfRooms;

  DateTime get date => _date;

  RoomTime get roomTime => _roomTime;

  int get floor => _floor;

  double get latitude => _latitude;

  double get longitude => _longitude;

  int get numberOfRooms => _numberOfRooms;
}
