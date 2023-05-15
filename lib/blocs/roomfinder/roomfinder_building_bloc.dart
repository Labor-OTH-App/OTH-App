import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_building_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_building_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class RoomFinderBuildingBloc
    extends Bloc<RoomFinderBuildingEvent, RoomFinderBuildingState> {
  RoomFinderBuildingBloc() : super(RoomFinderBuildingUninitialized()) {
    on<RoomFinderBuildingEvent>(_mapRoomFinderBuildingEventToState);
  }

  Future<void> _mapRoomFinderBuildingEventToState(
    RoomFinderBuildingEvent event,
      Emitter<RoomFinderBuildingState> emit,
  ) async {
    if (event is UninitializedRoomFinderBuilding) {
      emit(RoomFinderBuildingUninitialized());
    }

    if (event is InitRoomFinderBuilding) {
      emit(RoomFinderBuildingLoading());
      try {
        // initially return all rooms of the building
        emit(RoomFinderBuildingLoaded(event.building.rooms));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading buildings. $error, $stacktrace');
        emit(RoomFinderBuildingLoading());
            emit(RoomFinderBuildingLoadingError());
      }
    }

    // triggered e. g. when slider is updated
    if (event is UpdateRoomFinderBuilding) {
      emit(RoomFinderBuildingLoading());
      try {
        List<Room> selectedRooms;
        // check if floor selection is active
        if (event.floorSelectionActive) {
          selectedRooms = event.building.getRoomsOfFloor(event.currentFloor);
        } else {
          selectedRooms = event.building.rooms;
        }

        // return updated selected rooms
        emit(RoomFinderBuildingLoaded(selectedRooms));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating rooms. $error, $stacktrace');
        emit(RoomFinderBuildingLoading());
        emit(RoomFinderBuildingLoadingError());
      }
    }
  }
}
