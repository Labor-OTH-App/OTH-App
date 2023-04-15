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
  const NearestRoomFinderLoaded(this.building);

  final Building building;

  @override
  List<Object> get props => [building];
}

class NearestRoomFinderLoadingError extends NearestRoomFinderState {}
