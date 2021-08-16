import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/calendar/calendar_state.dart';
import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:oth_app/repositories/calendar_repository.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  CalendarStore _calendarStore;
  CalendarRepository _calendarRepository;

  CalendarBloc() {
    _calendarStore = CalendarStore.instance;
    _calendarRepository = CalendarRepository.instance;
  }

  @override
  CalendarState get initialState => CalendarUninitialized();

  @override
  Stream<CalendarState> mapEventToState(CalendarEvent event) async* {
    if (event is InitCalendar) {
      yield CalendarLoading();
      try {
        List<Event> events = await _calendarStore.getAll();
        if (events.length > 0) {
          List<String> filters = await _getFilters();
          yield CalendarLoaded(events, filters);
        }
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }

      try {
        List<Event> events = await _calendarRepository.getEvents();
        List<String> filters = await _getFilters();
        yield CalendarLoading();
        yield CalendarLoaded(events, filters);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
    if (event is UpdateCalendar) {
      try {
        List<Event> events = await _calendarRepository.getEvents();
        List<String> filters = await _getFilters();
        yield CalendarLoading();
        yield CalendarLoaded(events, filters);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
        yield CalendarLoading();
        yield CalendarLoadingError();
      }
    }
  }

  Future<List<String>> _getFilters() async {
    List<EventCategory> categories =
        await CalendarCategoriesStore.instance.getAll();
    List<String> filters = [];
    if (categories.length > 0) {
      for (EventCategory category in categories) {
        if (category.isSelected) filters.add(category.name);
      }
    }
    return filters;
  }
}
