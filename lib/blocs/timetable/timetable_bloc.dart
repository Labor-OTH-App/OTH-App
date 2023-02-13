import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/logger/logger.dart';

class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {
  TimetableBloc() {
    _timetableStore = TimetableStore.instance;
  }

  TimetableStore _timetableStore;

  @override
  TimetableState get initialState => TimetableUninitialized();

  @override
  Stream<TimetableState> mapEventToState(TimetableEvent event) async* {
    if (event is InitTimetable) {
      yield TimetableLoading();
      try {
        final subjects = await _timetableStore.getAll();
        yield TimetableLoaded(subjects);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading timetable.', error, stacktrace);
      }
    }
    if (event is UpdateTimetable) {
      try {
        final subjects = await _timetableStore.getAll();
        yield TimetableLoading();
        yield TimetableLoaded(subjects);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating timetable.', error, stacktrace);
      }
    }
  }
}
