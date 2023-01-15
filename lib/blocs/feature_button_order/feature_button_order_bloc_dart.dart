import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_event.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FeatureButtonOrderBloc
    extends Bloc<FeatureButtonOrderEvent, FeatureButtonOrderState> {
  FeatureButtonOrderBloc();

  List<String> featureStrings;

  @override
  FeatureButtonOrderState get initialState => FeatureButtonOrderUninitialized();

  @override
  Stream<FeatureButtonOrderState> mapEventToState(
    FeatureButtonOrderEvent event,
  ) async* {
    try {
      yield FeatureButtonOrderLoading();
      if (event is InitFeatureButtonOrder) {
        final SharedPreferences pref = await SharedPreferences.getInstance();
        if (pref.getBool('removeCounter') == false) {
          unawaited(pref.setBool('removeCounter', true));
          await pref.remove('featureButtonOrder');
        }
        featureStrings = pref.getStringList('featureButtonOrder');
      } else if (event is UpdateFeatureButtonOrder) {
        featureStrings = event.featureStrings;
        final SharedPreferences pref = await SharedPreferences.getInstance();
        unawaited(
          pref.setStringList('featureButtonOrder', event.featureStrings),
        );
      }
      yield FeatureButtonOrderLoaded(featureStrings);
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while processing FeatureButtonOrderEvent.',
        error,
        stacktrace,
      );
      yield FeatureButtonOrderLoadingError();
    }
  }
}
