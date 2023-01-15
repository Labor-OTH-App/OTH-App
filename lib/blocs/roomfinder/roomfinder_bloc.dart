import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/logger/logger.dart';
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
    if (event is InitRoomFinder) {
      yield RoomFinderLoading();
      try {
        final List<Building> buildings = await _roomFinderStore.getAll();
        if (buildings.isNotEmpty) {
          yield RoomFinderLoaded(buildings);
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading buildings.', error, stacktrace);
        yield RoomFinderLoading();
        yield RoomFinderLoadingError();
      }
      try {
        final List<Building> buildings =
            await _roomFinderRepository.getBuildings();
        yield RoomFinderLoading();
        yield RoomFinderLoaded(buildings);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading buildings.', error, stacktrace);
        yield RoomFinderLoading();
        yield RoomFinderLoadingError();
      }
    }

    if (event is UpdateRoomFinder) {
      yield RoomFinderLoading();
      try {
        final List<Building> buildings =
            await _roomFinderRepository.getBuildings(
          date: event.date,
          roomTime: event.roomTime,
          buildingLetter: event.buildingLetter,
          equipment: event.equipment,
          roomTypes: event.roomTypes,
        );
        yield RoomFinderLoading();
        yield RoomFinderLoaded(buildings);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating rooms.', error, stacktrace);
        yield RoomFinderLoading();
        yield RoomFinderLoadingError();
      }
    }
  }
}
