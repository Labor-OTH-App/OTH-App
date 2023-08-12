import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar_event/calendar_event_event.dart';
import 'package:oth_app/blocs/calendar_event/calendar_event_state.dart';
import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/repositories/calendar_repository.dart';

class CalendarEventBloc extends Bloc<CalendarEventEvent, CalendarEventState> {
  CalendarEventBloc() : super(CalendarEventUninitialized()) {
    _calendarRepository = CalendarRepository.instance;
    _eventCategoriesStore = CalendarCategoriesStore.instance;

    on<CalendarEventEvent>(_mapDataEventToState);
  }

  CalendarRepository _calendarRepository;
  CalendarCategoriesStore _eventCategoriesStore;

  Future<void> _mapDataEventToState(
    CalendarEventEvent event,
    Emitter<CalendarEventState> emit,
  ) async {
    if (event is InitCalendarEvent) {
      emit(CalendarEventLoading());
      try {
        final eventCategories = await _eventCategoriesStore.getAll();
        if (eventCategories.isNotEmpty) {
          emit(CalendarEventLoaded(eventCategories));
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading category data.', error, stacktrace);
      }
      try {
        final eventCategories = await _calendarRepository.getAllCategories();
        emit(CalendarEventLoading());
        emit(CalendarEventLoaded(eventCategories));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading category data.', error, stacktrace);
      }
    } else if (event is UpdateCalendarEvent) {
      try {
        final eventCategories = await _eventCategoriesStore.getAll();
        emit(CalendarEventLoading());
        emit(CalendarEventLoaded(eventCategories));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating category data.', error, stacktrace);
      }
    }
  }
}
