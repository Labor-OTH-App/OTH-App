import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/roomfinder_data.dart';
import 'package:oth_app/repositories/roomfinder_repository.dart';

class RoomFinderBloc extends Bloc<RoomFinderEvent, RoomFinderState> {
  RoomFinderBloc() : super(RoomFinderUninitialized()) {
    on<RoomFinderEvent>(_mapRoomFinderEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitRoomFinder>(_mapInitRoomFinderToState);
    on<UpdateRoomFinder>(_mapUpdateRoomFinderToState);
    */
  }

  final RoomFinderStore _roomFinderStore = RoomFinderStore.instance;
  final RoomFinderRepository _roomFinderRepository =
      RoomFinderRepository.instance;

  RoomfinderData roomfinderData;

  Future<void> _mapRoomFinderEventToState(
    RoomFinderEvent event,
    Emitter<RoomFinderState> emit,
  ) async {
    if (event is InitRoomFinder) {
      emit(RoomFinderLoading());
      try {
        roomfinderData = await _roomFinderRepository.getRoomFinderMetaData();
      } on Exception catch (error, stacktrace) {
        AppLogger.e(
          'Error while loading room finder meta data.',
          error,
          stacktrace,
        );
        emit(RoomFinderLoading());
        emit(RoomFinderLoadingError());
      }
      try {
        final buildings = await _roomFinderStore.getAll();
        if (buildings.isNotEmpty) {
          emit(RoomFinderLoaded(buildings, roomfinderData));
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading buildings.', error, stacktrace);
        emit(RoomFinderLoading());
        emit(RoomFinderLoadingError());
      }
      try {
        final data = await _roomFinderRepository.getRoomFinderMetaData();
        final buildings = await _roomFinderRepository.getBuildings();
        emit(RoomFinderLoading());
        emit(RoomFinderLoaded(buildings, data));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading buildings.', error, stacktrace);
        emit(RoomFinderLoading());
        emit(RoomFinderLoadingError());
      }
    }

    if (event is UpdateRoomFinder) {
      emit(RoomFinderLoading());
      try {
        final buildings = await _roomFinderRepository.getBuildings(
          date: event.date,
          roomTime: event.roomTime,
          buildingLetter: event.buildingLetter,
          equipment: event.equipment,
          roomTypes: event.roomTypes,
        );
        emit(RoomFinderLoading());
        emit(RoomFinderLoaded(buildings, roomfinderData));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating rooms.', error, stacktrace);
        emit(RoomFinderLoading());
        emit(RoomFinderLoadingError());
      }
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitRoomFinderToState(
    InitRoomFinder event,
    Emitter<RoomFinderState> emit,
  ) async {
    emit(RoomFinderLoading());
    try {
      var buildings = await _roomFinderStore.getAll();
      final roomfinderData =
          await _roomFinderRepository.getRoomFinderMetaData();
      buildings = await _roomFinderRepository.getBuildings();

      emit(RoomFinderLoaded(buildings, roomfinderData));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading buildings.', error, stacktrace);
      emit(RoomFinderLoadingError());
    }
  }

  Future<void> _mapUpdateRoomFinderToState(
    UpdateRoomFinder event,
    Emitter<RoomFinderState> emit,
  ) async {
    emit(RoomFinderLoading());
    try {
      final buildings = await _roomFinderRepository.getBuildings(
        date: event.date,
        roomTime: event.roomTime,
        buildingLetter: event.buildingLetter,
        equipment: event.equipment,
        roomTypes: event.roomTypes,
      );

      emit(RoomFinderLoaded(buildings, roomfinderData));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating free rooms.', error, stacktrace);
      emit(RoomFinderLoadingError());
    }
  }
  */
}
