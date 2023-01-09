import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/timetable/subject.dart';

class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {
  TimetableStore _timetableStore;

  TimetableBloc() {
    _timetableStore = TimetableStore.instance;
  }

  @override
  TimetableState get initialState => TimetableUninitialized();

  @override
  Stream<TimetableState> mapEventToState(TimetableEvent event) async* {
    if (event is InitTimetable) {
      yield TimetableLoading();
      try {
        final List<Subject> subjects = await _timetableStore.getAll();
        yield TimetableLoaded(subjects);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading timetable.', error, stacktrace);
      }
    }
    if (event is UpdateTimetable) {
      try {
        final List<Subject> subjects = await _timetableStore.getAll();
        yield TimetableLoading();
        yield TimetableLoaded(subjects);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating timetable.', error, stacktrace);
      }
    }
  }
}
