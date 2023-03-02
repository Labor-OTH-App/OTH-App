import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/calendar/calendar_state.dart';
import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/repositories/calendar_repository.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  CalendarBloc() {
    _calendarStore = CalendarStore.instance;
    _calendarRepository = CalendarRepository.instance;
  }

  CalendarStore _calendarStore;
  CalendarRepository _calendarRepository;

  @override
  CalendarState get initialState => CalendarUninitialized();

  @override
  Stream<CalendarState> mapEventToState(CalendarEvent event) async* {
    if (event is InitCalendar) {
      yield CalendarLoading();
      try {
        final events = await _calendarStore.getAll();
        if (events.isNotEmpty) {
          final filters = await _getFilters();
          yield CalendarLoaded(events, filters);
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading calendar.', error, stacktrace);
        yield CalendarLoadingError();
      }

      try {
        final events = await _calendarRepository.getEvents();
        final filters = await _getFilters();
        yield CalendarLoading();
        yield CalendarLoaded(events, filters);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating calendar filter.', error, stacktrace);
        yield CalendarLoadingError();
      }
    }
    if (event is UpdateCalendar) {
      try {
        final events = await _calendarRepository.getEvents();
        final filters = await _getFilters();
        yield CalendarLoading();
        yield CalendarLoaded(events, filters);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating calendar.', error, stacktrace);
        yield CalendarLoadingError();
      }
    }
  }

  Future<List<String>> _getFilters() async {
    final categories = await CalendarCategoriesStore.instance.getAll();
    final filters = <String>[];
    if (categories.isNotEmpty) {
      for (final category in categories) {
        if (category.isSelected) {
          filters.add(category.name);
        }
      }
    }
    return filters;
  }
}
