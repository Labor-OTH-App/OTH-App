import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/models/roomfinder/building.dart';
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
        List<Building> freeRoomsItems = await _roomFinderStore.getAll();
        if (freeRoomsItems.length > 0) {
          yield RoomFinderLoaded(freeRoomsItems);
        }
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
      try {
        List<Building> freeRoomItems = await _roomFinderRepository.getBuildings();
        List<Building> test = await _roomFinderRepository.getBuildings(
          date: DateTime(2020, 9, 12),
          start: "08:00",
          end: "09:00",
          roomType: ["Labor", "Hoersaal"],
          equipment: ["A4 Drucker farbig"],
          buildingLetter: "K"
        );
        yield RoomFinderLoading();
        yield RoomFinderLoaded(freeRoomItems);

      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }

    if(event is UpdateRoomFinder) {
      try {
        List<Building> freeRoomItems = await _roomFinderRepository.getBuildings();
        yield RoomFinderLoading();
        yield RoomFinderLoaded(freeRoomItems);

      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
  }
}