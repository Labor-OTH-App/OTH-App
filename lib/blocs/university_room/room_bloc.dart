import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/university_room/room_event.dart';
import 'package:oth_app/blocs/university_room/room_state.dart';
import 'package:oth_app/data/room_store.dart';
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
        List<UniversityRoom> rooms = await _roomStore.getAll();
        if(rooms.length > 0)
          yield RoomLoaded(rooms);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
      try {
        List<UniversityRoom> rooms = await _roomService.getUniversityRooms();
        await _roomStore.update(rooms);
        yield RoomLoading();
        yield RoomLoaded(rooms);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    } else if (event is UpdateRooms) {
      try {
        List<UniversityRoom> rooms = await _roomService.getUniversityRooms();
        await _roomStore.update(rooms);
        yield RoomLoading();
        yield RoomLoaded(rooms);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
  }
}
