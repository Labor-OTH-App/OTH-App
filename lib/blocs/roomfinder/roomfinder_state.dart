import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';

abstract class RoomFinderState extends Equatable {
  const RoomFinderState();

  @override
  List<Object> get props => [];
}

class RoomFinderUninitialized extends RoomFinderState {}

class RoomFinderLoading extends RoomFinderState {}

class RoomFinderLoaded extends RoomFinderState {
  final List<FreeRooms> _freeRoomsItems;

  RoomFinderLoaded(this._freeRoomsItems);

  List<FreeRooms> get freeRoomsItems => _freeRoomsItems;

  @override
  List<Object> get props => [_freeRoomsItems];
}

class RoomFinderLoadingError extends RoomFinderState {}