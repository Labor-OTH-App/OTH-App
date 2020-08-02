import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
import 'package:oth_app/repositories/roomfinder_repository.dart';

class RoomFinderBloc extends Bloc<RoomFinderEvent, RoomFinderState> {

  RoomFinderStore _roomFinderStore;
  RoomFinderRepository _roomFinderRepository;

  RoomFinderBloc() {
    _roomFinderStore = RoomFinderStore.instance;
    _roomFinderRepository = RoomFinderRepository.instance;
  }

  @override
  RoomFinderState get initialState => RoomFinderUninitialized();

  @override
  Stream<RoomFinderState> mapEventToState(RoomFinderEvent event) async* {
    if(event is InitRoomFinder) {
      yield RoomFinderLoading();
      try {
        List<FreeRooms> freeRoomsItems = await _roomFinderStore.getAll();
        if (freeRoomsItems.length > 0) {
          yield RoomFinderLoaded(freeRoomsItems);
        }
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
      try {
        List<FreeRooms> freeRoomItems = await _roomFinderRepository.getAll();
        yield RoomFinderLoading();
        yield RoomFinderLoaded(freeRoomItems);

      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }

    if(event is UpdateRoomFinder) {
      try {
        List<FreeRooms> freeRoomItems = await _roomFinderRepository.getAll();
        yield RoomFinderLoading();
        yield RoomFinderLoaded(freeRoomItems);

      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
  }
}