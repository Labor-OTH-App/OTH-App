import 'package:equatable/equatable.dart';
import 'package:oth_app/models/university_room/university_room.dart';

abstract class RoomState extends Equatable {
  const RoomState();

  @override
  List<Object> get props => [];
}

class RoomUninitialized extends RoomState {}

class RoomLoading extends RoomState {}

class RoomLoaded extends RoomState {
  const RoomLoaded(this.rooms);

  final List<UniversityRoom> rooms;

  @override
  List<Object> get props => [rooms];
}

class RoomLoadingError extends RoomState {}
