import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/calendar/calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {

  @override
  CalendarState get initialState => CalendarUninitialized();

  @override
  Stream<CalendarState> mapEventToState(CalendarEvent event) async* {
    if(event is ChangeMonth) {
      yield CalendarOffsetsLoading();
    }
    if(event is SetScrollingOffsets) {
      yield CalendarOffsetsLoaded(event.scrollingOffsets);
    }
  }
}