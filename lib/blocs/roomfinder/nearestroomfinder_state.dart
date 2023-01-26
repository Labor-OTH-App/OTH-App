import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/building.dart';

abstract class NearestRoomFinderState extends Equatable {
  const NearestRoomFinderState();

  @override
  List<Object> get props => [];
}

class NearestRoomFinderUninitialized extends NearestRoomFinderState {}

class NearestRoomFinderLoading extends NearestRoomFinderState {}

class NearestRoomFinderLoaded extends NearestRoomFinderState {
  final Building _building;

  const NearestRoomFinderLoaded(this._building);

  Building get building => _building;

  @override
  List<Object> get props => [_building];
}

class NearestRoomFinderLoadingError extends NearestRoomFinderState {}
