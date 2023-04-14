import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_event.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FeatureButtonOrderBloc
    extends Bloc<FeatureButtonOrderEvent, FeatureButtonOrderState> {
  FeatureButtonOrderBloc() : super(FeatureButtonOrderUninitialized()) {
    featureStrings = [];

    on<InitFeatureButtonOrder>(_mapInitFeatureButtonOrderToState);
    on<UpdateFeatureButtonOrder>(_mapUpdateFeatureButtonOrderToState);
  }

  List<String> featureStrings;

  Future<void> _mapInitFeatureButtonOrderToState(
    InitFeatureButtonOrder event,
    Emitter<FeatureButtonOrderState> emit,
  ) async {
    emit(FeatureButtonOrderLoading());
    try {
      final pref = await SharedPreferences.getInstance();
      if (pref.getBool('removeCounter') == false) {
        unawaited(pref.setBool('removeCounter', true));
        await pref.remove('featureButtonOrder');
      }
      featureStrings = pref.getStringList('featureButtonOrder');

      emit(FeatureButtonOrderLoaded(featureStrings));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while loading feature button order.',
        error,
        stacktrace,
      );
      emit(FeatureButtonOrderLoadingError());
    }
  }

  Future<void> _mapUpdateFeatureButtonOrderToState(
    UpdateFeatureButtonOrder event,
    Emitter<FeatureButtonOrderState> emit,
  ) async {
    emit(FeatureButtonOrderLoading());
    try {
      featureStrings = event.featureStrings;
      final pref = await SharedPreferences.getInstance();
      unawaited(
        pref.setStringList('featureButtonOrder', featureStrings),
      );

      emit(FeatureButtonOrderLoaded(featureStrings));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while updating feature button order.',
        error,
        stacktrace,
      );
      emit(FeatureButtonOrderLoadingError());
    }
  }
}
