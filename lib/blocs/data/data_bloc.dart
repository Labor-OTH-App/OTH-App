import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/data/data_state.dart';
import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:oth_app/repositories/calendar_repository.dart';

class DataBloc extends Bloc<DataEvent, DataState> {
  CalendarRepository _calendarRepository;
  CalendarCategoriesStore _eventCategoriesStore;

  DataBloc() {
    _calendarRepository = CalendarRepository.instance;
    _eventCategoriesStore = CalendarCategoriesStore.instance;
  }

  @override
  DataState get initialState => DataUninitialized();

  @override
  Stream<DataState> mapEventToState(DataEvent event) async* {
    if (event is InitData) {
      yield DataLoading();
      try {
        final List<EventCategory> eventCategories =
            await _eventCategoriesStore.getAll();
        if (eventCategories.isNotEmpty) {
          yield DataLoaded(eventCategories);
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading category data.', error, stacktrace);
      }
      try {
        final List<EventCategory> eventCategories =
            await _calendarRepository.getAllCategories();
        yield DataLoading();
        yield DataLoaded(eventCategories);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading category data.', error, stacktrace);
      }
    } else if (event is UpdateData) {
      try {
        final List<EventCategory> eventCategories =
            await _eventCategoriesStore.getAll();
        yield DataLoading();
        yield DataLoaded(eventCategories);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating category data.', error, stacktrace);
      }
    }
  }
}
