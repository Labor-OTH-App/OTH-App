import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/calendar/calendar_state.dart';
import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/repositories/calendar_repository.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  CalendarBloc() : super(CalendarUninitialized()) {
    _calendarStore = CalendarStore.instance;
    _calendarRepository = CalendarRepository.instance;

    on<CalendarEvent>(_mapCalendarEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitCalendar>(_mapInitCalendarToState);
    on<UpdateCalendar>(_mapUpdateCalendarToState);
    */
  }

  CalendarStore _calendarStore;
  CalendarRepository _calendarRepository;

  Future<void> _mapCalendarEventToState(
    CalendarEvent event,
    Emitter<CalendarState> emit,
  ) async {
    if (event is InitCalendar) {
      emit(CalendarLoading());
      try {
        final events = await _calendarStore.getAll();
        if (events.isNotEmpty) {
          final filters = await _getFilters();
          emit(CalendarLoaded(events, filters));
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading calendar.', error, stacktrace);
        emit(CalendarLoadingError());
      }

      try {
        final events = await _calendarRepository.getEvents();
        final filters = await _getFilters();
        emit(CalendarLoading());
        emit(CalendarLoaded(events, filters));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating calendar filter.', error, stacktrace);
        emit(CalendarLoadingError());
      }
    }
    if (event is UpdateCalendar) {
      try {
        final events = await _calendarRepository.getEvents();
        final filters = await _getFilters();
        emit(CalendarLoading());
        emit(CalendarLoaded(events, filters));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating calendar.', error, stacktrace);
        emit(CalendarLoadingError());
      }
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitCalendarToState(
    InitCalendar event,
    Emitter<CalendarState> emit,
  ) async {
    emit(CalendarLoading());
    try {
      final events = await _calendarRepository.getEvents();
      final filters = await _getFilters();
      emit(CalendarLoaded(events, filters));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading calendar.', error, stacktrace);
      emit(CalendarLoadingError());
    }
  }

  Future<void> _mapUpdateCalendarToState(
    UpdateCalendar event,
    Emitter<CalendarState> emit,
  ) async {
    emit(CalendarLoading());
    try {
      final events = await _calendarRepository.getEvents();
      final filters = await _getFilters();
      emit(CalendarLoaded(events, filters));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading calendar.', error, stacktrace);
      emit(CalendarLoadingError());
    }
  }
  */

  Future<List<String>> _getFilters() async {
    final categories = await CalendarCategoriesStore.instance.getAll();
    final selectedCategories =
        categories.where((category) => category.isSelected).toList();
    final filters =
        selectedCategories.map((category) => category.name).toList();
    return filters;
  }
}
