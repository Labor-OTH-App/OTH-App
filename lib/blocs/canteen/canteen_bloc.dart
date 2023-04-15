import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/blocs/canteen/canteen_state.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/repositories/canteen_repository.dart';

class CanteenPlanBloc extends Bloc<CanteenPlanEvent, CanteenPlanState> {
  CanteenPlanBloc() : super(CanteenPlanUninitialized()) {
    _canteenRepository = CanteenRepository.instance;

    on<CanteenPlanEvent>(mapCanteenPlanEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitCanteenPlan>(_mapInitCanteenPlanToState);
    on<UpdateSelectedCanteen>(_mapUpdateSelectedCanteenToState);
    on<UpdateSelectedDate>(_mapUpdateSelectedDateToState);
    */
  }

  CanteenRepository _canteenRepository;
  Canteen selectedCanteen;
  DateTime selectedDate;

  Future<void> mapCanteenPlanEventToState(
    CanteenPlanEvent event,
    Emitter<CanteenPlanState> emit,
  ) async {
    try {
      emit(CanteenPlanLoading());
      if (event is InitCanteenPlan) {
        selectedCanteen = await _canteenRepository.getStoredCanteen();
        selectedDate = getSelectedDate();
        final food =
            await _canteenRepository.fetchFood(selectedCanteen, selectedDate);

        emit(CanteenPlanLoaded(food));
      } else if (event is UpdateSelectedCanteen) {
        selectedCanteen = event.canteen;
        unawaited(_canteenRepository.storeSelectedCanteen(selectedCanteen));

        final food =
            await _canteenRepository.fetchFood(selectedCanteen, selectedDate);

        emit(CanteenPlanLoaded(food));
      } else if (event is UpdateSelectedDate) {
        selectedDate = event.date;

        final food =
            await _canteenRepository.fetchFood(selectedCanteen, selectedDate);

        emit(CanteenPlanLoaded(food));
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading canteen plan.', error, stacktrace);
      emit(CanteenPlanLoadingError());
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitCanteenPlanToState(
    InitCanteenPlan event,
    Emitter<CanteenPlanState> emit,
  ) async {
    emit(CanteenPlanLoading());
    try {
      selectedCanteen = await _canteenRepository.getStoredCanteen();
      selectedDate = getSelectedDate();
      final food =
          await _canteenRepository.fetchFood(selectedCanteen, selectedDate);

      emit(CanteenPlanLoaded(food));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading canteen plan.', error, stacktrace);
      emit(CanteenPlanLoadingError());
    }
  }

  Future<void> _mapUpdateSelectedCanteenToState(
    UpdateSelectedCanteen event,
    Emitter<CanteenPlanState> emit,
  ) async {
    emit(CanteenPlanLoading());
    try {
      selectedCanteen = event.canteen;
      unawaited(_canteenRepository.storeSelectedCanteen(selectedCanteen));

      final food =
          await _canteenRepository.fetchFood(selectedCanteen, selectedDate);

      emit(CanteenPlanLoaded(food));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating selected canteen.', error, stacktrace);
      emit(CanteenPlanLoadingError());
    }
  }

  Future<void> _mapUpdateSelectedDateToState(
    UpdateSelectedDate event,
    Emitter<CanteenPlanState> emit,
  ) async {
    emit(CanteenPlanLoading());
    try {
      selectedDate = event.date;

      final food =
          await _canteenRepository.fetchFood(selectedCanteen, selectedDate);

      emit(CanteenPlanLoaded(food));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating selected canteen.', error, stacktrace);
      emit(CanteenPlanLoadingError());
    }
  }
  */
}
