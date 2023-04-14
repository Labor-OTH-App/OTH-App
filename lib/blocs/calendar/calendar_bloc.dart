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

    on<InitCalendar>(_mapInitCalendarToState);
    on<UpdateCalendar>(_mapUpdateCalendarToState);
  }

  CalendarStore _calendarStore;
  CalendarRepository _calendarRepository;

  Future<void> _mapInitCalendarToState(
    InitCalendar event,
    Emitter<CalendarState> emit,
  ) async {
    emit(CalendarLoading());
    try {
      final events = await _calendarStore.getAll();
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

  Future<List<String>> _getFilters() async {
    final categories = await CalendarCategoriesStore.instance.getAll();
    final selectedCategories =
        categories.where((category) => category.isSelected).toList();
    final filters =
        selectedCategories.map((category) => category.name).toList();
    return filters;
  }
}
