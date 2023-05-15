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
  BusConnectionPlanBloc() : super(BusConnectionPlanUninitialized()) {
    _busConnectionRepository = BusConnectionRepository.instance;
    _busLine = [];

    on<BusConnectionPlanEvent>(_mapBusConnectionPlanEventToState);
  }

  BusConnectionRepository _busConnectionRepository;
  List<BusLine> _busLine;
  BusStartLocation _selectedBusStartLocation;

  Future<void> _mapBusConnectionPlanEventToState(
    BusConnectionPlanEvent event,
    Emitter<BusConnectionPlanState> emit,
  ) async {
    emit(BusConnectionPlanLoading());
    try {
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
      emit(BusConnectionPlanLoaded(_busLine));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading bus connection.', error, stacktrace);
      emit(BusConnectionPlanLoadingError());
    }
  }
}
