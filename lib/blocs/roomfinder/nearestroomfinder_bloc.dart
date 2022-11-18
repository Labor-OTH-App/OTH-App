import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_state.dart';
import 'package:oth_app/data/nearestroomfinder_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/repositories/nearestroomfinder_repository.dart';

class NearestRoomFinderBloc
    extends Bloc<NearestRoomFinderEvent, NearestRoomFinderState> {
  NearestRoomFinderStore _nearestRoomFinderStore;
  NearestRoomFinderRepository _nearestRoomFinderRepository;

  RoomFinderBloc() {
    _nearestRoomFinderStore = NearestRoomFinderStore.instance;
    _nearestRoomFinderRepository = NearestRoomFinderRepository.instance;
  }

  @override
  NearestRoomFinderState get initialState => NearestRoomFinderUninitialized();

  @override
  Stream<NearestRoomFinderState> mapEventToState(
      NearestRoomFinderEvent event) async* {
    if (event is InitNearestRoomFinder) {
      yield NearestRoomFinderLoading();
      try {
        Building building = await _nearestRoomFinderStore.getAll();
        if (building != null) {
          yield NearestRoomFinderLoaded(building);
        }
      } catch (error, stacktrace) {
        AppLogger.e("Error while loading buildings.", error, stacktrace);
        yield NearestRoomFinderLoading();
        yield NearestRoomFinderLoadingError();
      }
      try {
        Building building =
            await _nearestRoomFinderRepository.getNearestFreeRooms();
        yield NearestRoomFinderLoading();
        yield NearestRoomFinderLoaded(building);
      } catch (error, stacktrace) {
        AppLogger.e("Error while loading buildings.", error, stacktrace);
        yield NearestRoomFinderLoading();
        yield NearestRoomFinderLoadingError();
      }
    }

    if (event is UpdateNearestRoomFinder) {
      yield NearestRoomFinderLoading();
      try {
        Building building =
            await _nearestRoomFinderRepository.getNearestFreeRooms(
          date: event.date,
          roomTime: event.roomTime,
          buildingLetter: event.buildingLetter,
          equipment: event.equipment,
          roomTypes: event.roomTypes,
        );
        yield NearestRoomFinderLoading();
        yield NearestRoomFinderLoaded(building);
      } catch (error, stacktrace) {
        AppLogger.e("Error while updating rooms.", error, stacktrace);
        yield NearestRoomFinderLoading();
        yield NearestRoomFinderLoadingError();
      }
    }
  }
}
