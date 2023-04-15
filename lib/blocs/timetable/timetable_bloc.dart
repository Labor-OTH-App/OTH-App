import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/logger/logger.dart';

class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {
  TimetableBloc() : super(TimetableUninitialized()) {
    _timetableStore = TimetableStore.instance;

    on<TimetableEvent>(_mapTimetableEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitTimetable>(_mapInitTimetableToState);
    on<UpdateTimetable>(_mapUpdateTimetableToState);
    */
  }

  TimetableStore _timetableStore;

  Future<void> _mapTimetableEventToState(
    TimetableEvent event,
    Emitter<TimetableState> emit,
  ) async {
    if (event is InitTimetable) {
      emit(TimetableLoading());
      try {
        final subjects = await _timetableStore.getAll();
        emit(TimetableLoaded(subjects));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading timetable.', error, stacktrace);
        emit(TimetableLoadingError());
      }
    }
    if (event is UpdateTimetable) {
      try {
        final subjects = await _timetableStore.getAll();
        emit(TimetableLoading());
        emit(TimetableLoaded(subjects));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating timetable.', error, stacktrace);
        emit(TimetableLoadingError());
      }
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitTimetableToState(
    InitTimetable event,
    Emitter<TimetableState> emit,
  ) async {
    emit(TimetableLoading());
    try {
      final subjects = await _timetableStore.getAll();
      emit(TimetableLoaded(subjects));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading timetable.', error, stacktrace);
      emit(TimetableLoadingError());
    }
  }

  Future<void> _mapUpdateTimetableToState(
    UpdateTimetable event,
    Emitter<TimetableState> emit,
  ) async {
    emit(TimetableLoading());
    try {
      final subjects = await _timetableStore.getAll();
      emit(TimetableLoaded(subjects));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating timetable.', error, stacktrace);
      emit(TimetableLoadingError());
    }
  }
  */
}
