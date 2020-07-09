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

  RoomFinderLoaded(this._rooms);

  List<Room> get rooms => _rooms;

  @override
  List<Object> get props => [_rooms];
}

class RoomFinderLoadingError extends RoomFinderState {}