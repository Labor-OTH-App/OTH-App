import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_building_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_building_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class RoomFinderBuildingBloc
    extends Bloc<RoomFinderBuildingEvent, RoomFinderBuildingState> {
  RoomFinderBuildingBloc();

  @override
  RoomFinderBuildingState get initialState => RoomFinderBuildingUninitialized();

  @override
  Stream<RoomFinderBuildingState> mapEventToState(
    RoomFinderBuildingEvent event,
  ) async* {
    if (event is UninitializedRoomFinderBuilding) {
      yield RoomFinderBuildingUninitialized();
    }

    if (event is InitRoomFinderBuilding) {
      yield RoomFinderBuildingLoading();
      try {
        // initially return all rooms of the building
        yield RoomFinderBuildingLoaded(event.building.rooms);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading buildings. $error, $stacktrace');
        yield RoomFinderBuildingLoading();
        yield RoomFinderBuildingLoadingError();
      }
    }

    // triggered e. g. when slider is updated
    if (event is UpdateRoomFinderBuilding) {
      yield RoomFinderBuildingLoading();
      try {
        List<Room> selectedRooms;
        // check if floor selection is active
        if (event.floorSelectionActive) {
          selectedRooms = event.building.getRoomsOfFloor(event.currentFloor);
        } else {
          selectedRooms = event.building.rooms;
        }

        // return updated selected rooms
        yield RoomFinderBuildingLoaded(selectedRooms);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating rooms. $error, $stacktrace');
        yield RoomFinderBuildingLoading();
        yield RoomFinderBuildingLoadingError();
      }
    }
  }
}
