import 'package:equatable/equatable.dart';

abstract class RoomFinderEvent extends Equatable {
  const RoomFinderEvent();

  @override
  List<Object> get props => [];
}

class InitRoomFinder extends RoomFinderEvent {}

class UpdateRoomFinder extends RoomFinderEvent {}