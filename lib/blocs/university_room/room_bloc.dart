import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/university_room/room_event.dart';
import 'package:oth_app/blocs/university_room/room_state.dart';
import 'package:oth_app/data/room_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/university_room/university_room.dart';
import 'package:oth_app/services/room_service.dart';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  RoomService _roomService;
  RoomStore _roomStore;

  RoomBloc() {
    _roomService = RoomService();
    _roomStore = RoomStore.instance;
  }

  @override
  RoomState get initialState => RoomUninitialized();

  @override
  Stream<RoomState> mapEventToState(RoomEvent event) async* {
    if (event is InitRooms) {
      yield RoomLoading();
      try {
        final List<UniversityRoom> rooms = await _roomStore.getAll();
        if (rooms.isNotEmpty) {
          yield RoomLoaded(rooms);
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e(
          'Error while loading university rooms from store.',
          error,
          stacktrace,
        );
      }
      try {
        final List<UniversityRoom> rooms =
            await _roomService.getUniversityRooms();
        await _roomStore.update(rooms);
        yield RoomLoading();
        yield RoomLoaded(rooms);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading university rooms.', error, stacktrace);
      }
    } else if (event is UpdateRooms) {
      try {
        final List<UniversityRoom> rooms =
            await _roomService.getUniversityRooms();
        await _roomStore.update(rooms);
        yield RoomLoading();
        yield RoomLoaded(rooms);
      } on Exception catch (error, stacktrace) {
        AppLogger.e(
          'Error while updating university rooms.',
          error,
          stacktrace,
        );
      }
    }
  }
}
