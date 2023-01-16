import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/blocs/canteen/canteen_state.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/models/canteen/food.dart';
import 'package:oth_app/repositories/canteen_repository.dart';

class CanteenPlanBloc extends Bloc<CanteenPlanEvent, CanteenPlanState> {
  CanteenRepository _canteenRepository;

  CanteenPlanBloc() {
    _canteenRepository = CanteenRepository.instance;
  }

  Canteen _selectedCanteen;
  DateTime _selectedDate;

  @override
  CanteenPlanState get initialState => CanteenPlanUninitialized();

  @override
  Stream<CanteenPlanState> mapEventToState(CanteenPlanEvent event) async* {
    try {
      yield CanteenPlanLoading();
      if (event is InitCanteenPlan) {
        _selectedCanteen = await _canteenRepository.getStoredCanteen();
        _selectedDate = CanteenHelper.getSelectedDate();
        List<Food> food =
            await _canteenRepository.fetchFood(_selectedCanteen, _selectedDate);

        yield CanteenPlanLoaded(food);
      } else if (event is UpdateSelectedCanteen) {
        _selectedCanteen = event.canteen;
        unawaited(_canteenRepository.storeSelectedCanteen(_selectedCanteen));

        final List<Food> food =
            await _canteenRepository.fetchFood(_selectedCanteen, _selectedDate);

        yield CanteenPlanLoaded(food);
      } else if (event is UpdateSelectedDate) {
        _selectedDate = event.date;

        final List<Food> food =
            await _canteenRepository.fetchFood(_selectedCanteen, _selectedDate);

        yield CanteenPlanLoaded(food);
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading canteen plan.', error, stacktrace);
      yield CanteenPlanLoadingError();
    }
  }
}
