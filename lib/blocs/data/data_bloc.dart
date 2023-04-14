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

    on<InitData>(_mapInitDataToState);
    on<UpdateData>(_mapUpdateDataToState);
  }

  CalendarRepository _calendarRepository;
  CalendarCategoriesStore _eventCategoriesStore;

  Future<void> _mapInitDataToState(
    InitData event,
    Emitter<DataState> emit,
  ) async {
    emit(DataLoading());
    try {
      final eventCategories = await _eventCategoriesStore.getAll();
      emit(DataLoaded(eventCategories));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading category data.', error, stacktrace);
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
    }
  }
}
