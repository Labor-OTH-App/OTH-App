import 'package:equatable/equatable.dart';
import 'package:oth_app/models/roomfinder/building.dart';

abstract class RoomFinderBuildingEvent extends Equatable {
  const RoomFinderBuildingEvent();

  @override
  List<Object> get props => [];
}

class UninitializedRoomFinderBuilding extends RoomFinderBuildingEvent {}

class InitRoomFinderBuilding extends RoomFinderBuildingEvent {
  const InitRoomFinderBuilding({
    this.building,
  });

  final Building building;

  @override
  List<Object> get props => [
        building,
      ];
}

class UpdateRoomFinderBuilding extends RoomFinderBuildingEvent {
  const UpdateRoomFinderBuilding({
    this.building,
    this.currentFloor,
    this.floorSelectionActive,
  });

  final Building building;
  final int currentFloor;
  final bool floorSelectionActive;

  @override
  List<Object> get props => [
        building,
        currentFloor,
        floorSelectionActive,
      ];
}
