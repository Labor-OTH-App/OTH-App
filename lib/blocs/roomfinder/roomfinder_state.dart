import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/building.dart';

abstract class RoomFinderState extends Equatable {
  const RoomFinderState();

  @override
  List<Object> get props => [];
}

class RoomFinderUninitialized extends RoomFinderState {}

class RoomFinderLoading extends RoomFinderState {}

class RoomFinderLoaded extends RoomFinderState {
  final List<Building> _buildings;

  const RoomFinderLoaded(this._buildings);

  List<Building> get buildings => _buildings;

  @override
  List<Object> get props => [_buildings];
}

class RoomFinderLoadingError extends RoomFinderState {}
