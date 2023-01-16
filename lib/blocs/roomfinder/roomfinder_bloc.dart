import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/roomfinder_data.dart';
import 'package:oth_app/repositories/roomfinder_repository.dart';

class RoomFinderBloc extends Bloc<RoomFinderEvent, RoomFinderState> {
  final RoomFinderStore _roomFinderStore = RoomFinderStore.instance;
  final RoomFinderRepository _roomFinderRepository =
      RoomFinderRepository.instance;
  RoomfinderData roomfinderData;
  RoomFinderBloc();

  @override
  RoomFinderState get initialState => RoomFinderUninitialized();

  @override
  Stream<RoomFinderState> mapEventToState(RoomFinderEvent event) async* {
    if (event is InitRoomFinder) {
      yield RoomFinderLoading();
      try {
        roomfinderData = await _roomFinderRepository.getRoomFinderMetaData();
      } on Exception catch (error, stacktrace) {
        AppLogger.e(
          'Error while loading room finder meta data.',
          error,
          stacktrace,
        );
        yield RoomFinderLoading();
        yield RoomFinderLoadingError();
      }
      try {
        final List<Building> buildings = await _roomFinderStore.getAll();
        if (buildings.isNotEmpty) {
          yield RoomFinderLoaded(buildings, roomfinderData);
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading buildings.', error, stacktrace);
        yield RoomFinderLoading();
        yield RoomFinderLoadingError();
      }
      try {
        final RoomfinderData data =
            await _roomFinderRepository.getRoomFinderMetaData();
        final List<Building> buildings =
            await _roomFinderRepository.getBuildings();
        yield RoomFinderLoading();
        yield RoomFinderLoaded(buildings, data);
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
        yield RoomFinderLoaded(buildings, roomfinderData);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating rooms.', error, stacktrace);
        yield RoomFinderLoading();
        yield RoomFinderLoadingError();
      }
    }
  }
}
