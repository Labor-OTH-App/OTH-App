import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/services/meta_service.dart';

class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {
  TimetableBloc() : super(TimetableUninitialized()) {
    _timetableStore = TimetableStore.instance;
    _metaDataService = MetaDataService();

    on<TimetableEvent>(_mapTimetableEventToState);
  }

  TimetableStore _timetableStore;
  MetaDataService _metaDataService;

  Future<void> _mapTimetableEventToState(
    TimetableEvent event,
    Emitter<TimetableState> emit,
  ) async {
    if (event is InitTimetable || event is UpdateTimetable) {
      emit(TimetableLoading());
      try {
        final subjects = await _timetableStore.getAll();
        final metaData = await _metaDataService.getMetaData();
        emit(TimetableLoaded(subjects, metaData));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading timetable.', error, stacktrace);
        emit(TimetableLoadingError());
      }
    }
  }
}
