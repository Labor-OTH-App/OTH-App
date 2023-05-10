import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_state.dart';
import 'package:oth_app/data/nearestroomfinder_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/repositories/nearestroomfinder_repository.dart';

class NearestRoomFinderBloc
    extends Bloc<NearestRoomFinderEvent, NearestRoomFinderState> {
  NearestRoomFinderBloc() : super(NearestRoomFinderUninitialized()) {
    _nearestRoomFinderStore = NearestRoomFinderStore.instance;
    _nearestRoomFinderRepository = NearestRoomFinderRepository.instance;

    on<NearestRoomFinderEvent>(_mapNearestRoomFinderEventToState);
  }

  NearestRoomFinderStore _nearestRoomFinderStore;
  NearestRoomFinderRepository _nearestRoomFinderRepository;

  Future<void> _mapNearestRoomFinderEventToState(
    NearestRoomFinderEvent event,
    Emitter<NearestRoomFinderState> emit,
  ) async {
    if (event is InitNearestRoomFinder) {
      emit(NearestRoomFinderLoading());
      try {
        final building = await _nearestRoomFinderStore.getAll();
        if (building != null) {
          emit(NearestRoomFinderLoaded(building));
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading buildings. $error, $stacktrace');
        emit(NearestRoomFinderLoading());
        emit(NearestRoomFinderLoadingError());
      }
    }

    if (event is UpdateNearestRoomFinder) {
      emit(NearestRoomFinderLoading());
      try {
        final building = await _nearestRoomFinderRepository.getNearestFreeRooms(
          latitude: event.latitude,
          longitude: event.longitude,
          floor: event.floor,
          numRooms: event.numberOfRooms,
        );
        emit(NearestRoomFinderLoading());
        emit(NearestRoomFinderLoaded(building));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating rooms. $error, $stacktrace');
        emit(NearestRoomFinderLoading());
        emit(NearestRoomFinderLoadingError());
      }
    }
  }
}
