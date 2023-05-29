import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/room.dart';

abstract class RoomFinderBuildingState extends Equatable {
  const RoomFinderBuildingState();

  @override
  List<Object> get props => [];
}

class RoomFinderBuildingUninitialized extends RoomFinderBuildingState {}

class RoomFinderBuildingLoading extends RoomFinderBuildingState {}

class RoomFinderBuildingLoaded extends RoomFinderBuildingState {
  const RoomFinderBuildingLoaded(this._selectedRooms);

  final List<Room> _selectedRooms;

  List<Room> get selectedRooms => _selectedRooms;
}

class RoomFinderBuildingLoadingError extends RoomFinderBuildingState {}
