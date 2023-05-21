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
    DateTime date,
    RoomTime roomTime,
    String buildingLetter,
    List<Equipment> equipment,
    List<String> roomTypes,
  })  : _date = date,
        _roomTime = roomTime,
        _buildingLetter = buildingLetter,
        _equipment = equipment,
        _roomTypes = roomTypes;

  final DateTime _date;
  final RoomTime _roomTime;
  final String _buildingLetter;
  final List<Equipment> _equipment;
  final List<String> _roomTypes;

  DateTime get date => _date;

  RoomTime get roomTime => _roomTime;

  String get buildingLetter => _buildingLetter;

  List<Equipment> get equipment => _equipment;

  List<String> get roomTypes => _roomTypes;
}
