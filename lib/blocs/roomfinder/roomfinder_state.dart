import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/room.dart';

abstract class RoomFinderState extends Equatable {
  const RoomFinderState();

  @override
  List<Object> get props => [];
}

class RoomFinderUninitialized extends RoomFinderState {}

class RoomFinderLoading extends RoomFinderState {}

class RoomFinderLoaded extends RoomFinderState {
  final List<Room> _rooms;
  final List<String> _filters;

  RoomFinderLoaded(this._rooms, this._filters);

  List<Room> get rooms => _rooms;
  List<String> get filters => _filters;

  @override
  List<Object> get props => [_rooms, _filters];
}

class RoomFinderLoadingError extends RoomFinderState {}