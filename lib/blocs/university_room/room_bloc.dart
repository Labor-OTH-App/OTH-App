import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/university_room/room_event.dart';
import 'package:oth_app/blocs/university_room/room_state.dart';
import 'package:oth_app/data/room_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/services/room_service.dart';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  RoomBloc() : super(RoomUninitialized()) {
    _roomService = RoomService();
    _roomStore = RoomStore.instance;

    on<RoomEvent>(_mapRoomEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitRooms>(_mapInitRoomsToState);
    on<UpdateRooms>(_mapUpdateRoomsToState);
    */
  }

  RoomService _roomService;
  RoomStore _roomStore;

  Future<void> _mapRoomEventToState(
    RoomEvent event,
    Emitter<RoomState> emit,
  ) async {
    if (event is InitRooms) {
      emit(RoomLoading());
      try {
        final rooms = await _roomStore.getAll();
        if (rooms.isNotEmpty) {
          emit(RoomLoaded(rooms));
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e(
          'Error while loading university rooms from store.',
          error,
          stacktrace,
        );
      }
      try {
        final rooms = await _roomService.getUniversityRooms();
        await _roomStore.update(rooms);
        emit(RoomLoading());
        emit(RoomLoaded(rooms));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading university rooms.', error, stacktrace);
      }
    } else if (event is UpdateRooms) {
      try {
        final rooms = await _roomService.getUniversityRooms();
        await _roomStore.update(rooms);
        emit(RoomLoading());
        emit(RoomLoaded(rooms));
      } on Exception catch (error, stacktrace) {
        AppLogger.e(
          'Error while updating university rooms.',
          error,
          stacktrace,
        );
      }
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitRoomsToState(
    InitRooms event,
    Emitter<RoomState> emit,
  ) async {
    emit(RoomLoading());
    try {
      var rooms = await _roomStore.getAll();
      rooms = await _roomService.getUniversityRooms();
      await _roomStore.update(rooms);

      emit(RoomLoaded(rooms));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading university rooms.', error, stacktrace);
      emit(RoomLoadingError());
    }
  }

  Future<void> _mapUpdateRoomsToState(
    UpdateRooms event,
    Emitter<RoomState> emit,
  ) async {
    emit(RoomLoading());
    try {
      final rooms = await _roomService.getUniversityRooms();
      await _roomStore.update(rooms);

      emit(RoomLoaded(rooms));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating university rooms.', error, stacktrace);
      emit(RoomLoadingError());
    }
  }
  */
}
