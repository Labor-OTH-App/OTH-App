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
  List<String> roomType;
  List<Equipment> equipment;
  DateTime date;
  RoomTime times;

  UpdateRoomFinder({this.roomType, this.equipment, this.date, this.times});
}