import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/data/data_state.dart';
import 'package:oth_app/data/calendar_category_store.dart';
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
        List<EventCategory> eventCategories =
            await _eventCategoriesStore.getAll();
        if (eventCategories.isNotEmpty) yield DataLoaded(eventCategories);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
      try {
        List<EventCategory> eventCategories =
            await _calendarRepository.getAllCategories();
        yield DataLoading();
        yield DataLoaded(eventCategories);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    } else if (event is UpdateData) {
      try {
        List<EventCategory> eventCategories =
            await _eventCategoriesStore.getAll();
        yield DataLoading();
        yield DataLoaded(eventCategories);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
  }
}
