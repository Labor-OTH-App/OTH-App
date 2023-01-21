import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_event.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/repositories/bus_connection_repository.dart';

class BusConnectionPlanBloc
    extends Bloc<BusConnectionPlanEvent, BusConnectionPlanState> {
  BusConnectionPlanBloc() {
    _busConnectionRepository = BusConnectionRepository.instance;
    _busLine = [];
  }

  BusConnectionRepository _busConnectionRepository;

  List<BusLine> _busLine;

  BusStartLocation _selectedBusStartLocation;

  @override
  BusConnectionPlanState get initialState => BusConnectionPlanUninitialized();

  @override
  Stream<BusConnectionPlanState> mapEventToState(
    BusConnectionPlanEvent event,
  ) async* {
    try {
      yield BusConnectionPlanLoading();
      if (event is InitBusConnectionPlan) {
        _selectedBusStartLocation =
            await _busConnectionRepository.getStoredBusStartLocation();
        _busLine = await _busConnectionRepository
            .fetchBusLinePlan(_selectedBusStartLocation);
      } else if (event is UpdateSelectedBusStartLocation) {
        _selectedBusStartLocation = event.busStartLocation;
        unawaited(
          _busConnectionRepository
              .storeSelectedBusStartLocation(_selectedBusStartLocation),
        );
        _busLine = await _busConnectionRepository
            .fetchBusLinePlan(_selectedBusStartLocation);
      }
      yield BusConnectionPlanLoaded(_busLine);
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading bus connection.', error, stacktrace);
      yield BusConnectionPlanLoadingError();
    }
  }
}
