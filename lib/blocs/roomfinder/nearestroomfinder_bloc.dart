import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_state.dart';
import 'package:oth_app/data/nearestroomfinder_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/repositories/nearestroomfinder_repository.dart';

class NearestRoomFinderBloc
    extends Bloc<NearestRoomFinderEvent, NearestRoomFinderState> {
  NearestRoomFinderBloc() {
    _nearestRoomFinderStore = NearestRoomFinderStore.instance;
    _nearestRoomFinderRepository = NearestRoomFinderRepository.instance;
  }

  NearestRoomFinderStore _nearestRoomFinderStore;
  NearestRoomFinderRepository _nearestRoomFinderRepository;

  @override
  NearestRoomFinderState get initialState => NearestRoomFinderUninitialized();

  @override
  Stream<NearestRoomFinderState> mapEventToState(
    NearestRoomFinderEvent event,
  ) async* {
    if (event is InitNearestRoomFinder) {
      yield NearestRoomFinderLoading();
      try {
        final building = await _nearestRoomFinderStore.getAll();
        if (building != null) {
          yield NearestRoomFinderLoaded(building);
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading buildings. $error, $stacktrace');
        yield NearestRoomFinderLoading();
        yield NearestRoomFinderLoadingError();
      }
    }

    if (event is UpdateNearestRoomFinder) {
      yield NearestRoomFinderLoading();
      try {
        final building = await _nearestRoomFinderRepository.getNearestFreeRooms(
          latitude: event.latitude,
          longitude: event.longitude,
          floor: event.floor,
          numRooms: event.numberOfRooms,
        );
        yield NearestRoomFinderLoading();
        yield NearestRoomFinderLoaded(building);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating rooms. $error, $stacktrace');
        yield NearestRoomFinderLoading();
        yield NearestRoomFinderLoadingError();
      }
    }
  }
}
