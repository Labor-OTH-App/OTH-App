import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/data/data_state.dart';
import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/repositories/calendar_repository.dart';

class DataBloc extends Bloc<DataEvent, DataState> {
  DataBloc() : super(DataUninitialized()) {
    _calendarRepository = CalendarRepository.instance;
    _eventCategoriesStore = CalendarCategoriesStore.instance;

    on<DataEvent>(_mapDataEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitData>(_mapInitDataToState);
    on<UpdateData>(_mapUpdateDataToState);
    */
  }

  CalendarRepository _calendarRepository;
  CalendarCategoriesStore _eventCategoriesStore;

  Future<void> _mapDataEventToState(
    DataEvent event,
    Emitter<DataState> emit,
  ) async {
    if (event is InitData) {
      emit(DataLoading());
      try {
        final eventCategories = await _eventCategoriesStore.getAll();
        if (eventCategories.isNotEmpty) {
          emit(DataLoaded(eventCategories));
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading category data.', error, stacktrace);
      }
      try {
        final eventCategories = await _calendarRepository.getAllCategories();
        emit(DataLoading());
        emit(DataLoaded(eventCategories));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading category data.', error, stacktrace);
      }
    } else if (event is UpdateData) {
      try {
        final eventCategories = await _eventCategoriesStore.getAll();
        emit(DataLoading());
        emit(DataLoaded(eventCategories));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating category data.', error, stacktrace);
      }
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitDataToState(
    InitData event,
    Emitter<DataState> emit,
  ) async {
    emit(DataLoading());
    try {
      final eventCategories = await _calendarRepository.getAllCategories();
      emit(DataLoaded(eventCategories));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading category data.', error, stacktrace);
      emit(DataLoadingError());
    }
  }

  Future<void> _mapUpdateDataToState(
    UpdateData event,
    Emitter<DataState> emit,
  ) async {
    emit(DataLoading());
    try {
      final eventCategories = await _calendarRepository.getAllCategories();
      emit(DataLoaded(eventCategories));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating category data.', error, stacktrace);
      emit(DataLoadingError());
    }
  }
  */
}
