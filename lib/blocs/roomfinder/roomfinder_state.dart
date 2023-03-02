import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/roomfinder_data.dart';

abstract class RoomFinderState extends Equatable {
  const RoomFinderState();

  @override
  List<Object> get props => [];
}

class RoomFinderUninitialized extends RoomFinderState {}

class RoomFinderLoading extends RoomFinderState {}

class RoomFinderLoaded extends RoomFinderState {
  const RoomFinderLoaded(this._buildings, this._roomfinderData);

  final List<Building> _buildings;
  final RoomfinderData _roomfinderData;

  List<Building> get buildings => _buildings;

  RoomfinderData get roomfinderData => _roomfinderData;

  @override
  List<Object> get props => [_buildings];
}

class RoomFinderLoadingError extends RoomFinderState {}
